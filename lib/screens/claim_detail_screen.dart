import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/claim.dart';

class ClaimDetailScreen extends StatefulWidget {
  final Claim claim;

  const ClaimDetailScreen({super.key, required this.claim});

  @override
  State<ClaimDetailScreen> createState() => _ClaimDetailScreenState();
}

class _ClaimDetailScreenState extends State<ClaimDetailScreen> {
  List<Map<String, dynamic>> _comments = [];
  final TextEditingController _commentController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  Future<void> _loadComments() async {
    setState(() => _isLoading = true);
    _comments = await DatabaseHelper.instance.getCommentsForClaim(widget.claim.id!);
    setState(() => _isLoading = false);
  }

  Future<void> _addComment() async {
    final comment = _commentController.text.trim();
    if (comment.isEmpty) return;

    await DatabaseHelper.instance.addComment(widget.claim.id!, 1, comment);
    _commentController.clear();
    await _loadComments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.claim.type),
        backgroundColor: const Color(0xFF2196F3),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('📋 Détails', style: TextStyle(fontWeight: FontWeight.bold)),
                          const Divider(),
                          Text('Montant: ${widget.claim.amount.toStringAsFixed(0)} Ar'),
                          Text('Date: ${widget.claim.date}'),
                          Text('Statut: ${_getStatusText(widget.claim.status)}'),
                          Text('Description: ${widget.claim.description}'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('💬 Commentaires', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (_isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (_comments.isEmpty)
                    const Text('Aucun commentaire', style: TextStyle(color: Colors.grey))
                  else
                    ..._comments.map((c) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(c['comment']),
                        subtitle: Text('Le ${c['created_at'].substring(0, 10)}'),
                        leading: const Icon(Icons.comment, color: Colors.blue),
                      ),
                    )),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    decoration: const InputDecoration(
                      hintText: 'Ajouter un commentaire...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send, color: Color(0xFF2196F3)),
                  onPressed: _addComment,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'en_attente': return '⏳ En attente';
      case 'approuve': return '✅ Approuvé';
      case 'rejete': return '❌ Rejeté';
      default: return status;
    }
  }
}
