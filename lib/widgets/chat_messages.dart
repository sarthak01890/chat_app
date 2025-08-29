import 'package:chat_app/main.dart';
import 'package:chat_app/widgets/message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatMessages extends StatelessWidget {
  const ChatMessages({super.key, required this.otherUserId});

  final String otherUserId;

  @override
  Widget build(BuildContext context) {
    final authenticatedUser = supabase.auth.currentUser;
    final currentUserId = authenticatedUser!.id;

    final messagesStream = supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
    // ✅ यहाँ सही OR फ़िल्टर लगाया गया है
        .order('and(user_id.eq.$currentUserId,other_user_id.eq.$otherUserId),and(user_id.eq.$otherUserId,other_user_id.eq.$currentUserId)');

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: messagesStream,
      builder: (ctx, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Something went wrong: ${snapshot.error}'),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text('No messages found'),
          );
        }

        final loadedMessages = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.only(
            bottom: 40,
            left: 13,
            right: 13,
          ),
          reverse: true,
          itemCount: loadedMessages.length,
          itemBuilder: (ctx, index) {
            final chatMessage = loadedMessages[index];

            final nextChatMessage = (index + 1) < loadedMessages.length
                ? loadedMessages[index + 1]
                : null;

            final currentMessageUserId = chatMessage['user_id'];
            final nextMessageUserId =
            nextChatMessage != null ? nextChatMessage['user_id'] : null;

            final nextUserIsSame = nextMessageUserId == currentMessageUserId;

            final isMe = authenticatedUser?.id == currentMessageUserId;

            if (nextUserIsSame) {
              return MessageBubble.next(
                message: chatMessage['text'],
                isMe: isMe,
              );
            } else {
              return MessageBubble.first(
                userImage: chatMessage['user_image'],
                username: chatMessage['username'],
                message: chatMessage['text'],
                isMe: isMe,
              );
            }
          },
        );
      },
    );
  }
}