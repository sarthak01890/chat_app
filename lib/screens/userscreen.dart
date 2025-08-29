// lib/screens/users.dart

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUserId = Supabase.instance.client.auth.currentUser!.id;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select a User to Chat With'),
      ),
      body: StreamBuilder(
        // Supabase से users टेबल को स्ट्रीम करें
        stream: Supabase.instance.client.from('users').stream(primaryKey: ['id']),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Error loading users.'));
          }

          final users = snapshot.data ?? [];
          if (users.isEmpty) {
            return const Center(child: Text('No other users found.'));
          }

          // वर्तमान उपयोगकर्ता को सूची से हटा दें
          final filteredUsers = users.where((user) => user['id'] != currentUserId).toList();

          return ListView.builder(
            itemCount: filteredUsers.length,
            itemBuilder: (context, index) {
              final user = filteredUsers[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: NetworkImage(user['image_url']),
                ),
                title: Text(user['username']),
                onTap: () {
                  // इस उपयोगकर्ता के साथ चैट शुरू करें
                  // (यहां आपको ChatScreen पर नेविगेट करने का लॉजिक जोड़ना होगा)
                },
              );
            },
          );
        },
      ),
    );
  }
}