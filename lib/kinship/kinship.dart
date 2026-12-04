import 'dart:collection';

import '../models/person.dart';
import 'kinship_table.dart';

/// 某人（视角人）对另一人（目标人）的称呼推算结果。
class Kinship {
  const Kinship({
    required this.title,
    required this.exact,
    required this.chain,
    required this.path,
  });

  /// 称呼。查表命中时是标准称呼（如「大爷爷」）；否则是拼出的描述（如「外公的哥哥」）。
  final String title;

  /// 是否整条关系链都在称谓表里（false = 拼出来的描述，可提示用户手动纠正）。
  final bool exact;

  /// 关系链记号，如 `f,f,ob`。见 [kinshipTable] 的说明。
  final String chain;

  /// 从视角人到目标人经过的 person id（首尾含两人），供"高亮路径"使用。
  final List<int> path;

  /// 相对视角人的辈分：父辈 +1、祖辈 +2、同辈 0（含配偶、兄弟、堂表）、子辈 -1……
  int get generation {
    var g = 0;
    for (final step in chain.split(',')) {
      switch (step.replaceAll(RegExp(r'[+-]$'), '')) {
        case 'f' || 'm':
          g++;
        case 's' || 'd' || 'c':
          g--;
      }
    }
    return g;
  }

  @override
  String toString() => '$title ($chain)';
}

/// 推算 [viewerId] 对家族里每个人的称呼（一次 BFS 算全部，供整棵树换视角用）。
/// 与视角人不相连的人不在结果里。
Map<int, Kinship> kinshipFrom(int viewerId, List<Person> people) {
  final g = _Graph(people);
  if (!g.byId.containsKey(viewerId)) return const {};

  // BFS 求最短关系链。邻居顺序 = 父母 → 兄弟姐妹 → 子女 → 配偶：
  // 等长时优先走血缘，链更"正统"（如兄弟一步到位，而不是"爸爸的儿子"）。
  final prev = <int, (int, String)>{};
  final queue = Queue<int>()..add(viewerId);
  final seen = {viewerId};
  while (queue.isNotEmpty) {
    final cur = queue.removeFirst();
    for (final (next, step) in g.neighbors(cur)) {
      if (seen.add(next)) {
        prev[next] = (cur, step);
        queue.add(next);
      }
    }
  }

  final result = <int, Kinship>{
    viewerId: Kinship(title: '自己', exact: true, chain: '', path: [viewerId]),
  };
  for (final target in prev.keys) {
    final nodes = <int>[target];
    final steps = <String>[];
    var cur = target;
    while (cur != viewerId) {
      final (p, step) = prev[cur]!;
      steps.add(step);
      nodes.add(p);
      cur = p;
    }
    final path = nodes.reversed.toList();
    final chainSteps = steps.reversed.toList();
    final persons = [for (final id in path) g.byId[id]!];
    final exact = _lookup(_withAgeMarks(chainSteps, persons));
    result[target] = Kinship(
      title: exact ??
          _followSpouse(chainSteps, persons) ??
          _describe(chainSteps, persons),
      exact: exact != null,
      chain: _withAgeMarks(chainSteps, persons).join(','),
      path: path,
    );
  }
  return result;
}

/// 单个目标的便捷版本。不相连时返回 null。
Kinship? kinshipBetween(int viewerId, int targetId, List<Person> people) =>
    kinshipFrom(viewerId, people)[targetId];

// ---------------------------------------------------------------------------

class _Graph {
  _Graph(List<Person> people) : byId = {for (final p in people) p.id: p} {
    for (final p in people) {
      for (final pid in [p.fatherId, p.motherId]) {
        if (pid != null && byId.containsKey(pid)) {
          (childrenOf[pid] ??= []).add(p);
        }
      }
    }
  }

  final Map<int, Person> byId;
  final Map<int, List<Person>> childrenOf = {};

  Iterable<(int, String)> neighbors(int id) sync* {
    final p = byId[id]!;
    if (p.fatherId != null && byId.containsKey(p.fatherId)) {
      yield (p.fatherId!, 'f');
    }
    if (p.motherId != null && byId.containsKey(p.motherId)) {
      yield (p.motherId!, 'm');
    }
    // 兄弟姐妹：同父或同母（含同父异母/同母异父）。
    final sibs = <int, Person>{};
    for (final pid in [p.fatherId, p.motherId]) {
      if (pid == null) continue;
      for (final c in childrenOf[pid] ?? const <Person>[]) {
        if (c.id != id) sibs[c.id] = c;
      }
    }
    for (final s in sibs.values) {
      yield (s.id, _siblingStep(s, p));
    }
    for (final c in childrenOf[id] ?? const <Person>[]) {
      yield (
        c.id,
        switch (c.gender) {
          Gender.male => 's',
          Gender.female => 'd',
          Gender.unknown => 'c',
        }
      );
    }
    if (p.spouseId != null && byId.containsKey(p.spouseId)) {
      final sp = byId[p.spouseId]!;
      yield (
        sp.id,
        switch (sp.gender) {
          Gender.male => 'h',
          Gender.female => 'w',
          Gender.unknown => 'sp',
        }
      );
    }
  }

  /// [sib] 相对于 [me] 的兄弟姐妹记号（按性别 + 长幼）。
  static String _siblingStep(Person sib, Person me) {
    final older = isOlder(sib, me);
    return switch (sib.gender) {
      Gender.male => older == null ? 'xb' : (older ? 'ob' : 'lb'),
      Gender.female => older == null ? 'xs' : (older ? 'os' : 'ls'),
      Gender.unknown => 'sib',
    };
  }
}

/// [a] 是否比 [b] 年长。任一方无生日、或在双方共有的精度下同年（月/日）时为 null（长幼不明）。
bool? isOlder(Person a, Person b) {
  final da = a.birthDate, db = b.birthDate;
  if (da == null || db == null) return null;
  int rank(BirthPrecision p) => switch (p) {
        BirthPrecision.year => 0,
        BirthPrecision.yearMonth => 1,
        BirthPrecision.full => 2,
      };
  final precision = rank(a.birthPrecision) < rank(b.birthPrecision)
      ? a.birthPrecision
      : b.birthPrecision;
  final c = switch (precision) {
    BirthPrecision.year => da.year.compareTo(db.year),
    BirthPrecision.yearMonth =>
      (da.year * 12 + da.month).compareTo(db.year * 12 + db.month),
    BirthPrecision.full => da.compareTo(db),
  };
  return c == 0 ? null : c < 0; // 出生早 = 年长
}

/// 给 `s`/`d` 加长幼后缀：若这一步落到了路径上之前经过的同一辈，
/// 就与那位同辈人比年龄（`+` 年长、`-` 年幼）。用于区分堂哥/堂弟、堂伯/堂叔等。
List<String> _withAgeMarks(List<String> steps, List<Person> persons) {
  final out = <String>[];
  final gens = <int>[0];
  for (var i = 0; i < steps.length; i++) {
    final step = steps[i];
    final g = gens.last +
        switch (step) {
          'f' || 'm' => 1,
          's' || 'd' || 'c' => -1,
          _ => 0,
        };
    gens.add(g);
    if (step == 's' || step == 'd') {
      // 找此前最近一个同辈节点（不含刚离开的那个）。
      final j = gens.sublist(0, i + 1).lastIndexOf(g);
      if (j != -1) {
        final older = isOlder(persons[i + 1], persons[j]);
        if (older != null) {
          out.add('$step${older ? '+' : '-'}');
          continue;
        }
      }
    }
    out.add(step);
  }
  return out;
}

/// 逐级放宽查表：精确 → 去长幼后缀 → 兄弟姐妹长幼归并 → 两者都放宽。
String? _lookup(List<String> steps) {
  if (steps.isEmpty) return null;
  String strip(String s) => s.replaceAll(RegExp(r'[+-]$'), '');
  String merge(String s) => switch (s) {
        'ob' || 'lb' => 'xb',
        'os' || 'ls' => 'xs',
        _ => s,
      };
  final candidates = [
    steps,
    steps.map(strip).toList(),
    steps.map(merge).toList(),
    steps.map((s) => merge(strip(s))).toList(),
  ];
  for (final c in candidates) {
    final t = kinshipTable[c.join(',')];
    if (t != null) return t;
  }
  return null;
}

/// 配偶那边的亲戚查不到专称时，按习俗"随配偶叫"：老婆的大伯 → 「伯父（随老婆叫）」，
/// 比「岳父的哥哥」更贴近实际叫法。只在配偶的叫法能查到标准称呼时生效。
String? _followSpouse(List<String> steps, List<Person> persons) {
  if (steps.length < 2) return null;
  final via = switch (steps.first) {
    'w' => '随老婆叫',
    'h' => '随老公叫',
    _ => null,
  };
  if (via == null) return null;
  final t = _lookup(_withAgeMarks(steps.sublist(1), persons.sublist(1)));
  return t == null ? null : '$t（$via）';
}

/// 查不到整条链时拼描述：取能查到的最长前缀，余下部分以前缀终点为视角递归描述。
/// 如 `m,f,ob` → 「外公」+「的」+「哥哥」。
String _describe(List<String> steps, List<Person> persons) {
  for (var k = steps.length; k >= 1; k--) {
    final prefix = steps.sublist(0, k);
    final title = _lookup(_withAgeMarks(prefix, persons.sublist(0, k + 1)));
    if (title == null) continue;
    if (k == steps.length) return title;
    return '$title的${_describe(steps.sublist(k), persons.sublist(k))}';
  }
  // 第一步本身不在表里（性别不明等）：用单步说法。
  final head = kinshipStepWords[steps.first] ?? steps.first;
  if (steps.length == 1) return head;
  return '$head的${_describe(steps.sublist(1), persons.sublist(1))}';
}
