import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/person.dart';
import '../util/repo_watcher.dart';
import '../widgets/empty_hint.dart';
import '../widgets/family_list_view.dart';
import '../widgets/family_tree_chart.dart';
import '../widgets/search_button.dart';
import 'person_detail.dart';
import 'person_form.dart';

/// 家族 Tab：横向族谱图（节点框 + 连线，可平移/缩放），可切到按辈分分组的亲戚列表。
/// 两种视图共享"称呼视角"。
///
/// 夫妻主副规则：**血亲为主、姻亲为副**（按 [Person.marriedIn]），
/// 两边都是血亲（如父母）时按 id 稳定兜底；长按节点可手动「主副对调」。
class FamilyTab extends StatefulWidget {
  const FamilyTab({super.key, this.title});

  /// AppBar 标题。放在「身边人」里时由外层传入家族/圈子切换器；为空则显示默认标题。
  final Widget? title;

  @override
  State<FamilyTab> createState() => _FamilyTabState();
}

class _FamilyTabState extends State<FamilyTab> with RepoWatcherState {
  late Future<List<Person>> _future;
  bool _treeView = true; // 默认族谱图，可切到列表
  int? _viewerId; // 称呼视角（null = "我"），树与列表共享

  @override
  void initState() {
    super.initState();
    initRepoWatcher();
    _future = _load();
  }

  Future<List<Person>> _load() => repo.getPersonsByGroup(PersonGroup.family);

  @override
  void reload() {
    if (!mounted) return;
    setState(() {
      _future = _load();
    });
  }

  /// 主副对调（树的长按菜单）：对调后整树重绘（树是一个整体布局）。
  Future<void> _promote(int personId) async {
    await repo.setBloodPrimary(personId);
    reload();
  }

  void _setViewer(int? id) => setState(() => _viewerId = id);

  Future<void> _addMember() async {
    final added = await Navigator.of(context).push<Person>(
      MaterialPageRoute(
          builder: (_) => const PersonFormPage(group: PersonGroup.family)),
    );
    if (added != null) reload();
  }

  /// 打开详情页，返回后刷新（详情里可能编辑/删除/调换关系）。
  Future<void> _openPerson(int personId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PersonDetailPage(personId: personId)),
    );
    reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: widget.title ?? Text(context.l10n.tabFamily),
        actions: [
          const SearchButton(),
          IconButton(
            icon: Icon(_treeView ? Icons.list : Icons.account_tree_outlined),
            tooltip: _treeView ? context.l10n.viewList : context.l10n.viewTree,
            onPressed: () => setState(() => _treeView = !_treeView),
          ),
        ],
      ),
      body: FutureBuilder<List<Person>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final people = snap.data ?? const <Person>[];
          if (people.isEmpty) {
            return EmptyHint(
              icon: Icons.account_tree_outlined,
              text: context.l10n.familyEmpty,
              actionLabel: context.l10n.addFamilyMember,
              onAction: _addMember,
            );
          }
          return _treeView
              ? FamilyTreeChart(
                  people: people,
                  onOpen: _openPerson,
                  onSwap: _promote,
                  viewerId: _viewerId,
                  onViewerChanged: _setViewer,
                )
              : FamilyListView(
                  people: people,
                  onOpen: _openPerson,
                  viewerId: _viewerId,
                  onViewerChanged: _setViewer,
                );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_family',
        onPressed: _addMember,
        child: const Icon(Icons.person_add),
      ),
    );
  }
}
