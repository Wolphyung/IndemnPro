import 'package:flutter/material.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  void showNotification(BuildContext context, String title, String message, {Color backgroundColor = Colors.green}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              backgroundColor == Colors.green ? Icons.check_circle : Icons.info,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    message,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void showSuccess(BuildContext context, String message) {
    showNotification(context, 'Succès', message, backgroundColor: Colors.green);
  }

  void showError(BuildContext context, String message) {
    showNotification(context, 'Erreur', message, backgroundColor: Colors.red);
  }

  void showInfo(BuildContext context, String message) {
    showNotification(context, 'Information', message, backgroundColor: Colors.blue);
  }

  void showWarning(BuildContext context, String message) {
    showNotification(context, 'Attention', message, backgroundColor: Colors.orange);
  }
}
