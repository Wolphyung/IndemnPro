import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import '../models/claim.dart';

class PdfService {
  static Future<String?> exportReport(
    List<Claim> claims,
    String userName,
    String userRole,
  ) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          build: (context) => [
            pw.Header(
              level: 0,
              child: pw.Text('Rapport des indemnités', style: pw.TextStyle(fontSize: 24)),
            ),
            pw.SizedBox(height: 20),
            pw.Text('Genere le: ${DateTime.now().toString().substring(0, 16)}'),
            pw.SizedBox(height: 10),
            pw.Text('Utilisateur: $userName ($userRole)'),
            pw.SizedBox(height: 20),
            
            pw.Container(
              padding: pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Statistiques', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 10),
                  pw.Text('Total demandes: ${claims.length}'),
                  pw.Text('En attente: ${claims.where((c) => c.status == 'en_attente').length}'),
                  pw.Text('Approuvees: ${claims.where((c) => c.status == 'approuve').length}'),
                  pw.Text('Rejetees: ${claims.where((c) => c.status == 'rejete').length}'),
                  pw.Text('Montant total: ${claims.fold(0.0, (sum, c) => sum + c.amount).toStringAsFixed(0)} Ar'),
                ],
              ),
            ),
            pw.SizedBox(height: 20),
            
            pw.Table(
              border: pw.TableBorder.all(),
              children: [
                pw.TableRow(
                  children: [
                    pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text('Type', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text('Montant', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text('Date', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                    pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text('Statut', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                  ],
                ),
                ...claims.map((claim) => pw.TableRow(
                  children: [
                    pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text(claim.type)),
                    pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text('${claim.amount.toStringAsFixed(0)} Ar')),
                    pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text(claim.date)),
                    pw.Padding(padding: pw.EdgeInsets.all(8), child: pw.Text(
                      claim.status == 'approuve' ? 'APPROUVE' : 
                      (claim.status == 'rejete' ? 'REJETE' : 'EN ATTENTE')
                    )),
                  ],
                )),
              ],
            ),
          ],
        ),
      );

      final output = await getDownloadsDirectory();
      if (output == null) return null;
      
      final file = File('${output.path}/rapport_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(await pdf.save());
      
      return file.path;
    } catch (e) {
      print('Erreur PDF: $e');
      return null;
    }
  }
}
