import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/event.dart';
import '../models/person.dart';
import '../theme/app_theme.dart';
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

  /// 首页提醒默认最多显示几条；更多的折叠在"全部 N 条"后面。
  static const _reminderCount = 5;
  bool _allReminders = false;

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
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.tabHome),
        actions: const [SearchButton()],
      ),
      body: FutureBuilder<(List<Person>, List<Event>)>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final (people, events) = snap.data!;
          final reminders = upcomingReminders(people);
          final byId = {for (final p in people) p.id: p};
          final recent = [...events]
            ..sort((a, b) => b.occurDate.compareTo(a.occurDate));

          return ListView(
            padding: const EdgeInsets.only(bottom: Dim.fabClearance),
            children: [
              _Header(
                t.sectionReminders,
                action: reminders.length <= _reminderCount
                    ? null
                    : TextButton(
                        onPressed: () =>
                            setState(() => _allReminders = !_allReminders),
                        child: Text(_allReminders
                            ? t.showLess
                            : t.showAllCount(reminders.length)),
                      ),
              ),
              if (reminders.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: Dim.pad, vertical: 8),
                  child: Text(t.homeNoReminders,
                      style: TextStyle(color: scheme.onSurfaceVariant)),
                )
              else
                for (final r in _allReminders
                    ? reminders
                    : reminders.take(_reminderCount))
                  ReminderTile(item: r),
              if (recent.isNotEmpty) ...[
                const SizedBox(height: Dim.gap),
                _Header(
                  t.recentMemories,
                  action: widget.onSeeAllMemories == null
                      ? null
                      : TextButton(
                          onPressed: widget.onSeeAllMemories,
                          child: Text(t.seeAll),
                        ),
                ),
                for (final e in recent.take(_recentCount))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                        Dim.pad, 0, Dim.pad, Dim.gap),
                    child: EventCard(
                        event: e, byId: byId, onTap: () => _openEvent(e)),
                  ),
              ],
            ],
          );
        },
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

class _Header extends StatelessWidget {
  const _Header(this.text, {this.action});
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Dim.pad, 8, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(text,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
          ),
          ?action,
        ],
      ),
    );
  }
}
