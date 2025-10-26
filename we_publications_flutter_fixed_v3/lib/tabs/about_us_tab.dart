
import 'package:flutter/material.dart';

class AboutUsTab extends StatelessWidget {
  const AboutUsTab({super.key});

  final List<Map<String, String>> admins = const [
    {
      'name': 'Charanraj',
      'role': 'CEO',
      'email': 'charanraj.sanda@gmail.com',
      'qualification': 'MBA,Btech',
      'image': 'assets/default_profile.png',
    },
    {
      'name': 'Sandhya.R',
      'role': 'CTO',
      'email': 'sandhya_r@gmail.com',
      'qualification': 'Mtech',
      'image': 'assets/default_profile.png',
    },
    {
      'name': 'Pranav Reddy',
      'role': 'COO',
      'email': 'pranavreddy@gmail.com',
      'qualification': 'Mtech',
      'image': 'assets/default_profile.png',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: admins.length,
      itemBuilder: (context, index) {
        final admin = admins[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            leading: CircleAvatar(
              radius: 28,
              backgroundImage: AssetImage(admin['image']!),
            ),
            title: Text('${admin['role']} - ${admin['name']}'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Email: ${admin['email']}'),
                Text('Qualification: ${admin['qualification']}'),
              ],
            ),
          ),
        );
      },
    );
  }
}
