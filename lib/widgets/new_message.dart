import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NewMessage extends StatefulWidget {
  // ✅ otherUserId को कंस्ट्रक्टर में जोड़ा गया
  const NewMessage({super.key, required this.otherUserId});

  final String otherUserId; // ✅ otherUserId को स्टोर करने के लिए वेरिएबल

  @override
  State<NewMessage> createState() => _NewMessageState();
}

class _NewMessageState extends State<NewMessage> {
  final _messageController = TextEditingController();
  final supabase = Supabase.instance.client;
  var _isSending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitMessage() async {
    final enteredMessage = _messageController.text.trim();

    if (enteredMessage.isEmpty) {
      return;
    }

    FocusScope.of(context).unfocus();
    _messageController.clear();

    setState(() {
      _isSending = true;
    });

    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("You must be logged in to send a message.")),
        );
        return;
      }

      final userData = await supabase
          .from('users')
          .select('username, image_url')
          .eq('id', user.id)
          .single();

      // ✅ मैसेज को डेटाबेस में इंसर्ट करते समय other_user_id भी जोड़ा गया
      await supabase.from('messages').insert({
        'text': enteredMessage,
        'user_id': user.id, // मैसेज भेजने वाला
        'other_user_id': widget.otherUserId, // ✅ मैसेज प्राप्त करने वाला (जोड़ा गया)
        'username': userData['username'],
        'user_image': userData['image_url'],
        'created_at': DateTime.now().toIso8601String(),
      });

    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sending message: ${error.toString()}')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 15, right: 1, bottom: 14),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              textCapitalization: TextCapitalization.sentences,
              autocorrect: true,
              enableSuggestions: true,
              decoration:
              const InputDecoration(labelText: "Send a message..."),
            ),
          ),
          if (_isSending)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0),
              child: SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(),
              ),
            )
          else
            IconButton(
              onPressed: _submitMessage,
              icon: const Icon(Icons.send),
              color: Theme.of(context).primaryColor,
            ),
        ],
      ),
    );
  }
}