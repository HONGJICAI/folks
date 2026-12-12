import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/dataset_controller.dart';
import '../l10n/l10n.dart';
import '../models/person.dart';
import '../settings_controller.dart';
import '../theme/app_theme.dart';

/// 第一次打开：只做一件事 —— 把"我"建出来（家族树和称呼都从"我"算起）。
/// 只有性别必选（称呼要靠它算：孩子叫你爸爸还是妈妈）；名字选填，留空就叫"我"。
/// 不想马上填，可以先看看示例。
class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final _name = TextEditingController();
  Gender? _gender;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _ready => _gender != null && !_saving;

  Future<void> _start() async {
    setState(() => _saving = true);
    final settings = context.read<SettingsController>();
    await context.read<DatasetController>().mine.addPerson(Person(
          id: 0,
          name: _name.text.trim().isEmpty
              ? context.l10n.tabMe
              : _name.text.trim(),
          gender: _gender!,
          isSelf: true,
        ));
    // 外层 StartGate 监听到"我"建好了，自动换成主界面。
    // 顺便问一次通知权限：Android 13+ 不问的话生日提醒发不出来。
    await settings.askNotificationsOnce();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              Dim.pad * 1.5, Dim.pad * 3, Dim.pad * 1.5, Dim.pad),
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.people, size: 36, color: scheme.primary),
            ),
            const SizedBox(height: Dim.pad),
            Text(t.welcomeTitle, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(t.welcomeTagline,
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(height: Dim.pad * 2),
            Text(t.welcomeStartWithYou, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(t.welcomeWhy,
                style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
            const SizedBox(height: Dim.pad),
            TextField(
              controller: _name,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: t.welcomeNameLabel,
                hintText: t.welcomeNameHint,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: Dim.gap),
            SegmentedButton<Gender>(
              emptySelectionAllowed: true,
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: Gender.male, label: Text(t.genderMale)),
                ButtonSegment(value: Gender.female, label: Text(t.genderFemale)),
              ],
              selected: _gender == null ? const {} : {_gender!},
              onSelectionChanged: (s) =>
                  setState(() => _gender = s.isEmpty ? null : s.first),
            ),
            const SizedBox(height: Dim.pad * 1.5),
            FilledButton(
              onPressed: _ready ? _start : null,
              child: Text(t.welcomeStart),
            ),
            const SizedBox(height: Dim.pad * 2),
            Center(
              child: Text(t.welcomeOrSample,
                  style: TextStyle(color: scheme.onSurfaceVariant)),
            ),
            Center(
              child: TextButton.icon(
                onPressed: () => showSamplePicker(context),
                icon: const Icon(Icons.auto_stories_outlined),
                label: Text(t.sampleBrowse),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 挑一个示例看看。
Future<void> showSamplePicker(BuildContext context) async {
  final t = context.l10n;
  final picked = await showModalBottomSheet<SampleKind>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Dim.pad, 0, Dim.pad, 4),
            child: Text(t.sampleBrowse,
                style: Theme.of(ctx).textTheme.titleMedium),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Dim.pad, 0, Dim.pad, 8),
            child: Text(t.sampleNote,
                style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(ctx).colorScheme.onSurfaceVariant)),
          ),
          for (final k in SampleKind.values)
            ListTile(
              leading: Icon(k == SampleKind.small
                  ? Icons.home_outlined
                  : Icons.account_tree_outlined),
              title: Text(sampleName(ctx, k)),
              subtitle: Text(k == SampleKind.small
                  ? t.sampleSmallDesc
                  : t.sampleLargeDesc),
              onTap: () => Navigator.pop(ctx, k),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  if (picked != null && context.mounted) {
    context.read<DatasetController>().openSample(picked);
  }
}

String sampleName(BuildContext context, SampleKind k) => switch (k) {
      SampleKind.small => context.l10n.sampleSmall,
      SampleKind.large => context.l10n.sampleLarge,
    };

/// 看示例时，所有页面顶上一条横幅：在看哪个示例 + 回到我的数据。
/// 放在 MaterialApp.builder 里，弹出的详情页也看得到。
class SampleFrame extends StatelessWidget {
  const SampleFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final data = context.watch<DatasetController>();
    final kind = data.sample;
    if (kind == null) return child;
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Material(
          color: scheme.tertiaryContainer,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Dim.pad, 2, 4, 2),
              child: Row(
                children: [
                  Icon(Icons.auto_stories_outlined,
                      size: 18, color: scheme.onTertiaryContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(t.sampleBanner(sampleName(context, kind)),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 13, color: scheme.onTertiaryContainer)),
                  ),
                  TextButton(
                    onPressed: data.backToMine,
                    child: Text(t.sampleBack),
                  ),
                ],
              ),
            ),
          ),
        ),
        // 横幅已经让开了状态栏，下面的页面不用再留顶部安全区。
        Expanded(
          child: MediaQuery.removePadding(
              context: context, removeTop: true, child: child),
        ),
      ],
    );
  }
}
