import 'package:flutter/material.dart';
import 'package:mobile/core/session_store.dart';
import 'package:mobile/core/widgets/app_splash_screen.dart';
import 'package:mobile/features/authentication/presentation/screens/login_screen.dart';
import 'package:mobile/features/dashboard/presentation/screens/mobile_dashboard_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _sessionStore = SessionStore();
  bool? _isAuthenticated;

  @override
  void initState() {
    super.initState();
    _bootstrapAuthState();
  }

  Future<void> _bootstrapAuthState() async {
    final token = await _sessionStore.getAccessToken();
    if (!mounted) return;
    setState(() {
      _isAuthenticated = token != null && token.isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isAuthenticated == null) {
      return const AppSplashScreen();
    }

    return _isAuthenticated! ? const MobileDashboardScreen() : const LoginScreen();
  }
}
