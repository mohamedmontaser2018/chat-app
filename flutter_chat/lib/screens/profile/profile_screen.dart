import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // In a real app we'd fetch fresh data or manage local state for edits
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage:
                        user?['avatar'] != 'default.png' &&
                            user?['avatar'] != null
                        ? NetworkImage(
                            'http://10.0.2.2:5000/uploads/${user!['avatar']}',
                          )
                        : null,
                    child:
                        user?['avatar'] == 'default.png' ||
                            user?['avatar'] == null
                        ? Text(
                            user?['name'][0].toUpperCase() ?? 'U',
                            style: const TextStyle(fontSize: 40),
                          )
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            TextFormField(
              initialValue: user?['name'] ?? '',
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: user?['email'] ?? '',
              decoration: const InputDecoration(labelText: 'Email'),
              enabled: false,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                // Handle update profile logic
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile updated (mock)')),
                );
              },
              child: const SizedBox(
                width: double.infinity,
                child: Center(child: Text('Save Changes')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
