import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'backup/backup_controller.dart';
import 'data/fake_repository.dart';
import 'data/repository.dart';
import 'l10n/l10n.dart';
import 'locale_controller.dart';
import 'lock/biometrics.dart';
import 'lock/lock_controller.dart';
import 'lock/lock_screen.dart';
import 'screens/home_tab.dart';
import 'screens/me_tab.dart';
import 'screens/memory_tab.dart';
import 'screens/people_tab.dart';
import 'settings_controller.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const FolksApp());
}

class FolksApp extends StatelessWidget {
  const FolksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<FolksRepository>(create: (_) => FakeRepository()),
        ChangeNotifierProvider(create: (_) => LocaleController()),
        ChangeNotifierProvider(create: (_) => SettingsController()),
        ChangeNotifierProvider(create: (_) => BackupController()),
        ChangeNotifierProvider(
            create: (_) =>
                LockController(biometrics: FakeBiometrics())..lockOnLaunch()),
      ],
      child: Consumer2<LocaleController, SettingsController>(
        builder: (context, localeCtrl, settings, _) => MaterialApp(
          onGenerateTitle: (ctx) => ctx.l10n.appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          locale: localeCtrl.locale, // null = 跟随系统
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          // 应用锁盖在所有页面之上（含弹出的页面），见 LockGate。
          builder: (context, child) => LockGate(child: child!),
          home: const HomeShell(),
        ),
      ),
    );
  }
}

/// 底部四 Tab 导航外壳：首页 / 身边人（家族+圈子）/ 回忆 / 我。
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _memoryIndex = 2;
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeTab(
              onSeeAllMemories: () => setState(() => _index = _memoryIndex)),
          const PeopleTab(),
          const MemoryTab(),
          const MeTab(),
        ],
      ),
      // 顶部一条细线把导航和内容分开（主题里导航是白底、无药丸）。
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
              top: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant)),
        ),
        child: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: t.tabHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_outline),
            selectedIcon: const Icon(Icons.people),
            label: t.tabPeople,
          ),
          NavigationDestination(
            icon: const Icon(Icons.favorite_outline),
            selectedIcon: const Icon(Icons.favorite),
            label: t.tabMemory,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: t.tabMe,
          ),
        ],
      ),
      ),
    );
  }
}
