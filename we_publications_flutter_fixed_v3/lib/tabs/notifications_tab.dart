import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationsTab extends StatelessWidget {
  const NotificationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final booksRef = FirebaseFirestore.instance.collection('books');
    return StreamBuilder<QuerySnapshot>(
      stream: booksRef.orderBy('publishedAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final books = snapshot.data!.docs;
        if (books.isEmpty) return const Center(child: Text('No notifications yet'));

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: books.length,
          itemBuilder: (context, index) {
            final book = books[index].data() as Map<String, dynamic>;
            final publishedAt = (book['publishedAt'] as Timestamp).toDate();
            return ListTile(
              leading: book['logo'] != null
                  ? Image.network(book['logo'], width: 50, height: 50, fit: BoxFit.cover)
                  : const Icon(Icons.book),
              title: Text('New Book: ${book['title']}'),
              subtitle: Text('Published at: ${publishedAt.toLocal()}'),
            );
          },
        );
      },
    );
  }
}
