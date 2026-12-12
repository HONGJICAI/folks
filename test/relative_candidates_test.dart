import 'package:flutter_test/flutter_test.dart';
import 'package:folks/kinship/relative_candidates.dart';
import 'package:folks/models/person.dart';

Person _p(int id, String name,
        {Gender gender = Gender.unknown,
        int? born,
        BirthPrecision precision = BirthPrecision.year,
        int? father,
        int? mother,
        int? spouse}) =>
    Person(
      id: id,
      name: name,
      gender: gender,
      birthDate: born == null ? null : DateTime(born),
      birthPrecision: precision,
      fatherId: father,
      motherId: mother,
      spouseId: spouse,
    );

List<String> _names(List<RelativeCandidate> cs) =>
    [for (final c in cs) c.person.name];

void main() {
  // 爷(1) ─ 爸(2)=妈(3) ─ 我(4)、弟(5，只连了爸)；我=妻(6)，儿子(7) 只连了我；
  // 妻的女儿(8) 只连了妻。外人：表姐(9)、小朋友(10)、王阿姨(11，有配偶 12)、老李(12)、没生日的(13)。
  final people = [
    _p(1, '爷', gender: Gender.male, born: 1935),
    _p(2, '爸', gender: Gender.male, born: 1960, father: 1, spouse: 3),
    _p(3, '妈', gender: Gender.female, born: 1962, spouse: 2),
    _p(4, '我', gender: Gender.male, born: 1990, father: 2, mother: 3, spouse: 6),
    _p(5, '弟', gender: Gender.male, born: 1993, father: 2),
    _p(6, '妻', gender: Gender.female, born: 1991, spouse: 4),
    _p(7, '儿子', gender: Gender.male, born: 2018, father: 4),
    _p(8, '女儿', gender: Gender.female, born: 2020, mother: 6),
    _p(9, '表姐', gender: Gender.female, born: 1988),
    _p(10, '小朋友', gender: Gender.female, born: 2015),
    _p(11, '王阿姨', gender: Gender.female, born: 1965, spouse: 12),
    _p(12, '老李', gender: Gender.male, born: 1963, spouse: 11),
    _p(13, '没生日的', gender: Gender.female),
  ];
  Person byName(String n) => people.firstWhere((p) => p.name == n);

  test('加母亲：排除兄弟姐妹、祖先、后代、男性、比自己小的；父亲的配偶推荐在最前', () {
    final cs = relativeCandidates(
        anchor: byName('弟'), slot: RelativeSlot.mother, all: people);
    expect(_names(cs).first, '妈');
    expect(cs.first.suggested, isTrue);
    expect(_names(cs), isNot(contains('我'))); // 兄弟
    expect(_names(cs), isNot(contains('爸'))); // 祖先 + 男
    expect(_names(cs), isNot(contains('小朋友'))); // 比弟弟小
    expect(_names(cs), isNot(contains('女儿')));
    expect(_names(cs), containsAll(['妻', '表姐', '王阿姨', '没生日的']));
  });

  test('加父亲：母亲的配偶推荐；同母的兄弟不能选', () {
    final sis = _p(20, '妹', born: 1995, mother: 3); // 只连了妈
    final all = [...people, sis];
    final cs = relativeCandidates(anchor: sis, slot: RelativeSlot.father, all: all);
    // 妈的配偶是爸 → 推荐；我（同母兄弟）不能选
    expect(cs.first.person.name, '爸');
    expect(cs.first.suggested, isTrue);
    expect(_names(cs), isNot(contains('我')));
    expect(_names(cs), isNot(contains('妈'))); // 已是母亲 + 女
  });

  test('加子女：排除祖先、配偶、兄弟姐妹、已有的后代、比家长大的；配偶的孩子推荐；提示对方已有家长',
      () {
    final cs = relativeCandidates(
        anchor: byName('我'),
        slot: RelativeSlot.child,
        all: people,
        parentIsFather: true);
    expect(cs.first.person.name, '女儿'); // 妻的孩子，父亲位空着
    expect(cs.first.suggested, isTrue);
    final names = _names(cs);
    for (final n in ['爷', '爸', '妈', '弟', '妻', '儿子', '表姐', '王阿姨']) {
      expect(names, isNot(contains(n)), reason: n);
    }
    expect(names, containsAll(['小朋友', '没生日的']));

    // 弟弟当爸爸加孩子：儿子已经有父亲（我），能选但要提示
    final forBro = relativeCandidates(
        anchor: byName('弟'),
        slot: RelativeSlot.child,
        all: people,
        parentIsFather: true);
    final son = forBro.firstWhere((c) => c.person.name == '儿子');
    expect(son.replaces?.name, '我');
  });

  test('加配偶：排除祖先、后代、兄弟姐妹；共同孩子的另一位家长推荐；对方已有配偶要提示', () {
    final single = _p(30, '单身汉', gender: Gender.male, born: 1985);
    final kid = _p(31, '娃', born: 2012, father: 30, mother: 9);
    final all = [...people, single, kid];
    final cs = relativeCandidates(anchor: single, slot: RelativeSlot.spouse, all: all);
    expect(cs.first.person.name, '表姐');
    expect(cs.first.suggested, isTrue);
    expect(_names(cs), isNot(contains('娃')));
    final wang = cs.firstWhere((c) => c.person.name == '王阿姨');
    expect(wang.replaces?.name, '老李');

    final mine = relativeCandidates(
        anchor: byName('我'), slot: RelativeSlot.spouse, all: people);
    final names = _names(mine);
    for (final n in ['爷', '爸', '妈', '弟', '妻', '儿子']) {
      expect(names, isNot(contains(n)), reason: n);
    }
  });

  test('出生先后只在确定时才判断：同一年只知年份的不排除', () {
    final a = _p(40, 'A', born: 1990);
    final b = _p(41, 'B', born: 1990, precision: BirthPrecision.full);
    expect(bornAfter(a, b), isFalse);
    expect(bornAfter(b, a), isFalse);
    final c = Person(
        id: 42,
        name: 'C',
        birthDate: DateTime(1990, 3),
        birthPrecision: BirthPrecision.yearMonth);
    final d = Person(
        id: 43,
        name: 'D',
        birthDate: DateTime(1990, 5, 2),
        birthPrecision: BirthPrecision.full);
    expect(bornAfter(d, c), isTrue);
    expect(bornAfter(c, d), isFalse);
    expect(bornAfter(_p(44, 'E'), a), isFalse); // 没生日
  });

  test('表单里还没存的人（id 不在列表里）、刚挑的子女也算后代', () {
    final draft = _p(-1, '新人', gender: Gender.male, born: 1960, spouse: null);
    final cs = relativeCandidates(
        anchor: draft,
        slot: RelativeSlot.spouse,
        all: people,
        pendingChildren: {5}); // 刚把弟挑成孩子
    expect(_names(cs), isNot(contains('弟')));
  });
}
