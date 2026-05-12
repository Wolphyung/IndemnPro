import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/claim.dart';

class ExcelService {
  static Future<void> exportToExcel(List<Claim> claims, String userName) async {
    final excel = Excel.createExcel();
    
    final sheet = excel.sheets['Rapport'];
    if (sheet == null) return;
    
    // En-têtes
    sheet.appendRow(['Type', 'Montant (Ar)', 'Date', 'Statut', 'Description']);
    
    // Données
    for (var claim in claims) {
      sheet.appendRow([
        claim.type,
        claim.amount,
        claim.date,
        _getStatusText(claim.status),
        claim.description,
      ]);
    }
    
    // Sauvegarder
    final directory = await getTemporaryDirectory();
    final filePath = '${directory.path}/rapport_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final file = File(filePath);
    await file.writeAsBytes(excel.encode()!);
    
    await Share.shareXFiles([XFile(filePath)], text: 'Rapport IndemnPro');
  }
  
  static String _getStatusText(String status) {
    switch (status) {
      case 'en_attente': return 'En attente';
      case 'approuve': return 'Approuvé';
      case 'rejete': return 'Rejeté';
      default: return status;
    }
  }
}
