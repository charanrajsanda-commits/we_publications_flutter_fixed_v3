import 'package:flutter/material.dart';

class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key});

  final List<String> services = const [
    'Publish your book online',
    'Reach readers globally',
    'Get reviews and feedback',
    'Secure cloud storage for your books',
    'Manage your publications easily'
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: services.length,
      itemBuilder: (context, index) {
        return Card(
          child: ListTile(
            leading: const Icon(Icons.check_circle_outline),
            title: Text(services[index]),
          ),
        );
      },
    );
  }
}
