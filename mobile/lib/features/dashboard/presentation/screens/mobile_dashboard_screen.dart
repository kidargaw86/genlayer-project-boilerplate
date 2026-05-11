import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/session_store.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/features/authentication/presentation/auth_scope.dart';
import 'package:mobile/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/authentication/presentation/screens/login_screen.dart';

class MobileDashboardScreen extends StatefulWidget {
  const MobileDashboardScreen({super.key});

  @override
  State<MobileDashboardScreen> createState() => _MobileDashboardScreenState();
}

class _MobileDashboardScreenState extends State<MobileDashboardScreen> {
  Future<void> _logout(BuildContext blocContext) async {
    try {
      await blocContext.read<AuthCubit>().logout();
    } catch (_) {
      // Ignore API/provider failures; local sign-out still proceeds.
    } finally {
      await SessionStore().clearAccessToken();
    }
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: GenboColors.label,
        );

    return AuthScope(
      child: Builder(
        builder: (innerContext) => Scaffold(
          appBar: AppBar(
            title: const Text('Dashboard'),
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(3),
              child: ColoredBox(
                color: GenboColors.coral,
                child: SizedBox(height: 3, width: double.infinity),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => _logout(innerContext),
                tooltip: 'Logout',
                icon: const Icon(Icons.logout),
                color: GenboColors.coral,
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Welcome', style: titleStyle),
                const SizedBox(height: 8),
                Container(
                  width: 40,
                  height: 3,
                  decoration: const BoxDecoration(
                    color: GenboColors.coral,
                    borderRadius: BorderRadius.all(Radius.circular(2)),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'You are signed in to Genbo mobile.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
