import 'package:flutter_test/flutter_test.dart';
import 'package:folks/models/person.dart';
import 'package:folks/widgets/family_graph.dart';

void main() {
  group('buildFamilyGraph', () {
    test('与"我"不相连的孤岛放在主树下方（空一行），不和"我"混在同一行', () {
      // 主树：父(2) → 我(1)；孤岛：表姐(3) → 表侄(4)，未关联进家族。
      final people = [
        const Person(id: 1, name: '我', isSelf: true, fatherId: 2),
        const Person(id: 2, name: '父'),
        const Person(id: 3, name: '表姐'),
        const Person(id: 4, name: '表侄', motherId: 3),
      ];
      final units = buildFamilyGraph(people);
      FamilyUnit unitWith(int id) => units.firstWhere((u) => u.contains(id));

      expect(unitWith(2).gen, 0);
      expect(unitWith(1).gen, 1);
      expect(unitWith(1).island, isFalse);
      expect(unitWith(3).island, isTrue);
      expect(unitWith(3).gen, 3); // 主树最深 1，空一行给分隔标签
      expect(unitWith(4).gen, 4);
    });

    test('没有"我"时不分孤岛，各分量顶格对齐', () {
      final people = [
        const Person(id: 1, name: 'a'),
        const Person(id: 2, name: 'b', fatherId: 1),
        const Person(id: 3, name: 'c'),
      ];
      final units = buildFamilyGraph(people);
      expect(units.any((u) => u.island), isFalse);
      expect(units.firstWhere((u) => u.contains(3)).gen, 0);
    });

    test('夫妻双方都有祖辈：夫妻单元挂在两个父辈单元下（拆分夫妻）', () {
      // 我(1)←dad(2)+mom(5)；dad←爷爷(3)；mom←外公(6)；dad♥mom 互为配偶。
      final people = [
        const Person(id: 1, name: '我', isSelf: true, fatherId: 2, motherId: 5),
        const Person(id: 2, name: 'dad', fatherId: 3, spouseId: 5),
        const Person(id: 5, name: 'mom', fatherId: 6, spouseId: 2),
        const Person(id: 3, name: '爷爷'),
        const Person(id: 6, name: '外公'),
      ];

      final units = buildFamilyGraph(people);

      FamilyUnit unitWith(int id) => units.firstWhere((u) => u.contains(id));
      final dadMom = unitWith(2);
      final grandpa = unitWith(3);
      final waigong = unitWith(6);
      final me = unitWith(1);

      // dad♥mom 是一个夫妻单元，且有两个父辈单元（爷爷 + 外公）——不再有人落单。
      expect(dadMom.contains(5), isTrue);
      expect(dadMom.parents.length, 2);
      expect(dadMom.parents, containsAll([grandpa, waigong]));

      // 代际：祖辈 0、父母 1、我 2。
      expect(grandpa.gen, 0);
      expect(waigong.gen, 0);
      expect(dadMom.gen, 1);
      expect(me.gen, 2);

      // 连线侧：爷爷接 primary(dad) 侧、外公接 secondary(mom) 侧。
      expect(dadMom.sideForParent(grandpa), isTrue);
      expect(dadMom.sideForParent(waigong), isFalse);
    });

    test('未登记为配偶的共同父母成对、且整支不重复', () {
      // 本人(1)←爸(2)；爸(2)←爷(3)+奶(4)，但爷奶未设为配偶。
      final people = [
        const Person(id: 1, name: '本人', fatherId: 2),
        const Person(id: 2, name: '爸', fatherId: 3, motherId: 4),
        const Person(id: 3, name: '爷'),
        const Person(id: 4, name: '奶'),
      ];
      final units = buildFamilyGraph(people);
      final top = units.firstWhere((u) => u.contains(3));
      expect(top.contains(4), isTrue); // 爷奶成对
      final dad = units.where((u) => u.contains(2)).toList();
      expect(dad.length, 1); // 爸只出现在一个单元
      expect(top.children.single.contains(2), isTrue); // 爷奶 → 爸
      expect(dad.single.children.single.contains(1), isTrue); // 爸 → 本人
    });

    test('代数以"我"为基准对齐：岳父母与父母同行、外公与爷爷同行、曾祖更高', () {
      final people = [
        const Person(id: 1, name: '我', isSelf: true, fatherId: 2, motherId: 3, spouseId: 10),
        const Person(id: 2, name: '爸', fatherId: 4, motherId: 5, spouseId: 3),
        const Person(id: 3, name: '妈', spouseId: 2),
        const Person(id: 4, name: '爷爷', fatherId: 6, spouseId: 5),
        const Person(id: 5, name: '奶奶', spouseId: 4),
        const Person(id: 6, name: '太爷爷', spouseId: 7),
        const Person(id: 7, name: '太奶奶', spouseId: 6),
        const Person(id: 10, name: '爱人', fatherId: 11, spouseId: 1),
        const Person(id: 11, name: '岳父', spouseId: 12),
        const Person(id: 12, name: '岳母', spouseId: 11),
      ];
      final units = buildFamilyGraph(people);
      int genOf(int id) => units.firstWhere((u) => u.contains(id)).gen;

      // 岳父母(爱人的父母)和爸妈同辈 → 同一行；不再被顶到顶层。
      expect(genOf(11), genOf(2));
      // 外公那种祖辈和爷爷同行；曾祖比祖辈更高(行号更小)。
      expect(genOf(4), greaterThan(genOf(6))); // 爷爷行 > 太爷爷行
      expect(genOf(2), greaterThan(genOf(4))); // 爸行 > 爷爷行
      expect(genOf(1), greaterThan(genOf(2))); // 我行 > 爸行
    });

    test('单侧祖辈：普通合并夫妻只有一个父辈', () {
      final people = [
        const Person(id: 1, name: '我', fatherId: 2, motherId: 5),
        const Person(id: 2, name: 'dad', fatherId: 3, spouseId: 5),
        const Person(id: 5, name: 'mom', spouseId: 2, marriedIn: true),
        const Person(id: 3, name: '爷爷'),
      ];
      final units = buildFamilyGraph(people);
      final dadMom = units.firstWhere((u) => u.contains(2));
      expect(dadMom.parents.length, 1); // 只有爷爷一侧
    });
  });

  group('compareSiblings 左右排序', () {
    test('出生早的在左、无生日靠后、相同男左女右', () {
      const older = Person(id: 1, name: 'A', birthDate: null, gender: Gender.female);
      const younger = Person(id: 2, name: 'B', gender: Gender.male); // 无生日
      const e1 = Person(id: 3, name: 'C', birthDate: null);

      const bornEarly = Person(id: 4, name: 'D', gender: Gender.female);
      // 用真实日期对象比较
      final p1980 = bornEarly.copyWith(birthDate: DateTime(1980));
      final p1990 = older.copyWith(birthDate: DateTime(1990));
      expect(compareSiblings(p1980, p1990) < 0, isTrue); // 1980 在左

      final hasDate = younger.copyWith(birthDate: DateTime(1995));
      expect(compareSiblings(hasDate, e1) < 0, isTrue); // 有生日 < 无生日（靠后）

      // 同日期 → 男左女右
      final m = Person(id: 5, name: 'M', gender: Gender.male, birthDate: DateTime(2000));
      final f = Person(id: 6, name: 'F', gender: Gender.female, birthDate: DateTime(2000));
      expect(compareSiblings(m, f) < 0, isTrue);
    });

    test('子女按出生→男左女右排序，无生日的在最后', () {
      final people = [
        const Person(id: 1, name: 'dad', spouseId: 2),
        const Person(id: 2, name: 'mom', spouseId: 1),
        Person(id: 3, name: '老三', fatherId: 1, motherId: 2), // 无生日 → 最后
        Person(id: 4, name: '老大', fatherId: 1, motherId: 2, birthDate: DateTime(2010)),
        Person(id: 5, name: '老二', fatherId: 1, motherId: 2, birthDate: DateTime(2015)),
      ];
      final units = buildFamilyGraph(people);
      final parent = units.firstWhere((u) => u.contains(1));
      final names = parent.children.map((c) => c.primary.name).toList();
      expect(names, ['老大', '老二', '老三']);
    });
  });

  group('成环排除遍历', () {
    final people = [
      const Person(id: 1, name: '我', fatherId: 2),
      const Person(id: 2, name: '爸', fatherId: 3),
      const Person(id: 3, name: '爷'),
      const Person(id: 4, name: '弟', fatherId: 2),
    ];

    test('descendantIds：爷的后代含爸/我/弟', () {
      expect(descendantIds(3, people), {1, 2, 4});
      expect(descendantIds(1, people), isEmpty); // 我没有后代
    });

    test('ancestorIds：我的祖先含爸/爷', () {
      expect(ancestorIds(1, people), {2, 3});
      expect(ancestorIds(3, people), isEmpty); // 爷没有祖先
    });
  });

  group('渐进展开可见集', () {
    final people = [
      const Person(id: 1, name: '我', isSelf: true, fatherId: 2, motherId: 3, spouseId: 7),
      const Person(id: 2, name: '爸', fatherId: 4, motherId: 5, spouseId: 3),
      const Person(id: 3, name: '妈', spouseId: 2),
      const Person(id: 4, name: '爷爷', spouseId: 5),
      const Person(id: 5, name: '奶奶', spouseId: 4),
      const Person(id: 6, name: '大伯', fatherId: 4, motherId: 5), // 旁系
      const Person(id: 7, name: '爱人', fatherId: 8, spouseId: 1),
      const Person(id: 8, name: '岳父'),
    ];

    test('默认：直系(双方)+配偶那边可见，旁系(大伯)不可见', () {
      final v = defaultVisibleIds(people);
      expect(v, containsAll([1, 2, 3, 4, 5, 7, 8])); // 我/父母/祖辈/爱人/岳父
      expect(v.contains(6), isFalse); // 大伯 默认折叠
    });

    test('视角换到大伯 → 大伯这一支默认可见，"我"这一支仍在', () {
      final ps = [
        for (final p in people) p.id == 6 ? p.copyWith(spouseId: 9) : p,
        const Person(id: 9, name: '大伯母', spouseId: 6),
        const Person(id: 10, name: '堂哥', fatherId: 6, motherId: 9, spouseId: 11),
        const Person(id: 11, name: '堂嫂', spouseId: 10),
      ];
      expect(defaultVisibleIds(ps).intersection({6, 9, 10}), isEmpty);
      final v = defaultVisibleIds(ps, viewerId: 6);
      expect(v, containsAll([6, 9, 10, 11])); // 大伯、大伯母、堂哥、堂嫂
      expect(v, containsAll([1, 2, 3, 7, 8])); // 我这一支照旧
    });

    test('展开爷爷奶奶 → 大伯放出来', () {
      final v = visibleIds(people, {4}); // 展开以爷爷为键的单元
      expect(v.contains(6), isTrue);
    });

    test('不与"我"相连的孤立成员照常显示（不消失）', () {
      final withOrphan = [
        ...people,
        const Person(id: 20, name: '游离的人'), // 没和"我"连上
      ];
      expect(defaultVisibleIds(withOrphan).contains(20), isTrue);
    });

    test('无"我"锚点 → 全部可见(不折叠)', () {
      final flat = [
        const Person(id: 1, name: 'A'),
        const Person(id: 2, name: 'B', fatherId: 1),
      ];
      expect(defaultVisibleIds(flat), {1, 2});
    });
  });

  group('layoutFamilyGraph', () {
    test('行内不重叠', () {
      final people = [
        const Person(id: 1, name: '我', isSelf: true, fatherId: 2, motherId: 5),
        const Person(id: 2, name: 'dad', fatherId: 3, spouseId: 5),
        const Person(id: 5, name: 'mom', fatherId: 6, spouseId: 2),
        const Person(id: 3, name: '爷爷'),
        const Person(id: 6, name: '外公'),
      ];
      final units = buildFamilyGraph(people);
      layoutFamilyGraph(units,
          widthOf: (u) => u.isCouple ? 250 : 150,
          rowHeight: 116,
          nodeHeight: 64,
          hGap: 20);

      // 同一代内，按 x 排序后相邻单元不重叠。
      final maxGen = units.map((u) => u.gen).reduce((a, b) => a > b ? a : b);
      for (var g = 0; g <= maxGen; g++) {
        final row = units.where((u) => u.gen == g).toList()
          ..sort((a, b) => a.x.compareTo(b.x));
        for (var i = 1; i < row.length; i++) {
          final prevRight = row[i - 1].x + (row[i - 1].isCouple ? 250 : 150);
          expect(row[i].x, greaterThanOrEqualTo(prevRight),
              reason: '第 $g 代有重叠');
        }
      }
    });

    test('岳父母与旁系(舅舅一家)同行时，连线不交叉', () {
      // 复现：父辈行 爸妈 / 舅舅舅妈 / 岳父岳母，子辈行 我+爱人 / 表妹。
      // 旧布局排成"爸妈、舅舅、岳父"，舅舅→表妹 与 岳父→爱人 交叉。
      const people = [
        Person(id: 3, name: '爷爷', gender: Gender.male, spouseId: 4),
        Person(id: 4, name: '奶奶', gender: Gender.female, spouseId: 3, marriedIn: true),
        Person(id: 5, name: '爸', gender: Gender.male, birthDate: null, fatherId: 3, motherId: 4, spouseId: 13),
        Person(id: 7, name: '姑姑', gender: Gender.female, fatherId: 3, motherId: 4, spouseId: 9),
        Person(id: 9, name: '姑父', gender: Gender.male, spouseId: 7, marriedIn: true),
        Person(id: 11, name: '外公', gender: Gender.male, spouseId: 12),
        Person(id: 12, name: '外婆', gender: Gender.female, spouseId: 11, marriedIn: true),
        Person(id: 13, name: '妈', gender: Gender.female, fatherId: 11, motherId: 12, spouseId: 5, marriedIn: true),
        Person(id: 14, name: '舅舅', gender: Gender.male, fatherId: 11, motherId: 12, spouseId: 15),
        Person(id: 15, name: '舅妈', gender: Gender.female, spouseId: 14, marriedIn: true),
        Person(id: 16, name: '表妹', gender: Gender.female, fatherId: 14, motherId: 15),
        Person(id: 17, name: '我', gender: Gender.male, fatherId: 5, motherId: 13, spouseId: 18, isSelf: true),
        Person(id: 18, name: '爱人', gender: Gender.female, fatherId: 19, motherId: 20, spouseId: 17, marriedIn: true),
        Person(id: 19, name: '岳父', gender: Gender.male, spouseId: 20),
        Person(id: 20, name: '岳母', gender: Gender.female, spouseId: 19, marriedIn: true),
        Person(id: 21, name: '儿子', gender: Gender.male, fatherId: 17, motherId: 18),
      ];
      double w(FamilyUnit u) => u.isCouple ? 250 : 150;
      final units = buildFamilyGraph(people);
      layoutFamilyGraph(units,
          widthOf: w, rowHeight: 116, nodeHeight: 64, hGap: 20);

      // 相邻两代之间的连线：父辈中心 → 子代锚点（夫妻按双方父辈分接左/右格）。
      double anchor(FamilyUnit c, FamilyUnit p) {
        if (!c.isCouple || c.parents.length == 1) return c.x + w(c) / 2;
        final side = c.sideForParent(p);
        if (side == true) return c.x + w(c) * 0.25;
        if (side == false) return c.x + w(c) * 0.75;
        return c.x + w(c) / 2;
      }

      final edges = <(int, double, double)>[]; // (父辈代, 父x, 子x)
      for (final c in units) {
        for (final p in c.parents) {
          if (p.gen + 1 == c.gen) {
            edges.add((p.gen, p.x + w(p) / 2, anchor(c, p)));
          }
        }
      }
      var crossings = 0;
      for (var i = 0; i < edges.length; i++) {
        for (var j = i + 1; j < edges.length; j++) {
          final a = edges[i], b = edges[j];
          if (a.$1 != b.$1) continue;
          if ((a.$2 - b.$2) * (a.$3 - b.$3) < 0) crossings++;
        }
      }
      expect(crossings, 0);
    });
  });
}
