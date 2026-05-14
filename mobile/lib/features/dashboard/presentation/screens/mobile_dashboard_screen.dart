import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/session_store.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/features/authentication/presentation/auth_scope.dart';
import 'package:mobile/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/authentication/presentation/screens/login_screen.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:mobile/features/dashboard/presentation/widgets/dashboard_account_tab.dart';
import 'package:mobile/features/dashboard/presentation/widgets/dashboard_home_tab.dart';
import 'package:mobile/features/dashboard/presentation/widgets/dashboard_order_tab.dart';

class MobileDashboardScreen extends StatelessWidget {
  const MobileDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      child: BlocProvider(
        create: (_) => DashboardCubit.create(),
        child: const _DashboardShell(),
      ),
    );
  }
}

class _DashboardShell extends StatefulWidget {
  const _DashboardShell();

  @override
  State<_DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<_DashboardShell> {
  int _tabIndex = 0;
  bool _sessionReady = false;

  static const _titles = ['Home', 'Order', 'Account'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await context.read<AuthCubit>().bootstrapSessionFromStore();
      if (!mounted) return;
      context.read<DashboardCubit>().load();
      setState(() => _sessionReady = true);
    });
  }

  void _onAccountBack() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
      return;
    }
    setState(() => _tabIndex = 0);
  }

  Future<void> _logout() async {
    try {
      await context.read<AuthCubit>().logout();
    } catch (_) {
      // Ignore API/provider failures; local sign-out still proceeds.
    } finally {
      await SessionStore().clearAllTokens();
    }
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final showAppBar = _tabIndex != 0 && _tabIndex != 2;
    if (!_sessionReady) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: showAppBar
          ? AppBar(
              title: Text(_titles[_tabIndex]),
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(3),
                child: ColoredBox(
                  color: GenboColors.coral,
                  child: SizedBox(height: 3, width: double.infinity),
                ),
              ),
            )
          : null,
      body: IndexedStack(
        index: _tabIndex,
        children: [
          const DashboardHomeTab(),
          const DashboardOrderTab(),
          DashboardAccountTab(
            onSignOut: _logout,
            onBack: _onAccountBack,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: GenboColors.coral,
        unselectedItemColor: GenboColors.hint,
        onTap: (index) => setState(() => _tabIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Order',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
