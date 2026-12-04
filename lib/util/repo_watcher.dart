import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../data/repository.dart';

/// 给「监听仓库变更并整体刷新」的 Tab State 复用，消除四个 Tab 里重复的接线：
/// 取仓库、挂/摘 `changes` 监听、变更后回调。
///
/// 用法：
/// ```dart
/// class _XTabState extends State<XTab> with RepoWatcherState {
///   late Future<...> _future;
///   @override
///   void initState() { super.initState(); initRepoWatcher(); _future = _load(); }
///   Future<...> _load() => repo. ... ;
///   @override
///   void reload() => setState(() => _future = _load());
/// }
/// ```
mixin RepoWatcherState<T extends StatefulWidget> on State<T> {
  late final FolksRepository repo;

  /// 在子类 `initState`（`super.initState()` 之后）调用一次。
  void initRepoWatcher() {
    repo = context.read<FolksRepository>();
    repo.changes.addListener(_onRepoChanged);
  }

  void _onRepoChanged() {
    if (mounted) reload();
  }

  /// 数据变更时回调：子类在此重载自己的 future 并 `setState`。
  /// 也可被页面内的操作（增删改返回后）直接调用。
  void reload();

  @override
  void dispose() {
    repo.changes.removeListener(_onRepoChanged);
    super.dispose();
  }
}
