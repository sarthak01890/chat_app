import 'dart:io';
import 'dart:typed_data'; // Add this import for Uint8List
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Add this import for kIsWeb

import '../widgets/user_image_picker.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();

  var _isLogin = true;
  var _isAuthenticating = false;

  // State variables to hold form input
  var _enteredEmail = '';
  var _enteredUsername = ''; // New variable for username
  var _enteredPassword = '';
  File? _selectedImage;
  Uint8List? _selectedImageBytes; // For web image picking

  Future<void> _submit() async {
    final isValid = _form.currentState!.validate();
    // Also validate that an image is picked during signup
    if (!isValid || (!_isLogin && (_selectedImage == null && _selectedImageBytes == null))) {
      return;
    }

    _form.currentState!.save();

    final supabase = Supabase.instance.client;
    Uint8List? fileBytes;
    String? fileExtension;

    // Prepare image bytes if signing up
    if (!_isLogin) {
      if (kIsWeb) {
        if (_selectedImageBytes == null) return;
        fileBytes = _selectedImageBytes!;
        fileExtension = 'png'; // Assuming png for web uploads
      } else {
        if (_selectedImage == null) return;
        fileBytes = await _selectedImage!.readAsBytes();
        fileExtension = _selectedImage!.path.split('.').last;
      }
    }

    try {
      setState(() {
        _isAuthenticating = true;
      });

      if (_isLogin) {
        // --- LOGIN LOGIC ---
        // The _enteredEmail variable now holds either an email or a username.
        final isEmail = _enteredEmail.contains('@');
        String emailToLogin;

        if (isEmail) {
          // If it's an email, use it directly.
          emailToLogin = _enteredEmail;
        } else {
          // If it's a username, query the database to find the associated email.
          // We fetch a list and check if it's empty to avoid the .single() error.
          final List<dynamic> response = await supabase
              .from('users')
              .select('email')
              .eq('username', _enteredEmail);

          if (response.isEmpty) {
            // If no user is found, throw a clear error.
            throw 'User not found. Please check your username or sign up.';
          }

          // If a user is found, get the email from the first result.
          emailToLogin = response[0]['email'];
        }

        // Sign in with the determined email.
        await supabase.auth.signInWithPassword(
          email: emailToLogin,
          password: _enteredPassword,
        );
      } else {
        // --- SIGNUP LOGIC ---
        // 1. Sign up the user with email and password.
        final AuthResponse res = await supabase.auth.signUp(
          email: _enteredEmail,
          password: _enteredPassword,
        );

        // 2. Check if signup was successful and an image was picked.
        if (res.user != null && fileBytes != null) {
          final userId = res.user!.id;
          final imagePath = 'user_images/$userId.$fileExtension';

          // 3. Upload the user's profile image.
          await supabase.storage.from('chatimages').uploadBinary(
            imagePath,
            fileBytes,
            fileOptions: const FileOptions(upsert: true),
          );

          // 4. Get the public URL of the uploaded image.
          final publicUrl = supabase.storage.from('chatimages').getPublicUrl(imagePath);
          debugPrint("✅ Image uploaded at: $publicUrl");

          // 5. Insert the new user's data into the 'users' table.
          await supabase.from("users").insert({
            "id": userId, // It's good practice to insert the user ID
            "username": _enteredUsername, // Save the entered username
            "email": _enteredEmail,
            "image_url": publicUrl,
            "created_at": DateTime.now().toIso8601String(),
          });
        }
      }
    } on AuthException catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Authentication Error: ${error.message}")),
      );
    } catch (error) {
      // This will catch errors from the username lookup if the user doesn't exist.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred: ${error.toString()}")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isAuthenticating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_isLogin)
                    UserImagePicker(
                      onPickImage: (pickedImage) {
                        if (kIsWeb) {
                          _selectedImageBytes = pickedImage;
                          _selectedImage = null;
                        } else {
                          _selectedImage = pickedImage;
                          _selectedImageBytes = null;
                        }
                      },
                    ),
                  // --- Email / Username Field ---
                  TextFormField(
                    decoration: InputDecoration(
                        labelText: _isLogin ? 'Email or Username' : 'Email Address'),
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    textCapitalization: TextCapitalization.none,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a valid value.';
                      }
                      // Basic email validation for signup
                      if (!_isLogin && !value.contains('@')) {
                        return 'Please enter a valid email address.';
                      }
                      return null;
                    },
                    onSaved: (value) {
                      _enteredEmail = value!;
                    },
                  ),
                  // --- Username Field (Signup only) ---
                  if (!_isLogin)
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Username'),
                      enableSuggestions: false,
                      validator: (value) {
                        if (value == null || value.trim().length < 4) {
                          return 'Please enter at least 4 characters.';
                        }
                        return null;
                      },
                      onSaved: (value) {
                        _enteredUsername = value!;
                      },
                    ),
                  // --- Password Field ---
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Password'),
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.trim().length < 6) {
                        return 'Password must be at least 6 characters long.';
                      }
                      return null;
                    },
                    onSaved: (value) {
                      _enteredPassword = value!;
                    },
                  ),
                  const SizedBox(height: 12),
                  if (_isAuthenticating) const CircularProgressIndicator(),
                  if (!_isAuthenticating)
                    ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                        Theme.of(context).colorScheme.primaryContainer,
                      ),
                      child: Text(_isLogin ? 'Login' : 'Signup'),
                    ),
                  if (!_isAuthenticating)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _isLogin = !_isLogin;
                        });
                      },
                      child: Text(
                        _isLogin
                            ? 'Create an account'
                            : 'I already have an account',
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
