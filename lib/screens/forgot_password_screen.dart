import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../services/notification_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  final NotificationService _notifications = NotificationService();

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    // Vérification des champs vides
    if (email.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty) {
      _notifications.showWarning(context, 'Veuillez remplir tous les champs');
      return;
    }

    // Vérification que les mots de passe correspondent
    if (newPassword != confirmPassword) {
      _notifications.showError(context, 'Les mots de passe ne correspondent pas');
      return;
    }

    // Vérification de la longueur du mot de passe
    if (newPassword.length < 6) {
      _notifications.showError(context, 'Le mot de passe doit contenir au moins 6 caractères');
      return;
    }

    setState(() => _isLoading = true);

    // 1. Vérifier si l'email existe
    final emailExists = await DatabaseHelper.instance.isEmailExists(email);
    
    if (!emailExists) {
      setState(() => _isLoading = false);
      _notifications.showError(context, 'Aucun compte associé à cet email');
      return;
    }

    // 2. Mettre à jour le mot de passe
    final result = await DatabaseHelper.instance.updatePassword(email, newPassword);

    setState(() => _isLoading = false);

    if (result > 0) {
      _notifications.showSuccess(context, 'Mot de passe réinitialisé avec succès');
      
      // Retourner à l'écran de connexion après 1.5 secondes
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          Navigator.pop(context);
        }
      });
    } else {
      _notifications.showError(context, 'Erreur lors de la réinitialisation');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mot de passe oublié'),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Réinitialisation',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Entrez votre email et votre nouveau mot de passe',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            
            // Champ Email
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
                hintText: 'exemple@domaine.com',
              ),
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
            ),
            const SizedBox(height: 16),
            
            // Champ Nouveau mot de passe
            TextField(
              controller: _newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Nouveau mot de passe',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
                hintText: 'Minimum 6 caractères',
                helperText: '6 caractères minimum',
              ),
            ),
            const SizedBox(height: 16),
            
            // Champ Confirmation
            TextField(
              controller: _confirmPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirmer le mot de passe',
                prefixIcon: Icon(Icons.lock_outline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 32),
            
            // Bouton Réinitialiser
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _resetPassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2196F3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Réinitialiser',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Lien retour
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Retour à la connexion',
                  style: TextStyle(color: Color(0xFF2196F3)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
