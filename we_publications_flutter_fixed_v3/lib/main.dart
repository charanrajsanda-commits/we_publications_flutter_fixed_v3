
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

// Tabs
import 'tabs/home_tab.dart';
import 'tabs/publish_tab.dart';
import 'tabs/my_publishes_tab.dart';
import 'tabs/profile_tab.dart';
import 'tabs/about_us_tab.dart';
import 'tabs/notifications_tab.dart';
import 'tabs/services_tab.dart';

// Auth screens
import 'auth/login_screen.dart';
import 'auth/register_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'W.E Publications',
      theme: ThemeData(primarySwatch: Colors.brown),
      home: const AuthGate(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) {
          return const RootScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});
  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  Widget _current = const HomeTab();
  String _title = 'Home';

  void _open(Widget w, String title) {
    setState(() {
      _current = w;
      _title = title;
    });
    Navigator.of(context).pop(); // close drawer
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(title: Text(_title)),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                accountName: Text(user?.displayName ?? 'Guest'),
                accountEmail: Text(user?.email ?? 'Not signed in'),
                currentAccountPicture: CircleAvatar(
                  backgroundImage: user?.photoURL != null
                      ? NetworkImage(user!.photoURL!)
                      : const AssetImage('assets/default_profile.png') as ImageProvider,
                ),
              ),
              ListTile(leading: const Icon(Icons.home), title: const Text('Home'), onTap: () => _open(const HomeTab(), 'Home')),
              ListTile(leading: const Icon(Icons.publish), title: const Text('Publish'), onTap: () => _open(const PublishTab(), 'Publish')),
              ListTile(leading: const Icon(Icons.book), title: const Text('My Publishes'), onTap: () => _open(const MyPublishesTab(), 'My Publishes')),
              ListTile(leading: const Icon(Icons.notifications), title: const Text('Notifications'), onTap: () => _open(const NotificationsTab(), 'Notifications')),
              ListTile(leading: const Icon(Icons.info), title: const Text('About Us'), onTap: () => _open(const AboutUsTab(), 'About Us')),
              ListTile(leading: const Icon(Icons.miscellaneous_services), title: const Text('Services'), onTap: () => _open(const ServicesTab(), 'Services')),
              ListTile(leading: const Icon(Icons.person), title: const Text('Profile'), onTap: () => _open(const ProfileTab(), 'Profile')),
              const Spacer(),
              ListTile(
                leading: const Icon(Icons.exit_to_app),
                title: const Text('Sign out'),
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                  setState(() {
                    _current = const HomeTab();
                    _title = 'Home';
                  });
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
      body: _current,
    );
  }
}
