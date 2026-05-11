import 'package:flutter/material.dart';
import 'package:mobile/core/theme/genbo_theme.dart';
import 'package:mobile/features/authentication/presentation/auth_gate.dart';

class GenboMobileApp extends StatelessWidget {
  const GenboMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Genbo Mobile',
      theme: buildGenboTheme(),
      home: const AuthGate(),
    );
  }
}
