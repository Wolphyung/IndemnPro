import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/database_helper.dart';
import '../models/claim.dart';
import '../providers/theme_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final int userId;
  final String userName;
  final String userRole;

  const ProfileScreen({
    super.key,
    required this.userId,
    required this.userName,
    required this.userRole,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _totalClaims = 0;
  int _approvedClaims = 0;
  int _pendingClaims = 0;
  int _rejectedClaims = 0;
  double _totalAmount = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);
    
    List<Claim> claims;
    
    if (widget.userRole == 'employe') {
      claims = await DatabaseHelper.instance.getUserClaims(widget.userId);
    } else {
      claims = await DatabaseHelper.instance.getAllClaims();
    }
    
    final total = claims.length;
    final approved = claims.where((c) => c.status == 'approuve').length;
    final pending = claims.where((c) => c.status == 'en_attente').length;
    final rejected = claims.where((c) => c.status == 'rejete').length;
    final totalAmount = claims.fold(0.0, (sum, c) => sum + c.amount);
    
    setState(() {
      _totalClaims = total;
      _approvedClaims = approved;
      _pendingClaims = pending;
      _rejectedClaims = rejected;
      _totalAmount = totalAmount;
      _isLoading = false;
    });
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('Déconnexion', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  String _getRoleDisplay() {
    switch (widget.userRole) {
      case 'employe': return 'Employé';
      case 'manager': return 'Manager';
      case 'rh': return 'Ressources Humaines';
      case 'finance': return 'Finance';
      case 'directeur': return 'Directeur';
      case 'admin': return 'Administrateur';
      default: return widget.userRole;
    }
  }

  String _getRoleIcon() {
    switch (widget.userRole) {
      case 'employe': return '👤';
      case 'manager': return '👔';
      case 'rh': return '👥';
      case 'finance': return '💰';
      case 'directeur': return '🎯';
      case 'admin': return '👑';
      default: return '👤';
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadStats,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 600;
          
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: isDesktop ? 600 : double.infinity,
                ),
                child: Column(
                  children: [
                    // En-tête du profil
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFF185FA5),
                            const Color(0xFF0D47A1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          // Avatar
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                _getRoleIcon(),
                                style: const TextStyle(fontSize: 50),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            widget.userName,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _getRoleDisplay(),
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Cartes statistiques
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: isDesktop ? 3 : 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.1,
                      children: [
                        _buildStatCard(
                          'Demandes',
                          '$_totalClaims',
                          Icons.description,
                          Colors.blue,
                        ),
                        _buildStatCard(
                          'Approuvées',
                          '$_approvedClaims',
                          Icons.check_circle,
                          Colors.green,
                        ),
                        _buildStatCard(
                          'En attente',
                          '$_pendingClaims',
                          Icons.pending,
                          Colors.orange,
                        ),
                        _buildStatCard(
                          'Rejetées',
                          '$_rejectedClaims',
                          Icons.cancel,
                          Colors.red,
                        ),
                        _buildStatCard(
                          'Montant total',
                          '${_totalAmount.toStringAsFixed(0)} Ar',
                          Icons.account_balance_wallet,
                          const Color(0xFF185FA5),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 20),
                    
                    // Actions
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Actions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Mode sombre
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: themeProvider.isDarkMode 
                                  ? Colors.amber.withOpacity(0.1) 
                                  : Colors.blue.withOpacity(0.1),
                              child: Icon(
                                themeProvider.isDarkMode ? Icons.nightlight_round : Icons.wb_sunny,
                                color: themeProvider.isDarkMode ? Colors.amber : Colors.blue,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                themeProvider.isDarkMode ? 'Mode sombre' : 'Mode clair',
                              ),
                            ),
                            Switch(
                              value: themeProvider.isDarkMode,
                              onChanged: (value) => themeProvider.toggleTheme(),
                              activeColor: const Color(0xFF185FA5),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    // À propos
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: Colors.purple.withOpacity(0.1),
                          child: const Icon(Icons.info, color: Colors.purple),
                        ),
                        title: const Text('À propos'),
                        subtitle: const Text('Version 2.0 - Mai 2026'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) => Dialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF185FA5),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: const Center(
                                        child: Text(
                                          '💰',
                                          style: TextStyle(fontSize: 30),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'IndemnPro',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Gestion des indemnités personnelles',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                    const Divider(height: 32),
                                    const Text(
                                      'Version 2.0',
                                      style: TextStyle(fontWeight: FontWeight.w500),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      '© 2026 IndemnPro',
                                      style: TextStyle(fontSize: 12, color: Colors.grey),
                                    ),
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
                        },
                      ),
                    ),
                    
                    // Déconnexion
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: Colors.red.withOpacity(0.1),
                          child: const Icon(Icons.logout, color: Colors.red),
                        ),
                        title: const Text(
                          'Déconnexion',
                          style: TextStyle(color: Colors.red),
                        ),
                        trailing: Icon(Icons.chevron_right, color: Colors.red.shade300),
                        onTap: () => _logout(context),
                      ),
                    ),
                    
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 28, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
