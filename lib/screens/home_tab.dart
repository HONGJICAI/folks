import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/event.dart';
import '../models/person.dart';
import '../settings_controller.dart';
import '../theme/app_theme.dart';
import '../util/companion.dart';
import '../util/repo_watcher.dart';
import '../widgets/event_card.dart';
import '../widgets/reminders.dart';
import '../widgets/search_button.dart';
import 'event_detail.dart';
import 'event_form.dart';

/// 首页：近期提醒（留存主入口）+ 最近几条回忆 + 「记一笔」快捷入口。
class HomeTab extends StatefulWidget {
  const HomeTab({super.key, this.onSeeAllMemories});

  /// 点「查看全部」时切到回忆 Tab（由外壳注入）。
  final VoidCallback? onSeeAllMemories;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> with RepoWatcherState {
  static const _recentCount = 3;

  late Future<(List<Person>, List<Event>)> _future;

  @override
  void initState() {
    super.initState();
    initRepoWatcher();
    _future = _load();
  }

  Future<(List<Person>, List<Event>)> _load() async {
    final persons = await repo.getAllPersons();
    final events = await repo.getAllEvents();
    return (persons, events);
  }

  @override
  void reload() {
    if (!mounted) return;
    setState(() {
      _future = _load();
    });
  }

  Future<void> _addEvent() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const EventFormPage()),
    );
  }

  Future<void> _openEvent(Event e) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EventDetailPage(eventId: e.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final windowDays =
        context.select<SettingsController, int>((s) => s.homeWindowDays);
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<(List<Person>, List<Event>)>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final (people, events) = snap.data!;
            final reminders =
                upcomingReminders(people, withinDays: windowDays);
            final byId = {for (final p in people) p.id: p};
            final self = people.where((p) => p.isSelf).firstOrNull;
            final recent = ([...events]
                  ..sort((a, b) => b.occurDate.compareTo(a.occurDate)))
                .take(_recentCount)
                .toList();

            return ListView(
              padding: const EdgeInsets.only(bottom: Dim.fabClearance),
              children: [
                _Greeting(selfName: self?.displayName),
                _Header(t.sectionReminders),
                if (reminders.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: Dim.pad + 4, vertical: 8),
                    child: Text(t.homeNoReminders(windowDays),
                        style: TextStyle(color: scheme.onSurfaceVariant)),
                  )
                else
                  // 横向一排小卡：最近的一张实心强调；30 天内的都在，横滑查看。
                  // 高度随系统字号放大，否则调大字号后卡片里的字会溢出。
                  SizedBox(
                    height: MediaQuery.textScalerOf(context).scale(132),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding:
                          const EdgeInsets.symmetric(horizontal: Dim.pad + 4),
                      itemCount: reminders.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (_, i) =>
                          ReminderCard(
                              item: reminders[i],
                              note: companionNoteOf(
                                  context, reminders[i].person, byId),
                              highlight: i == 0),
                    ),
                  ),
                if (recent.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _Header(
                    t.recentMemories,
                    action: widget.onSeeAllMemories == null
                        ? null
                        : TextButton(
                            onPressed: widget.onSeeAllMemories,
                            child: Text(t.seeAll),
                          ),
                  ),
                  for (var i = 0; i < recent.length; i++)
                    EventTimelineRow(
                      event: recent[i],
                      byId: byId,
                      first: i == 0,
                      last: i == recent.length - 1,
                      onTap: () => _openEvent(recent[i]),
                    ),
                ],
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_home',
        onPressed: _addEvent,
        icon: const Icon(Icons.edit_note),
        label: Text(t.recordEntry),
      ),
    );
  }
}

/// 顶部：日期 + 问候 + 搜索。
class _Greeting extends StatelessWidget {
  const _Greeting({this.selfName});

  /// "我"的显示名；没起名（还叫"我"）时只问好不带名字。
  final String? selfName;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    final now = DateTime.now();
    final hello = switch (now.hour) {
      < 11 => t.greetingMorning,
      < 18 => t.greetingAfternoon,
      _ => t.greetingEvening,
    };
    final name = selfName;
    final title = name == null || name.isEmpty || name == '我'
        ? hello
        : t.greetingWithName(hello, name);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Padding(
      padding: const EdgeInsets.fromLTRB(Dim.pad + 4, 16, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DateFormat.MMMEd(locale).format(now),
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text(title, style: theme.textTheme.headlineSmall),
              ],
            ),
          ),
          const SearchButton(),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text, {this.action});
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(Dim.pad + 4, 8, 8, action == null ? 10 : 0),
      child: Row(
        children: [
          Expanded(
            child: Text(text,
                style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    fontSize: 14)),
          ),
          ?action,
        ],
      ),
    );
  }
}
