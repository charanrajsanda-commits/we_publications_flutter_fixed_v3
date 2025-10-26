// tabs/account_tab.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  Future<void> deleteAccount(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      // Delete all books of user
      final books = await FirebaseFirestore.instance
          .collection('books')
          .where('publisherId', isEqualTo: user.uid)
          .get();
      for (var doc in books.docs) {
        await FirebaseFirestore.instance.collection('books').doc(doc.id).delete();
      }

      // Delete user account
      await user.delete();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account deleted')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        ElevatedButton(onPressed: () => logout(context), child: const Text('Logout')),
        const SizedBox(height: 10),
        ElevatedButton(onPressed: () => deleteAccount(context), child: const Text('Delete Account')),
      ]),
    );
  }
}
