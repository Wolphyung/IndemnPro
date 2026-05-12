import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/claim.dart';
import '../services/notification_service.dart';

class ValidationScreen extends StatefulWidget {
  final Claim claim;
  final VoidCallback onValidate;

  const ValidationScreen({
    super.key,
    required this.claim,
    required this.onValidate,
  });

  @override
  State<ValidationScreen> createState() => _ValidationScreenState();
}

class _ValidationScreenState extends State<ValidationScreen> {
  final TextEditingController _commentController = TextEditingController();
  bool _isLoading = false;
  String _employeeName = '';
  final NotificationService _notifications = NotificationService();

  @override
  void initState() {
    super.initState();
    _loadEmployeeName();
  }

  Future<void> _loadEmployeeName() async {
    final name = await DatabaseHelper.instance.getUserNameById(widget.claim.userId);
    setState(() {
      _employeeName = name;
    });
  }

  Future<void> _validate(String decision) async {
    setState(() => _isLoading = true);
    
    await DatabaseHelper.instance.updateClaimStatus(widget.claim.id!, decision);
    
    setState(() => _isLoading = false);
    
    if (mounted) {
      if (decision == 'approuve') {
        _notifications.showSuccess(context, 'Demande approuvée');
      } else {
        _notifications.showError(context, 'Demande rejetée');
      }
      
      widget.onValidate();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Validation'),
        backgroundColor: const Color(0xFF185FA5),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // État
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.pending, color: Colors.orange),
                  SizedBox(width: 8),
                  Text(
                    'En attente de décision',
                    style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Détails de la demande
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _employeeName,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF185FA5).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Manager',
                            style: TextStyle(fontSize: 11, color: Color(0xFF185FA5)),
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                    const SizedBox(height: 8),
                    Text(
                      widget.claim.type,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    _buildDetailRow('Montant demandé', '${widget.claim.amount.toStringAsFixed(0)} Ar', Colors.green),
                    _buildDetailRow('Date', widget.claim.date, Colors.grey),
                    if (widget.claim.imagePath != null && widget.claim.imagePath!.isNotEmpty)
                      _buildDetailRow('Justificatif', 'voir fichier', const Color(0xFF185FA5), icon: Icons.attach_file),
                    const SizedBox(height: 8),
                    const Text('Description', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 4),
                    Text(widget.claim.description),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Commentaire du manager',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _commentController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Ajouter un commentaire...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : () => _validate('approuve'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Approuver', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : () => _validate('rejete'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Rejeter', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color color, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Row(
            children: [
              if (icon != null) Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: color)),
            ],
          ),
        ],
      ),
    );
  }
}
