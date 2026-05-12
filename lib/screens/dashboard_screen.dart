import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/claim.dart';
import '../models/roles.dart';
import 'new_claim_screen.dart';
import 'reports_screen.dart';
import 'profile_screen.dart';
import 'validation_screen.dart';
import 'user_management_screen.dart';
import '../services/notification_service.dart';

class DashboardScreen extends StatefulWidget {
  final int userId;
  final String userName;
  final String userRole;

  const DashboardScreen({
    super.key,
    required this.userId,
    required this.userName,
    required this.userRole,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  List<Claim> _claims = [];
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;
  final NotificationService _notifications = NotificationService();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      List<Claim> claims;
      
      // Chargement selon le rôle
      if (Permissions.hasPermission(widget.userRole, Permissions.VIEW_ALL_CLAIMS)) {
        claims = await DatabaseHelper.instance.getAllClaims();
      } else {
        claims = await DatabaseHelper.instance.getUserClaims(widget.userId);
      }
      
      final pending = claims.where((c) => c.status == 'en_attente').length;
      final approved = claims.where((c) => c.status == 'approuve').length;
      final total = claims.fold(0.0, (sum, c) => sum + c.amount);
      
      setState(() {
        _claims = claims;
        _stats = {
          'total': claims.length,
          'pending': pending,
          'approved': approved,
          'total_amount': total,
        };
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _refreshData() => _loadData();

  @override
  Widget build(BuildContext context) {
    final screens = _buildScreens();
    
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('IndemnPro'),
            Text(
              AppRole.getDisplayName(widget.userRole),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF185FA5),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshData),
        ],
      ),
      body: _isLoading ? const Center(child: CircularProgressIndicator()) : screens[_selectedIndex],
      floatingActionButton: Permissions.hasPermission(widget.userRole, Permissions.CREATE_CLAIM)
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NewClaimScreen(
                      userId: widget.userId,
                      onClaimAdded: _refreshData,
                    ),
                  ),
                );
                _refreshData();
              },
              icon: const Icon(Icons.add),
              label: const Text('Nouvelle demande'),
              backgroundColor: Colors.green,
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: _getNavigationDestinations(),
      ),
    );
  }

  List<NavigationDestination> _getNavigationDestinations() {
    final destinations = [
      const NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Accueil'),
    ];
    
    if (Permissions.hasPermission(widget.userRole, Permissions.VIEW_REPORTS)) {
      destinations.add(const NavigationDestination(icon: Icon(Icons.bar_chart_outlined), label: 'Rapports'));
    }
    
    if (Permissions.hasPermission(widget.userRole, Permissions.VIEW_USERS)) {
      destinations.add(const NavigationDestination(icon: Icon(Icons.people_outline), label: 'Utilisateurs'));
    }
    
    destinations.add(const NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'));
    
    return destinations;
  }

  List<Widget> _buildScreens() {
    final screens = <Widget>[_buildDashboard()];
    
    if (Permissions.hasPermission(widget.userRole, Permissions.VIEW_REPORTS)) {
      screens.add(ReportsScreen(
        userId: widget.userId,
        userRole: widget.userRole,
        userName: widget.userName,
      ));
    }
    
    if (Permissions.hasPermission(widget.userRole, Permissions.VIEW_USERS)) {
      screens.add(UserManagementScreen(userRole: widget.userRole));
    }
    
    screens.add(ProfileScreen(
      userId: widget.userId,
      userName: widget.userName,
      userRole: widget.userRole,
    ));
    
    return screens;
  }

  Widget _buildDashboard() {
    final pendingClaims = _claims.where((c) => c.status == 'en_attente').toList();
    
    return RefreshIndicator(
      onRefresh: () async => _refreshData(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bonjour, ${widget.userName}',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF185FA5)),
            ),
            const SizedBox(height: 8),
            Text(
              AppRole.getDescription(widget.userRole),
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),
            
            // Cartes statistiques
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _buildStatCard('En attente', '${_stats['pending'] ?? 0}', Icons.pending, Colors.orange),
                _buildStatCard('Approuvé', '${_stats['approved'] ?? 0}', Icons.check_circle, Colors.green),
                _buildStatCard('Ar total', '${((_stats['total_amount'] ?? 0) / 1000).toStringAsFixed(0)}k', Icons.account_balance_wallet, const Color(0xFF185FA5)),
              ],
            ),
            const SizedBox(height: 24),
            
            // Titre de la liste
            Text(
              _getListTitle(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            
            if ((widget.userRole == AppRole.MANAGER || widget.userRole == AppRole.RH || widget.userRole == AppRole.FINANCE) && pendingClaims.isEmpty)
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(Icons.done_all, size: 48, color: Colors.green.shade300),
                    const SizedBox(height: 16),
                    Text(
                      _getEmptyMessage(),
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )
            else if (_claims.isEmpty)
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(Icons.inbox, size: 48, color: Colors.grey.shade400),
                    const SizedBox(height: 16),
                    Text(
                      _getEmptyMessage(),
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.userRole == AppRole.EMPLOYE ? (_claims.length > 3 ? 3 : _claims.length) : pendingClaims.length,
                itemBuilder: (context, index) {
                  final claim = widget.userRole == AppRole.EMPLOYE ? _claims[index] : pendingClaims[index];
                  return _buildClaimCard(claim);
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildClaimCard(Claim claim) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _showActionForClaim(claim),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: claim.status == 'en_attente' 
                      ? Colors.orange.withOpacity(0.1) 
                      : Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  claim.status == 'en_attente' ? Icons.pending : Icons.check,
                  color: claim.status == 'en_attente' ? Colors.orange : Colors.green,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      claim.type,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${claim.date} • ${claim.amount.toStringAsFixed(0)} Ar',
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: claim.status == 'en_attente' 
                      ? Colors.orange.withOpacity(0.1) 
                      : (claim.status == 'approuve' 
                          ? Colors.green.withOpacity(0.1) 
                          : Colors.red.withOpacity(0.1)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getStatusText(claim.status),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: claim.status == 'en_attente' ? Colors.orange :
                           (claim.status == 'approuve' ? Colors.green : Colors.red),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showActionForClaim(Claim claim) {
    if (Permissions.hasPermission(widget.userRole, Permissions.VALIDATE_CLAIM) && claim.status == 'en_attente') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ValidationScreen(
            claim: claim,
            onValidate: _refreshData,
          ),
        ),
      );
    } else {
      _showClaimDetails(claim);
    }
  }

  void _showClaimDetails(Claim claim) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      claim.type,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              _buildDetailRow('💰 Montant', '${claim.amount.toStringAsFixed(0)} Ar'),
              _buildDetailRow('📅 Date', claim.date),
              _buildDetailRow('⚡ Statut', _getStatusText(claim.status)),
              _buildDetailRow('📝 Description', claim.description.isEmpty ? 'Aucune' : claim.description),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Fermer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 80, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'en_attente': return 'En attente';
      case 'approuve': return 'Approuvé';
      case 'rejete': return 'Rejeté';
      default: return status;
    }
  }

  String _getListTitle() {
    switch (widget.userRole) {
      case AppRole.EMPLOYE: return '📋 Dernières demandes';
      case AppRole.MANAGER: return '📋 Demandes à valider';
      case AppRole.RH: return '📋 Demandes des employés';
      case AppRole.FINANCE: return '📋 Demandes approuvées';
      case AppRole.DIRECTEUR: return '📋 Toutes les demandes';
      case AppRole.ADMIN: return '📋 Toutes les demandes';
      default: return '📋 Demandes';
    }
  }

  String _getEmptyMessage() {
    switch (widget.userRole) {
      case AppRole.MANAGER: return 'Aucune demande en attente de validation';
      case AppRole.RH: return 'Aucune demande des employés';
      case AppRole.FINANCE: return 'Aucune demande en attente de paiement';
      default: return 'Aucune demande';
    }
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(fontSize: 12, color: color.withOpacity(0.8))),
        ],
      ),
    );
  }
}
