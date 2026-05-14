import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/core/widgets/genbo_curved_screen_header.dart';
import 'package:mobile/core/widgets/genbo_curved_screen_heading_row.dart';
import 'package:mobile/features/authentication/data/models/user.dart';
import 'package:mobile/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/authentication/presentation/cubit/auth_state.dart';
import 'package:mobile/features/authentication/presentation/screens/change_password_screen.dart';

/// Routes opened from the account menu card (and profile header).
enum _AccountMenuRoute {
  profileQuick,
  themes,
  settings,
  notification,
  hotkeys,
  downloadApps,
  referrals,
  help,
  trash,
}

String _nameInitials(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';
  final parts =
      trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.length == 1) {
    final p = parts.single;
    if (p.length >= 2) return p.substring(0, 2).toUpperCase();
    return p.toUpperCase();
  }
  final a = parts.first;
  final b = parts.last;
  return '${a[0]}${b[0]}'.toUpperCase();
}

class DashboardAccountTab extends StatelessWidget {
  const DashboardAccountTab({
    super.key,
    required this.onSignOut,
    required this.onBack,
  });

  final VoidCallback onSignOut;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final user = state.maybeWhen(
          authenticated: (u, _) => u,
          orElse: () => null,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: _AccountCurvedProfileBlock(
                      user: user,
                      onBackPressed: onBack,
                      onSettingsPressed: () => _openChangePassword(context),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                      child: _AccountMenuCard(
                        onNavigate: (route) =>
                            _navigateAccountMenu(context, route),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _AccountBottomLogoutBar(onSignOut: onSignOut),
          ],
        );
      },
    );
  }

  static void _navigateAccountMenu(
    BuildContext context,
    _AccountMenuRoute route,
  ) {
    switch (route) {
      case _AccountMenuRoute.settings:
        _openChangePassword(context);
        return;
      case _AccountMenuRoute.profileQuick:
        _pushPlaceholder(
          context,
          title: 'Account',
          description:
              'Manage your profile, status, and quick actions from here.',
        );
        return;
      case _AccountMenuRoute.themes:
        _pushPlaceholder(
          context,
          title: 'Themes',
          description:
              'Pick light or dark mode and accent options for the app.',
        );
        return;
      case _AccountMenuRoute.notification:
        _pushPlaceholder(
          context,
          title: 'Notifications',
          description:
              'Control push alerts, email updates, and quiet hours.',
        );
        return;
      case _AccountMenuRoute.hotkeys:
        _pushPlaceholder(
          context,
          title: 'Hotkeys',
          description: 'View keyboard shortcuts to move faster in Genbo.',
        );
        return;
      case _AccountMenuRoute.downloadApps:
        _pushPlaceholder(
          context,
          title: 'Download apps',
          description: 'Get Genbo on other platforms and linked tools.',
        );
        return;
      case _AccountMenuRoute.referrals:
        _pushPlaceholder(
          context,
          title: 'Referrals',
          description:
              'Invite friends and earn rewards. A new bonus is available.',
        );
        return;
      case _AccountMenuRoute.help:
        _pushPlaceholder(
          context,
          title: 'Help',
          description: 'Browse guides, FAQs, and contact support.',
        );
        return;
      case _AccountMenuRoute.trash:
        _pushPlaceholder(
          context,
          title: 'Trash',
          description: 'Review and restore items you have removed.',
        );
        return;
    }
  }

  static void _pushPlaceholder(
    BuildContext context, {
    required String title,
    required String description,
  }) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _AccountPlaceholderScreen(
          title: title,
          description: description,
        ),
      ),
    );
  }

  static void _openChangePassword(BuildContext context) {
    final authCubit = context.read<AuthCubit>();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: authCubit,
          child: const ChangePasswordScreen(),
        ),
      ),
    );
  }
}

class _AccountPlaceholderScreen extends StatelessWidget {
  const _AccountPlaceholderScreen({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          description,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: GenboColors.label,
                height: 1.45,
              ),
        ),
      ),
    );
  }
}

class _AccountCurvedProfileBlock extends StatelessWidget {
  const _AccountCurvedProfileBlock({
    required this.user,
    required this.onBackPressed,
    required this.onSettingsPressed,
  });

  final User? user;
  final VoidCallback onBackPressed;
  final VoidCallback onSettingsPressed;

  @override
  Widget build(BuildContext context) {
    final name = user?.name ?? '—';
    final subtitle =
        user?.email ?? 'Sign in again if your session has expired.';
    final initials = _nameInitials(name);

    return GenboCurvedScreenHeader(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -64,
            top: 24,
            child: IgnorePointer(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GenboCurvedScreenHeadingRow(
                title: 'Profile',
                onBackPressed: onBackPressed,
                trailing: IconButton(
                  tooltip: 'Settings',
                  onPressed: onSettingsPressed,
                  icon: const Icon(Icons.settings_outlined),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color.fromARGB(255, 255, 255, 255),
                      width: 3,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 52,
                    backgroundColor: Colors.white.withValues(alpha: 0.35),
                    foregroundColor: Colors.white,
                    child: Text(
                      initials,
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.92),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccountMenuCard extends StatelessWidget {
  const _AccountMenuCard({required this.onNavigate});

  final void Function(_AccountMenuRoute route) onNavigate;

  @override
  Widget build(BuildContext context) {
    final border = Border.all(
      color: GenboColors.dividerMuted.withValues(alpha: 0.35),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        border: border,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MenuUserHeader(onNavigate: onNavigate),
          const Divider(height: 1),
          _AccountMenuRow(
            icon: Icons.format_paint_outlined,
            title: 'Themes',
            subtitle: 'Light, dark, and accent for Genbo',
            onTap: () => onNavigate(_AccountMenuRoute.themes),
          ),
          _AccountMenuRow(
            icon: Icons.settings_outlined,
            title: 'Settings',
            subtitle: 'Password, security, and preferences',
            onTap: () => onNavigate(_AccountMenuRoute.settings),
          ),
          _AccountMenuRow(
            icon: Icons.notifications_outlined,
            title: 'Notification',
            subtitle: 'Push, email, and quiet hours',
            onTap: () => onNavigate(_AccountMenuRoute.notification),
          ),
          const Divider(height: 1),
          _AccountMenuRow(
            icon: Icons.keyboard_alt_outlined,
            title: 'Hotkeys',
            subtitle: 'Shortcuts to jump around faster',
            onTap: () => onNavigate(_AccountMenuRoute.hotkeys),
          ),
          _AccountMenuRow(
            icon: Icons.apps_outlined,
            title: 'Download apps',
            subtitle: 'Genbo on web, desktop, and more',
            onTap: () => onNavigate(_AccountMenuRoute.downloadApps),
          ),
          _AccountMenuRow(
            icon: Icons.card_giftcard_outlined,
            title: 'Referrals',
            subtitle: 'Invite friends · New rewards bonus',
            onTap: () => onNavigate(_AccountMenuRoute.referrals),
          ),
          _AccountMenuRow(
            icon: Icons.help_outline,
            title: 'Help',
            subtitle: 'Guides, FAQs, and support',
            onTap: () => onNavigate(_AccountMenuRoute.help),
          ),
          const Divider(height: 1),
          _AccountMenuRow(
            icon: Icons.delete_outline,
            title: 'Trash',
            subtitle: 'Deleted items you can restore',
            onTap: () => onNavigate(_AccountMenuRoute.trash),
          ),
        ],
      ),
    );
  }
}

class _AccountBottomLogoutBar extends StatelessWidget {
  const _AccountBottomLogoutBar({required this.onSignOut});

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Material(
      elevation: 12,
      shadowColor: Colors.black26,
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Divider(
            height: 1,
            thickness: 1,
            color: GenboColors.dividerMuted.withValues(alpha: 0.6),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottomInset),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                style: FilledButton.styleFrom(
                  foregroundColor: GenboColors.coralDark,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: onSignOut,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.logout, size: 22),
                    const SizedBox(width: 10),
                    Text(
                      'Log out',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuUserHeader extends StatelessWidget {
  const _MenuUserHeader({required this.onNavigate});

  final void Function(_AccountMenuRoute route) onNavigate;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final user = state.maybeWhen(
          authenticated: (u, _) => u,
          orElse: () => null,
        );
        final name = user?.name ?? '—';
        final initials = _nameInitials(name);

        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onNavigate(_AccountMenuRoute.profileQuick),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: GenboColors.surfaceWash,
                      border: Border.all(
                        color: GenboColors.coral.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Text(
                      initials,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: GenboColors.coral,
                          ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: GenboColors.label,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Online',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: GenboColors.hint),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.expand_more,
                    color: GenboColors.hint,
                    size: 26,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AccountMenuRow extends StatelessWidget {
  const _AccountMenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: GenboColors.surfaceWash,
                  border: Border.all(
                    color: GenboColors.coral.withValues(alpha: 0.22),
                  ),
                ),
                child: Icon(
                  icon,
                  size: 22,
                  color: GenboColors.coral,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: GenboColors.label,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: GenboColors.hint,
                            height: 1.25,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.expand_more,
                color: GenboColors.hint,
                size: 26,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
