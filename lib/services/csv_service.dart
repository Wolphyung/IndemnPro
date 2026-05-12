import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import '../models/claim.dart';

class CsvService {
  static Future<String?> exportToCSV(List<Claim> claims, String userName) async {
    try {
      final List<List<dynamic>> rows = [
        ['Type', 'Montant (Ar)', 'Date', 'Statut', 'Description'],
      ];
      
      for (var claim in claims) {
        rows.add([
          claim.type,
          claim.amount,
          claim.date,
          _getStatusText(claim.status),
          claim.description,
        ]);
      }
      
      final csv = const ListToCsvConverter().convert(rows);
      final directory = await getDownloadsDirectory();
      if (directory == null) return null;
      
      final filePath = '${directory.path}/rapport_${DateTime.now().millisecondsSinceEpoch}.csv';
      final file = File(filePath);
      await file.writeAsString(csv);
      
      return filePath;
    } catch (e) {
      print('Erreur CSV: $e');
      return null;
    }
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
