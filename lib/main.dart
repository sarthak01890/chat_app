import 'package:chat_app/screens/chat.dart';
import 'package:chat_app/screens/splash.dart';
import 'package:chat_app/screens/userscreen.dart';
import 'package:flutter/material.dart';

import 'package:chat_app/screens/auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // ✅ supabase import
import 'package:firebase_core/firebase_core.dart'; // ⭐ Firebase Core import करें


// ✅ Global supabase client instance
final supabase = Supabase.instance.client;

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Flutter बाइंडिंग्स सुनिश्चित करें

  // ⭐ Firebase को इनिशियलाइज करें (बिना options के, क्योंकि firebase_options.dart नहीं है)
  await Firebase.initializeApp();

  // ✅ Supabase को इनिशियलाइज करें
  await Supabase.initialize(
    url: 'https://kfxfxmqurocdtorisgul.supabase.co', // 🔹 Supabase project URL
    anonKey:
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtmeGZ4bXF1cm9jZHRvcmlzZ3VsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTYyNDM3NjIsImV4cCI6MjA3MTgxOTc2Mn0.zxHUTz-UgjSmX7l0EYkoiieI4w2svxJj1KblJQCrwfU',
  );

  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FlutterChat',
      theme: ThemeData().copyWith(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 63, 17, 177),
        ),
      ),

      // ✅ Auth state listener
      home: StreamBuilder<AuthState>(
        stream: supabase.auth.onAuthStateChange,
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SplashScreen();
          }

          // ✅ Agar user login hai to ChatScreen
          final session = snapshot.data?.session;
          if (session != null) {
            return const UsersScreen();
          }

          // ✅ Agar user login nahi hai to AuthScreen
          return const AuthScreen();
        },
      ),
    );
  }
}