import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:mobile/core/widgets/genbo_curved_screen_header.dart';
import 'package:mobile/features/authentication/data/models/user.dart';
import 'package:mobile/features/authentication/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/authentication/presentation/cubit/auth_state.dart';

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

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _AccountCurvedProfileBlock(
                user: user,
                onBackPressed: onBack,
                onSettingsPressed: () => _showComingSoon(context),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                child: _AccountMenuCard(
                  onSignOut: onSignOut,
                  onItemTap: (label) => _showComingSoon(context, label),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static void _showComingSoon(BuildContext context, [String? feature]) {
    final message =
        feature == null ? 'Coming soon.' : '$feature is coming soon.';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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
    final name = user?.name ?? 'Guest';
    final subtitle = user?.email ?? 'Sign in to sync your profile';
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
              _ProfileTopBar(
                title: 'Profile',
                onBackPressed: onBackPressed,
                onSettingsPressed: onSettingsPressed,
              ),
              const SizedBox(height: 8),
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color.fromARGB(255, 255, 255, 255), width: 3),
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

class _ProfileTopBar extends StatelessWidget {
  const _ProfileTopBar({
    required this.title,
    required this.onBackPressed,
    required this.onSettingsPressed,
  });

  final String title;
  final VoidCallback onBackPressed;
  final VoidCallback onSettingsPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Back',
          onPressed: onBackPressed,
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        SizedBox(
          width: 48,
          child: IconButton(
            tooltip: 'Settings',
            color: Colors.white,
            onPressed: onSettingsPressed,
            icon: const Icon(Icons.settings_outlined),
          ),
        ),
      ],
    );
  }
}

class _AccountMenuCard extends StatelessWidget {
  const _AccountMenuCard({required this.onSignOut, required this.onItemTap});

  final VoidCallback onSignOut;
  final void Function(String label) onItemTap;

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
          _MenuUserHeader(onItemTap: onItemTap),
          const Divider(height: 1),
          _MenuTile(
            icon: Icons.format_paint_outlined,
            label: 'Themes',
            trailing: _ShortcutHint('1'),
            onTap: () => onItemTap('Themes'),
          ),
          _MenuTile(
            icon: Icons.settings_outlined,
            label: 'Settings',
            trailing: _ShortcutHint('2'),
            onTap: () => onItemTap('Settings'),
          ),
          _MenuTile(
            icon: Icons.notifications_outlined,
            label: 'Notification',
            trailing: _ShortcutHint('3'),
            onTap: () => onItemTap('Notification'),
          ),
          const Divider(height: 1),
          _MenuTile(
            icon: Icons.keyboard_alt_outlined,
            label: 'Hotkeys',
            trailing: const Icon(Icons.chevron_right, color: GenboColors.hint),
            onTap: () => onItemTap('Hotkeys'),
          ),
          _MenuTile(
            icon: Icons.apps_outlined,
            label: 'Download apps',
            trailing: const Icon(Icons.chevron_right, color: GenboColors.hint),
            onTap: () => onItemTap('Download apps'),
          ),
          _MenuTile(
            icon: Icons.card_giftcard_outlined,
            label: 'Referrals',
            trailing: _NewBadge(),
            onTap: () => onItemTap('Referrals'),
          ),
          _MenuTile(
            icon: Icons.help_outline,
            label: 'Help',
            trailing: Icon(
              Icons.open_in_new,
              size: 20,
              color: GenboColors.hint.withValues(alpha: 0.85),
            ),
            onTap: () => onItemTap('Help'),
          ),
          const Divider(height: 1),
          _MenuTile(
            icon: Icons.delete_outline,
            label: 'Trash',
            onTap: () => onItemTap('Trash'),
          ),
          _MenuTile(
            icon: Icons.logout,
            label: 'Log out',
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              color: GenboColors.label,
            ),
            onTap: onSignOut,
          ),
        ],
      ),
    );
  }
}

class _MenuUserHeader extends StatelessWidget {
  const _MenuUserHeader({required this.onItemTap});

  final void Function(String label) onItemTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final user = state.maybeWhen(
          authenticated: (u, _) => u,
          orElse: () => null,
        );
        final name = user?.name ?? 'Guest';
        final initials = _nameInitials(name);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: GenboColors.surfaceWash,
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
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: GenboColors.label,
                      ),
                    ),
                    const SizedBox(height: 4),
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
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => onItemTap('Account menu'),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: GenboColors.coral.withValues(alpha: 0.9),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.labelStyle,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: GenboColors.label.withValues(alpha: 0.75)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style:
                    labelStyle ??
                    Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: GenboColors.label),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

class _ShortcutHint extends StatelessWidget {
  const _ShortcutHint(this.digit);

  final String digit;

  @override
  Widget build(BuildContext context) {
    return Text(
      '⌘$digit',
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: GenboColors.hint,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

class _NewBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: GenboColors.coral,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'New',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
