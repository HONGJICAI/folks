import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';

/// 版本号。改 pubspec.yaml 的 version 时同步改这里（没为一个版本号引入 package_info_plus）。
const appVersion = '1.0.0';

/// 关于：版本、一句话定位、隐私说明、开源许可。
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget point(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: Dim.gap),
              Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(t.settingAbout)),
      body: ListView(
        padding: const EdgeInsets.all(Dim.pad),
        children: [
          const SizedBox(height: Dim.pad),
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(Icons.people, size: 40, color: scheme.primary),
            ),
          ),
          const SizedBox(height: Dim.gap),
          Center(
              child: Text(t.appTitle, style: theme.textTheme.headlineSmall)),
          const SizedBox(height: 4),
          Center(
            child: Text(t.aboutVersion(appVersion),
                style: TextStyle(color: scheme.onSurfaceVariant)),
          ),
          const SizedBox(height: Dim.pad),
          Text(t.aboutTagline,
              textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
          const SizedBox(height: Dim.pad * 2),
          Text(t.aboutPrivacyTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: Dim.gap),
          point(Icons.phone_android, t.aboutPrivacyLocal),
          const Divider(height: Dim.pad * 2),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.description_outlined),
            title: Text(t.aboutLicenses),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: t.appTitle,
              applicationVersion: appVersion,
            ),
          ),
        ],
      ),
    );
  }
}
