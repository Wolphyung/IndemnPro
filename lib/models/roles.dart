import 'package:flutter/material.dart';

class AppRole {
  static const String EMPLOYE = 'employe';
  static const String MANAGER = 'manager';
  static const String RH = 'rh';
  static const String FINANCE = 'finance';
  static const String DIRECTEUR = 'directeur';
  static const String ADMIN = 'admin';

  static List<String> getAllRoles() {
    return [EMPLOYE, MANAGER, RH, FINANCE, DIRECTEUR, ADMIN];
  }

  static String getDisplayName(String role) {
    switch (role) {
      case EMPLOYE: return '👤 Employé';
      case MANAGER: return '👔 Manager';
      case RH: return '👥 Ressources Humaines';
      case FINANCE: return '💰 Finance';
      case DIRECTEUR: return '🎯 Directeur';
      case ADMIN: return '👑 Administrateur';
      default: return role;
    }
  }

  static String getDescription(String role) {
    switch (role) {
      case EMPLOYE: return 'Créer et suivre vos demandes';
      case MANAGER: return 'Valider les demandes de votre équipe';
      case RH: return 'Gérer les utilisateurs et voir toutes les demandes';
      case FINANCE: return 'Approuver les paiements et exporter les rapports';
      case DIRECTEUR: return 'Vue globale des indicateurs clés';
      case ADMIN: return 'Gestion complète du système';
      default: return '';
    }
  }

  static Color getColor(String role) {
    switch (role) {
      case EMPLOYE: return Colors.blue;
      case MANAGER: return Colors.orange;
      case RH: return Colors.purple;
      case FINANCE: return Colors.green;
      case DIRECTEUR: return Colors.indigo;
      case ADMIN: return Colors.red;
      default: return Colors.grey;
    }
  }
}

class Permissions {
  static const CREATE_CLAIM = 'create_claim';
  static const VIEW_MY_CLAIMS = 'view_my_claims';
  static const VIEW_ALL_CLAIMS = 'view_all_claims';
  static const VALIDATE_CLAIM = 'validate_claim';
  static const APPROVE_PAYMENT = 'approve_payment';
  static const VIEW_USERS = 'view_users';
  static const MANAGE_USERS = 'manage_users';
  static const VIEW_REPORTS = 'view_reports';
  static const EXPORT_DATA = 'export_data';
  static const VIEW_STATS = 'view_stats';
  static const MANAGE_SYSTEM = 'manage_system';

  static Map<String, List<String>> getRolePermissions() {
    return {
      AppRole.EMPLOYE: [
        CREATE_CLAIM,
        VIEW_MY_CLAIMS,
        VIEW_REPORTS,
        EXPORT_DATA,
      ],
      AppRole.MANAGER: [
        CREATE_CLAIM,
        VIEW_MY_CLAIMS,
        VIEW_ALL_CLAIMS,
        VALIDATE_CLAIM,
        VIEW_REPORTS,
        EXPORT_DATA,
        VIEW_STATS,
      ],
      AppRole.RH: [
        VIEW_ALL_CLAIMS,
        VIEW_USERS,
        MANAGE_USERS,
        VIEW_REPORTS,
        EXPORT_DATA,
        VIEW_STATS,
      ],
      AppRole.FINANCE: [
        VIEW_ALL_CLAIMS,
        APPROVE_PAYMENT,
        VIEW_REPORTS,
        EXPORT_DATA,
        VIEW_STATS,
      ],
      AppRole.DIRECTEUR: [
        VIEW_ALL_CLAIMS,
        VIEW_REPORTS,
        EXPORT_DATA,
        VIEW_STATS,
      ],
      AppRole.ADMIN: [
        CREATE_CLAIM,
        VIEW_ALL_CLAIMS,
        VALIDATE_CLAIM,
        APPROVE_PAYMENT,
        VIEW_USERS,
        MANAGE_USERS,
        VIEW_REPORTS,
        EXPORT_DATA,
        VIEW_STATS,
        MANAGE_SYSTEM,
      ],
    };
  }

  static bool hasPermission(String role, String permission) {
    final permissions = getRolePermissions()[role] ?? [];
    return permissions.contains(permission);
  }
}
