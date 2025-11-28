import 'package:flutter/material.dart';
import 'firebase_service.dart';
import 'models/user.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';

/// This wrapper checks if user is already logged in
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final FirebaseService _service = FirebaseService();
  bool _loading = true;
  User1? _currentUser;

  @override
  void initState() {
    super.initState();
    _checkCurrentUser();
  }

  Future<void> _checkCurrentUser() async {
    final firebaseUser = _service.getCurrentFirebaseUser();
    if (firebaseUser != null) {
      final userDoc = await _service.getUserData(firebaseUser.uid);
      if (userDoc != null) {
        _currentUser = userDoc;
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_currentUser != null) {
      return DashboardScreen(user: _currentUser!);
    } else {
      return const LoginScreen();
    }
  }
}
