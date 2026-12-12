import 'package:flutter_test/flutter_test.dart';
import 'package:folks/data/fake_repository.dart';
import 'package:folks/kinship/kin_view.dart';
import 'package:folks/models/person.dart';
import 'package:folks/widgets/family_list_view.dart';

void main() {
  late List<Person> people;
  // 样例里名字是真名；测试按"角色"找人、并把结果还原成角色，读起来直观。
  const roles = FakeRepository.sampleFamilyRoles;
  final roleOf = {for (final e in roles.entries) e.value: e.key};
  int idOf(String role) => roles[role]!;

  setUp(() async {
    final repo = FakeRepository();
    await repo.loadSampleFamily();
    people = await repo.getPersonsByGroup(PersonGroup.family);
  });

  List<String> namesIn(List<(int?, List<Person>)> groups, int? gen) => groups
      .firstWhere((g) => g.$1 == gen)
      .$2
      .map((p) => roleOf[p.id]!)
      .toList();

  test('以"我"为视角：按辈分分组、长辈在前，视角人本人不列出', () {
    final groups = familyListGroups(people, KinView.of(people, null));
    // 最后一组 null = 和谁都没连上的家人（干爹）
    expect(groups.map((g) => g.$1), [3, 2, 1, 0, -1, null]);
    expect(namesIn(groups, null), ['干爹']);
    expect(groups.expand((g) => g.$2).any((p) => p.isSelf), isFalse);
    // 岳父母与父母同属父辈；配偶在同辈
    expect(namesIn(groups, 1), containsAll(['爸', '妈', '岳父', '岳母', '大伯']));
    expect(namesIn(groups, 0), contains('爱人'));
    expect(namesIn(groups, -1), containsAll(['儿子', '女儿', '侄女']));
  });

  test('组内：关系近的在前（父母先于伯父、配偶先于堂表）', () {
    final groups = familyListGroups(people, KinView.of(people, null));
    final parents = namesIn(groups, 1);
    expect(parents.indexOf('爸'), lessThan(parents.indexOf('大伯')));
    expect(parents.indexOf('妈'), lessThan(parents.indexOf('舅舅')));
    final same = namesIn(groups, 0);
    expect(same.first, '爱人'); // 一步之遥
    expect(same.indexOf('弟弟'), lessThan(same.indexOf('堂哥')));
  });

  test('组内：直系在前，父系→母系→配偶家，夫妻相邻', () {
    final groups = familyListGroups(people, KinView.of(people, null));
    expect(namesIn(groups, 2).take(4), ['爷爷', '奶奶', '外公', '外婆']);
    final parents = namesIn(groups, 1);
    expect(parents.take(4), ['爸', '妈', '岳父', '岳母']);
    // 伯母紧跟伯父、姑父紧跟姑姑、舅妈紧跟舅舅
    expect(parents.indexOf('大伯母'), parents.indexOf('大伯') + 1);
    expect(parents.indexOf('姑父'), parents.indexOf('姑姑') + 1);
    expect(parents.indexOf('舅妈'), parents.indexOf('舅舅') + 1);
    // 父系旁系先于母系旁系
    expect(parents.indexOf('大伯'), lessThan(parents.indexOf('舅舅')));
    final same = namesIn(groups, 0);
    expect(same.indexOf('堂嫂'), same.indexOf('堂哥') + 1);
  });

  test('换到儿子的视角：分组跟着变（我的大伯进了祖辈）', () {
    final groups = familyListGroups(people, KinView.of(people, idOf('儿子')));
    expect(namesIn(groups, 2), contains('大伯'));
    expect(namesIn(groups, 1), containsAll(['我', '爱人', '弟弟', '小舅子']));
    // 同辈：亲妹妹最近，其次是我这辈的兄弟/舅子家的孩子（儿子的堂表亲）
    final same = namesIn(groups, 0);
    expect(same.first, '女儿');
    expect(same, containsAll(['侄女', '内侄', '堂侄']));
  });

  test('与视角人不相连的人归到最后的"未关联"组', () {
    final ps = [
      const Person(id: 1, name: '我', isSelf: true, fatherId: 2),
      const Person(id: 2, name: '父', gender: Gender.male),
      const Person(id: 3, name: '还没连上的人'),
    ];
    final groups = familyListGroups(ps, KinView.of(ps, null));
    expect(groups.last.$1, isNull);
    expect(groups.last.$2.single.name, '还没连上的人');
  });
}
