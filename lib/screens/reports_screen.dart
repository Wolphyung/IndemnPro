import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../database/database_helper.dart';
import '../models/claim.dart';
import '../services/pdf_service.dart';
import '../services/csv_service.dart';
import '../services/notification_service.dart';

class ReportsScreen extends StatefulWidget {
  final int userId;
  final String userRole;
  final String userName;

  const ReportsScreen({super.key, required this.userId, required this.userRole, required this.userName});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  List<Claim> _claims = [];
  int _totalClaims = 0;
  int _approvedClaims = 0;
  double _totalAmount = 0.0;
  bool _isLoading = true;
  bool _isExporting = false;
  final NotificationService _notifications = NotificationService();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    List<Claim> claims;
    
    if (widget.userRole == 'employe') {
      claims = await DatabaseHelper.instance.getUserClaims(widget.userId);
    } else {
      claims = await DatabaseHelper.instance.getAllClaims();
    }
    
    final total = claims.length;
    final approved = claims.where((c) => c.status == 'approuve').length;
    final totalAmount = claims.fold(0.0, (sum, c) => sum + c.amount);
    
    setState(() {
      _claims = claims;
      _totalClaims = total;
      _approvedClaims = approved;
      _totalAmount = totalAmount;
      _isLoading = false;
    });
  }

  Future<void> _refreshData() async {
    await _loadData();
  }

  Future<void> _exportPDF() async {
    setState(() => _isExporting = true);
    final filePath = await PdfService.exportReport(_claims, widget.userName, widget.userRole);
    setState(() => _isExporting = false);
    
    if (filePath != null && mounted) {
      _notifications.showSuccess(context, 'PDF exporté');
    } else if (mounted) {
      _notifications.showError(context, 'Erreur export');
    }
  }

  Future<void> _exportCSV() async {
    setState(() => _isExporting = true);
    final filePath = await CsvService.exportToCSV(_claims, widget.userName);
    setState(() => _isExporting = false);
    
    if (filePath != null && mounted) {
      _notifications.showSuccess(context, 'CSV exporté');
    } else if (mounted) {
      _notifications.showError(context, 'Erreur export');
    }
  }

  void _showClaimDetails(Claim claim) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              claim.status == 'en_attente' ? Icons.pending : 
              (claim.status == 'approuve' ? Icons.check_circle : Icons.cancel),
              color: claim.status == 'en_attente' ? Colors.orange : 
                     (claim.status == 'approuve' ? Colors.green : Colors.red),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                claim.type,
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Montant', '${claim.amount.toStringAsFixed(0)} Ar', Icons.attach_money),
              const Divider(),
              _buildDetailRow('Date', claim.date, Icons.calendar_today),
              const Divider(),
              _buildDetailRow('Statut', _getStatusText(claim.status), Icons.info_outline),
              const Divider(),
              _buildDetailRow('Description', claim.description.isEmpty ? 'Aucune description' : claim.description, Icons.description),
              if (claim.imagePath != null && claim.imagePath!.isNotEmpty) ...[
                const Divider(),
                _buildDetailRow('Justificatif', 'Disponible', Icons.attach_file),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF185FA5)),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'en_attente': return '⏳ En attente';
      case 'approuve': return '✅ Approuvé';
      case 'rejete': return '❌ Rejeté';
      default: return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Calculs pour l'affichage
    final Map<String, double> typeAmounts = {
      'Transport': 0,
      'Repas': 0,
      'Déplacement': 0,
    };
    
    for (var claim in _claims) {
      if (claim.type.contains('Transport')) typeAmounts['Transport'] = (typeAmounts['Transport'] ?? 0) + claim.amount;
      else if (claim.type.contains('Repas')) typeAmounts['Repas'] = (typeAmounts['Repas'] ?? 0) + claim.amount;
      else if (claim.type.contains('Déplacement')) typeAmounts['Déplacement'] = (typeAmounts['Déplacement'] ?? 0) + claim.amount;
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Rapports',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF185FA5)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      const Text(
                        'Avril 2026',
                        style: TextStyle(fontSize: 12),
                      ),
                      const Icon(Icons.arrow_drop_down, size: 16, color: Colors.grey),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Cartes statistiques
            Row(
              children: [
                _buildStatCard('Demandes', '$_totalClaims', Icons.description, Colors.blue),
                const SizedBox(width: 16),
                _buildStatCard('Approuvées', '$_approvedClaims', Icons.check_circle, Colors.green),
              ],
            ),
            const SizedBox(height: 24),
            
            // Titre Par type d'indemnité
            const Text(
              'Par type d\'indemnité',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            
            // Liste par type
            _buildTypeRow('Transport', typeAmounts['Transport'] ?? 0, Colors.blue),
            _buildTypeRow('Repas', typeAmounts['Repas'] ?? 0, Colors.green),
            _buildTypeRow('Déplacement', typeAmounts['Déplacement'] ?? 0, Colors.orange),
            
            const Divider(height: 24),
            
            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${_totalAmount.toStringAsFixed(0)} Ar',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF185FA5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Liste des demandes avec clic
            const Text(
              'Liste des demandes',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF185FA5)),
            ),
            const SizedBox(height: 12),
            
            if (_claims.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('Aucune demande', style: TextStyle(color: Colors.grey)),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _claims.length,
                itemBuilder: (context, index) {
                  final claim = _claims[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: InkWell(
                      onTap: () => _showClaimDetails(claim),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: claim.status == 'en_attente' ? Colors.orange : 
                                           (claim.status == 'approuve' ? Colors.green : Colors.red),
                              child: Icon(
                                claim.status == 'en_attente' ? Icons.pending : 
                                (claim.status == 'approuve' ? Icons.check : Icons.close),
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    claim.type,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${claim.date} - ${claim.amount.toStringAsFixed(0)} Ar',
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: claim.status == 'en_attente' 
                                    ? Colors.orange.withOpacity(0.1) 
                                    : (claim.status == 'approuve' ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                claim.status == 'en_attente' ? 'En attente' : 
                                (claim.status == 'approuve' ? 'Approuvé' : 'Rejeté'),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: claim.status == 'en_attente' ? Colors.orange : 
                                         (claim.status == 'approuve' ? Colors.green : Colors.red),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            
            const SizedBox(height: 24),
            
            // Boutons export
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isExporting ? null : _exportPDF,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Exporter PDF'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF185FA5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isExporting ? null : _exportCSV,
                    icon: const Icon(Icons.table_chart),
                    label: const Text('Exporter CSV'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeRow(String type, double amount, Color color) {
    final percentage = _totalAmount > 0 ? amount / _totalAmount : 0.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(type, style: const TextStyle(fontSize: 14)),
              Text(
                '${amount.toStringAsFixed(0)} Ar',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percentage,
            backgroundColor: Colors.grey.shade200,
            color: color,
            borderRadius: BorderRadius.circular(4),
            minHeight: 6,
          ),
        ],
      ),
    );
  }
}
