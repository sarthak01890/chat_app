// file: lib/screens/chat.dart

import 'package:chat_app/widgets/chat_messages.dart';
import 'package:chat_app/widgets/new_message.dart';
// import 'package:firebase_messaging/firebase_messaging.dart'; // ✅ FCM import हटाया गया
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.otherUserId});

  final String otherUserId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // Method to set up push notifications. (यह कमेंटेड रहेगा)
  // void setupPushNotifications() async {
  //   final fcm = FirebaseMessaging.instance;
  //   await fcm.requestPermission();
  //
  //   final token = await fcm.getToken();
  //   print('FCM Token: $token');
  // }

  @override
  void initState() {
    super.initState();
    // Call the setup method when the state is initialized. (यह कमेंटेड रहेगा)
    // setupPushNotifications();
  } // ✅ यहाँ मिसिंग क्लोजिंग ब्रेज़ जोड़ा गया

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        actions: [
          // Logout button
          IconButton(
            onPressed: () {
              // Sign out the user
              Supabase.instance.client.auth.signOut();
            },
            icon: const Icon(Icons.exit_to_app),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            // ✅ otherUserId को ChatMessages में पास किया गया
            child: ChatMessages(otherUserId: widget.otherUserId),
          ),
          // ✅ NewMessage को भी otherUserId पास किया गया
          NewMessage(otherUserId: widget.otherUserId),
        ],
      ),
    );
  }
}