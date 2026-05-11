import 'package:flutter/material.dart';
import 'package:mobile/core/constants/legal_links.dart';
import 'package:mobile/core/theme/genbo_colors.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shown while the app boots (e.g. session check). Footer: terms link + version.
class AppSplashScreen extends StatefulWidget {
  const AppSplashScreen({super.key});

  @override
  State<AppSplashScreen> createState() => _AppSplashScreenState();
}

class _AppSplashScreenState extends State<AppSplashScreen> {
  /// From `pubspec.yaml` `version:` via PackageInfo (same as store / OS label).
  String _versionDisplay = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() {
        _versionDisplay = '${info.version} (${info.buildNumber})';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _versionDisplay = '—');
    }
  }

  Future<void> _openTerms() async {
    final uri = LegalLinks.termsOfService;
    if (!await canLaunchUrl(uri)) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final year = DateTime.now().year;
    final footerStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: GenboColors.hint,
          height: 1.35,
        );

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(color: GenboColors.coral),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'By continuing you agree to our',
                    style: footerStyle,
                    textAlign: TextAlign.center,
                  ),
                  TextButton(
                    onPressed: _openTerms,
                    style: TextButton.styleFrom(
                      foregroundColor: GenboColors.coral,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Terms and Conditions',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    '© $year Genbo\n'
                    'Version '
                    '${_versionDisplay.isEmpty ? '…' : _versionDisplay}',
                    style: footerStyle?.copyWith(color: GenboColors.label),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
