
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PublishTab extends StatefulWidget {
  const PublishTab({super.key});

  @override
  State<PublishTab> createState() => _PublishTabState();
}

class _PublishTabState extends State<PublishTab> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  PlatformFile? _coverFile;
  PlatformFile? _pdfFile;
  bool _loading = false;

  Future<void> pickCover() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.image);
    if (res != null) setState(() => _coverFile = res.files.first);
  }

  Future<void> pickPdf() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (res != null) setState(() => _pdfFile = res.files.first);
  }

  Future<void> publish() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please sign in first')));
      return;
    }
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();
    if (title.isEmpty || _pdfFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Provide title and PDF file')));
      return;
    }
    setState(() => _loading = true);
    try {
      String? coverUrl;
      String? pdfUrl;
      final id = FirebaseFirestore.instance.collection('books').doc().id;
      if (_coverFile != null) {
        final ref = FirebaseStorage.instance.ref('books/$id/cover_${_coverFile!.name}');
        await ref.putData(_coverFile!.bytes!);
        coverUrl = await ref.getDownloadURL();
      }
      final pdfRef = FirebaseStorage.instance.ref('books/$id/${_pdfFile!.name}');
      await pdfRef.putData(_pdfFile!.bytes!);
      pdfUrl = await pdfRef.getDownloadURL();

      await FirebaseFirestore.instance.collection('books').doc(id).set({
        'title': title,
        'description': desc,
        'coverUrl': coverUrl ?? '',
        'pdfUrl': pdfUrl,
        'publisherId': user.uid,
        'publisherEmail': user.email,
        'publishedAt': FieldValue.serverTimestamp(),
      });

      _titleController.clear();
      _descController.clear();
      setState(() {
        _coverFile = null;
        _pdfFile = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Published successfully')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Publish failed: \$e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Book Title')),
          const SizedBox(height: 10),
          TextField(controller: _descController, decoration: const InputDecoration(labelText: 'Description')),
          const SizedBox(height: 10),
          Row(children: [
            ElevatedButton(onPressed: pickCover, child: const Text('Pick Cover Image')),
            const SizedBox(width: 12),
            _coverFile != null ? Text(_coverFile!.name) : const Text('No cover selected'),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            ElevatedButton(onPressed: pickPdf, child: const Text('Pick PDF File')),
            const SizedBox(width: 12),
            _pdfFile != null ? Text(_pdfFile!.name) : const Text('No PDF selected'),
          ]),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: _loading ? null : publish,
            child: _loading ? const CircularProgressIndicator() : const Text('Publish'),
          )
        ],
      ),
    );
  }
}
