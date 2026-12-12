import 'dart:async';

import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'backup/backup_controller.dart';
import 'backup/backup_storage.dart';
import 'data/dataset_controller.dart';
import 'data/repository.dart';
import 'data/sqlite_repository.dart';
import 'l10n/l10n.dart';
import 'locale_controller.dart';
import 'notify/notifier.dart';
import 'notify/reminder_sync.dart';
import 'screens/home_tab.dart';
import 'screens/me_tab.dart';
import 'screens/memory_tab.dart';
import 'screens/people_tab.dart';
import 'screens/welcome_page.dart';
import 'settings_controller.dart';
import 'storage/photo_store.dart';
import 'storage/prefs.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 我的数据：本机 SQLite（Android 在 App 私有目录；web 在浏览器本地，用 web/ 下的
  // sqlite3.wasm + drift_worker.js）。整份读进内存后再起界面。
  final mine = await SqliteRepository.open(driftDatabase(
    name: 'folks',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  ));
  await PhotoStore.init();
  // 设置在偏好存储里，第一帧前读好。
  final prefs = await _loadPrefs();
  final notifier = await _initNotifier();
  runApp(FolksApp(
    mine: mine,
    settings: SettingsController(prefs: prefs, notifier: notifier),
    locale: LocaleController(prefs: prefs),
    backup: BackupController(prefs: prefs, storage: BackupStorage.device()),
  ));
  unawaited(_sweepPhotos(mine));
}

/// 清掉没人引用的照片文件（删掉的回忆、移除的照片、选了没保存的）。
Future<void> _sweepPhotos(FolksRepository mine) async {
  try {
    final used = <String>{
      for (final p in await mine.getAllPersons())
        if (p.photoPath != null) p.photoPath!,
      for (final e in await mine.getAllEvents()) ...e.photoPaths,
    };
    final n = await PhotoStore.sweep(used);
    if (n > 0) debugPrint('清理了 $n 张没用到的照片');
  } catch (e) {
    debugPrint('清理照片失败：$e');
  }
}

/// 读设置。读不出来（插件没注册上、存储损坏…）就先用内存版默认值把 App 跑起来，
/// 别卡在白屏；这次改的设置不会保存，下次启动再试。
Future<Prefs> _loadPrefs() async {
  try {
    return await SharedPrefs.load();
  } catch (e, st) {
    debugPrint('读取设置失败，改用默认值：$e $st');
    return MemoryPrefs();
  }
}

/// 系统通知。web 不发（关了网页就收不到）；初始化失败也只是不发通知，App 照常用。
Future<Notifier> _initNotifier() async {
  if (kIsWeb) return MemoryNotifier(supported: false);
  try {
    return await DeviceNotifier.init();
  } catch (e, st) {
    debugPrint('通知初始化失败：$e $st');
    return MemoryNotifier(supported: false);
  }
}

class FolksApp extends StatelessWidget {
  const FolksApp(
      {super.key, this.mine, this.settings, this.locale, this.backup});

  /// 我的数据（默认空的，第一次打开走欢迎页）。测试里可以直接塞一份进来。
  final FolksRepository? mine;

  /// 已从存储读好的控制器（正式启动时传；测试里不传 = 内存版默认值）。
  final SettingsController? settings;
  final LocaleController? locale;
  final BackupController? backup;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DatasetController(mine: mine)),
        // 界面只认这一个仓库：它转发到当前在看的那套数据（我的 / 示例）。
        Provider<FolksRepository>(
            create: (ctx) =>
                SwitchableRepository(ctx.read<DatasetController>())),
        ChangeNotifierProvider(create: (_) => locale ?? LocaleController()),
        ChangeNotifierProvider(create: (_) => settings ?? SettingsController()),
        ChangeNotifierProvider(create: (_) => backup ?? BackupController()),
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
          localeResolutionCallback: resolveAppLocale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          // 看示例时顶上一条横幅，见 SampleFrame；ReminderSync 不显示东西，只管排通知。
          builder: (context, child) =>
              ReminderSync(child: SampleFrame(child: child!)),
          home: const StartGate(),
        ),
      ),
    );
  }
}

/// 启动后先看我的数据里有没有"我"：没有 → 欢迎页；有，或正在看示例 → 主界面。
/// 切换数据集时关掉所有弹出的页面、主界面从首页重来（旧页面里的人可能已不存在）。
class StartGate extends StatefulWidget {
  const StartGate({super.key});

  @override
  State<StartGate> createState() => _StartGateState();
}

class _StartGateState extends State<StartGate> {
  late final DatasetController _data = context.read<DatasetController>();
  bool? _hasMine; // null = 还在读

  @override
  void initState() {
    super.initState();
    _data.addListener(_onSwitch);
    _data.mine.changes.addListener(_check);
    _check();
  }

  @override
  void dispose() {
    _data.removeListener(_onSwitch);
    _data.mine.changes.removeListener(_check);
    super.dispose();
  }

  Future<void> _check() async {
    final has = (await _data.mine.getAllPersons()).isNotEmpty;
    if (mounted && has != _hasMine) setState(() => _hasMine = has);
  }

  void _onSwitch() {
    Navigator.of(context).popUntil((r) => r.isFirst);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final sample = _data.sample;
    if (sample != null) return HomeShell(key: ValueKey(sample));
    return switch (_hasMine) {
      null => const Scaffold(),
      false => const WelcomePage(),
      true => const HomeShell(key: ValueKey('mine')),
    };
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
