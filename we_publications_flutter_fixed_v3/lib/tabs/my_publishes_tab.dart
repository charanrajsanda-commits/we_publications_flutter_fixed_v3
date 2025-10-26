
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class MyPublishesTab extends StatelessWidget {
  const MyPublishesTab({super.key});

  Future<void> _deleteBook(BuildContext context, String id, String pdfUrl, String? coverUrl) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete book'),
        content: const Text('Are you sure you want to delete this book?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      // delete storage files
      if (pdfUrl.isNotEmpty) {
        try { await FirebaseStorage.instance.refFromURL(pdfUrl).delete(); } catch (_) {}
      }
      if (coverUrl != null && coverUrl.isNotEmpty) {
        try { await FirebaseStorage.instance.refFromURL(coverUrl).delete(); } catch (_) {}
      }
    } catch (_) {}
    await FirebaseFirestore.instance.collection('books').doc(id).delete();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return const Center(child: Text('Please sign in to view your publishes'));
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('books').where('publisherId', isEqualTo: userId).orderBy('publishedAt', descending: true).snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snap.data!.docs;
        if (docs.isEmpty) return const Center(child: Text('You have not published any books yet'));
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final book = docs[index];
            final data = book.data() as Map<String, dynamic>;
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: ListTile(
                leading: data['coverUrl'] != null && (data['coverUrl'] as String).isNotEmpty
                    ? Image.network(data['coverUrl'], width: 60, height: 60, fit: BoxFit.cover)
                    : const Icon(Icons.book, size: 48),
                title: Text(data['title'] ?? 'No title'),
                subtitle: Text(data['description'] ?? ''),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteBook(context, book.id, data['pdfUrl'] ?? '', data['coverUrl']),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
