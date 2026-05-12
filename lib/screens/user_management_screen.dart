import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/user.dart';
import '../services/notification_service.dart';

class UserManagementScreen extends StatefulWidget {
  final String userRole;

  const UserManagementScreen({super.key, required this.userRole});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  List<User> _users = [];
  bool _isLoading = true;
  bool _isAdding = false;
  final NotificationService _notifications = NotificationService();

  final List<String> _roles = ['employe', 'manager', 'rh', 'finance', 'directeur', 'admin'];
  final Map<String, String> _roleDisplay = {
    'employe': '👤 Employé',
    'manager': '👔 Manager',
    'rh': '👥 RH',
    'finance': '💰 Finance',
    'directeur': '🎯 Directeur',
    'admin': '👑 Admin',
  };
  final Map<String, Color> _roleColor = {
    'employe': Colors.blue,
    'manager': Colors.orange,
    'rh': Colors.purple,
    'finance': Colors.green,
    'directeur': Colors.indigo,
    'admin': Colors.red,
  };

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String _selectedRole = 'employe';
  String _selectedDepartement = 'Commercial';

  final List<String> _departements = [
    'Commercial', 'RH', 'Finance', 'IT', 'Direction', 'Marketing', 'Production', 'Logistique'
  ];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    _users = await DatabaseHelper.instance.getAllUsers();
    setState(() => _isLoading = false);
  }

  Future<void> _addUser() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _notifications.showWarning(context, 'Veuillez remplir tous les champs');
      return;
    }

    final emailExists = await DatabaseHelper.instance.isEmailExists(email);
    if (emailExists) {
      _notifications.showError(context, 'Cet email existe déjà');
      return;
    }

    setState(() => _isAdding = true);

    final newUser = User(
      email: email,
      password: password,
      name: name,
      role: _selectedRole,
      departement: _selectedDepartement,
    );

    final result = await DatabaseHelper.instance.addUser(newUser);

    setState(() => _isAdding = false);

    if (result > 0) {
      _notifications.showSuccess(context, 'Utilisateur ajouté avec succès');
      _nameController.clear();
      _emailController.clear();
      _passwordController.clear();
      await _loadUsers();
      Navigator.pop(context);
    } else {
      _notifications.showError(context, 'Erreur lors de l\'ajout');
    }
  }

  Future<void> _changeRole(User user, String newRole) async {
    await DatabaseHelper.instance.updateUserRole(user.id!, newRole);
    await _loadUsers();
    _notifications.showSuccess(context, 'Rôle de ${user.name} modifié');
  }

  Future<void> _deleteUser(User user) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer utilisateur'),
        content: Text('Voulez-vous vraiment supprimer ${user.name} ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          TextButton(
            onPressed: () async {
              await DatabaseHelper.instance.deleteUser(user.id!);
              await _loadUsers();
              if (mounted) Navigator.pop(context);
              _notifications.showSuccess(context, '${user.name} supprimé');
            },
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showAddUserDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setStateModal) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 16,
              right: 16,
              top: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: SizedBox(
                    width: 40,
                    height: 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.all(Radius.circular(2)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '➕ Ajouter un utilisateur',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nom complet',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  decoration: const InputDecoration(
                    labelText: 'Mot de passe',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'Rôle',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.badge),
                  ),
                  items: _roles.map((role) {
                    return DropdownMenuItem(value: role, child: Text(_roleDisplay[role]!));
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setStateModal(() => _selectedRole = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedDepartement,
                  decoration: const InputDecoration(
                    labelText: 'Département',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.business),
                  ),
                  items: _departements.map((dept) {
                    return DropdownMenuItem(value: dept, child: Text(dept));
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setStateModal(() => _selectedDepartement = value);
                    }
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isAdding ? null : _addUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2196F3),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isAdding
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Ajouter', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Annuler'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showRoleDialog(User user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Rôle de ${user.name}'),
        content: DropdownButtonFormField<String>(
          value: user.role,
          items: _roles.map((role) {
            return DropdownMenuItem(value: role, child: Text(_roleDisplay[role]!));
          }).toList(),
          onChanged: (newRole) {
            if (newRole != null) {
              _changeRole(user, newRole);
              Navigator.pop(context);
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des utilisateurs'),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadUsers),
          if (widget.userRole == 'admin')
            IconButton(icon: const Icon(Icons.add), onPressed: _showAddUserDialog),
        ],
      ),
      body: _users.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Aucun utilisateur', style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _users.length,
              itemBuilder: (context, index) {
                final user = _users[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _roleColor[user.role] ?? Colors.grey,
                      child: Text(user.name[0].toUpperCase()),
                    ),
                    title: Text(user.name),
                    subtitle: Text('${_roleDisplay[user.role]} • ${user.departement ?? 'Sans département'}'),
                    trailing: widget.userRole == 'admin'
                        ? PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert),
                            onSelected: (value) {
                              if (value == 'edit') {
                                _showRoleDialog(user);
                              } else if (value == 'delete') {
                                _deleteUser(user);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(value: 'edit', child: Text('Changer rôle')),
                              const PopupMenuItem(value: 'delete', child: Text('Supprimer', style: TextStyle(color: Colors.red))),
                            ],
                          )
                        : null,
                  ),
                );
              },
            ),
    );
  }
}
