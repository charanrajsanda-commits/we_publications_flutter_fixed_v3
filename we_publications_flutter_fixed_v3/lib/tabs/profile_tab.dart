
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  User? user;
  String? photoUrl;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    if (user == null) return;
    final doc = await FirebaseFirestore.instance.collection('users').doc(user!.uid).get();
    if (doc.exists) {
      setState(() {
        photoUrl = doc.data()?['photoUrl'] as String?;
      });
    } else {
      setState(() {
        photoUrl = user!.photoURL;
      });
    }
  }

  Future<void> _pickAndUpload() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.gallery, maxWidth: 800);
    if (img == null) return;
    setState(() => _loading = true);
    try {
      final ref = FirebaseStorage.instance.ref('profile_images/${user!.uid}');
      final bytes = await img.readAsBytes();
      await ref.putData(bytes);
      final url = await ref.getDownloadURL();
      await FirebaseFirestore.instance.collection('users').doc(user!.uid).set({'photoUrl': url}, SetOptions(merge: true));
      setState(() => photoUrl = url);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: \$e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _deleteAccount() async {
    if (user == null) return;
    try {
      // delete user files
      final booksSnap = await FirebaseFirestore.instance.collection('books').where('publisherId', isEqualTo: user!.uid).get();
      for (final b in booksSnap.docs) {
        final d = b.data();
        try { if (d['pdfUrl'] != null && (d['pdfUrl'] as String).isNotEmpty) await FirebaseStorage.instance.refFromURL(d['pdfUrl']).delete(); } catch (_) {}
        try { if (d['coverUrl'] != null && (d['coverUrl'] as String).isNotEmpty) await FirebaseStorage.instance.refFromURL(d['coverUrl']).delete(); } catch (_) {}
        await b.reference.delete();
      }
      // delete profile image
      try { await FirebaseStorage.instance.ref('profile_images/${user!.uid}').delete(); } catch (_) {}
      // delete user doc
      await FirebaseFirestore.instance.collection('users').doc(user!.uid).delete();
      // delete auth account
      await user!.delete();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account deleted')));
      setState(() { user = null; photoUrl = null; });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Delete failed: \$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    user = FirebaseAuth.instance.currentUser;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundImage: photoUrl != null && photoUrl!.isNotEmpty
                ? NetworkImage(photoUrl!)
                : const AssetImage('assets/default_profile.png') as ImageProvider,
          ),
          const SizedBox(height: 12),
          Text(user?.displayName ?? 'Guest', style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 6),
          Text(user?.email ?? ''),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _loading ? null : _pickAndUpload,
            child: _loading ? const CircularProgressIndicator() : const Text('Upload Profile Photo'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              setState(() { user = null; photoUrl = null; });
            },
            child: const Text('Logout'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Confirm delete'),
                  content: const Text('Delete your account and all data?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
                    TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
                  ],
                ),
              );
              if (confirm == true) await _deleteAccount();
            },
            child: const Text('Delete Account'),
          ),
        ],
      ),
    );
  }
}
