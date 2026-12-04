import 'package:flutter_test/flutter_test.dart';
import 'package:folks/data/fake_repository.dart';
import 'package:folks/kinship/kinship.dart';
import 'package:folks/models/person.dart';

void main() {
  late List<Person> people;
  // 样例里名字是真名；测试按"角色"找人（我、大伯、小舅子……），读起来直观。
  int idOf(String role) => FakeRepository.sampleFamilyRoles[role]!;

  setUp(() async {
    final repo = FakeRepository();
    await repo.loadSampleFamily(); // 五代、双方完整的复杂样例
    people = await repo.getAllPersons();
  });

  String title(String viewer, String target) =>
      kinshipBetween(idOf(viewer), idOf(target), people)!.title;

  group('以"我"为视角', () {
    test('直系与父辈', () {
      expect(title('我', '爸'), '爸爸');
      expect(title('我', '妈'), '妈妈');
      expect(title('我', '爷爷'), '爷爷');
      expect(title('我', '外公'), '外公');
      expect(title('我', '太爷爷'), '太爷爷');
      expect(title('我', '大伯'), '伯父'); // 比爸爸大
      expect(title('我', '大伯母'), '伯母');
      expect(title('我', '姑姑'), '姑姑');
      expect(title('我', '姑父'), '姑父');
      expect(title('我', '舅舅'), '舅舅'); // 母亲的兄弟不分长幼
      expect(title('我', '舅妈'), '舅妈');
    });

    test('同辈：兄弟、堂、表（长幼按与"我"比）', () {
      expect(title('我', '弟弟'), '弟弟');
      expect(title('我', '弟媳'), '弟媳');
      expect(title('我', '堂哥'), '堂哥'); // 2000-01 < 我 2000-06
      expect(title('我', '堂嫂'), '堂嫂');
      expect(title('我', '表妹'), '表妹');
    });

    test('晚辈', () {
      expect(title('我', '儿子'), '儿子');
      expect(title('我', '女儿'), '女儿');
      expect(title('我', '侄女'), '侄女');
      expect(title('我', '堂侄'), '堂侄');
    });

    test('配偶那边', () {
      expect(title('我', '爱人'), '老婆');
      expect(title('我', '岳父'), '岳父');
      expect(title('我', '岳母'), '岳母');
      expect(title('我', '小舅子'), '小舅子'); // 比爱人小
      expect(title('我', '内侄'), '内侄');
    });

    test('配偶那边没有专称的，随配偶叫', () {
      final k = kinshipBetween(idOf('我'), idOf('爱人大伯'), people)!;
      expect(k.title, '伯父（随老婆叫）');
      expect(k.exact, isFalse);
      expect(title('我', '亲家爷爷'), '爷爷（随老婆叫）');
      expect(title('我', '爱人表弟'), '表弟（随老婆叫）');
      expect(title('爱人', '大伯'), '伯父（随老公叫）');
    });

    test('表里没有的不硬猜，拼成描述', () {
      final k = kinshipBetween(idOf('儿子'), idOf('爱人大伯'), people)!;
      expect(k.title, '外公的哥哥');
      expect(k.exact, isFalse);
    });

    test('自己', () {
      expect(title('我', '我'), '自己');
    });
  });

  group('切换视角：以"儿子"为视角', () {
    test('儿子该叫我的大伯「大爷爷」', () {
      final k = kinshipBetween(idOf('儿子'), idOf('大伯'), people)!;
      expect(k.title, '大爷爷');
      expect(k.chain, 'f,f,ob');
      // 路径：儿子 → 我 → 爸 → 大伯（供高亮）
      expect(k.path, [idOf('儿子'), idOf('我'), idOf('爸'), idOf('大伯')]);
    });

    test('父母辈与祖辈', () {
      expect(title('儿子', '我'), '爸爸');
      expect(title('儿子', '爱人'), '妈妈');
      expect(title('儿子', '爸'), '爷爷');
      expect(title('儿子', '妈'), '奶奶');
      expect(title('儿子', '岳父'), '外公');
      expect(title('儿子', '岳母'), '外婆');
      expect(title('儿子', '大伯母'), '大奶奶');
      expect(title('儿子', '姑姑'), '姑奶奶');
      expect(title('儿子', '舅舅'), '舅爷爷');
      expect(title('儿子', '弟弟'), '叔叔'); // 我的弟弟
      expect(title('儿子', '弟媳'), '婶婶');
      expect(title('儿子', '小舅子'), '舅舅'); // 妈妈的弟弟
    });

    test('父辈的堂兄弟：长幼按与"爸爸"（我）比', () {
      expect(title('儿子', '堂哥'), '堂伯'); // 我的堂哥比我大
      expect(title('儿子', '堂嫂'), '堂伯母');
    });

    test('曾祖辈', () {
      expect(title('儿子', '爷爷'), '太爷爷');
      expect(title('儿子', '外公'), '太外公'); // 我的外公
    });

    test('同辈表亲：长幼按与"儿子"比', () {
      expect(title('儿子', '内侄'), '表弟'); // 舅舅的儿子，2025 年生，比儿子(2024)小
    });
  });

  test('默认样例全部连通：王丽自动算出表姐（手填"大表姐"只是覆盖）', () async {
    final ps = await FakeRepository().getAllPersons();
    final me = ps.firstWhere((p) => p.isSelf);
    final wangLi = ps.firstWhere((p) => p.name == '王丽');
    expect(kinshipBetween(me.id, wangLi.id, ps)!.title, '表姐');
    for (final p in ps.where((p) => p.group == PersonGroup.family)) {
      expect(kinshipBetween(me.id, p.id, ps), isNotNull, reason: p.name);
    }
  });

  group('长幼与性别细节', () {
    test('无生日时长幼不明，给出并列称呼', () {
      final ps = [
        const Person(id: 1, name: '我', isSelf: true, fatherId: 2),
        const Person(id: 2, name: '父', gender: Gender.male, fatherId: 3),
        const Person(id: 3, name: '祖', gender: Gender.male),
        const Person(id: 4, name: '伯叔', gender: Gender.male, fatherId: 3),
      ];
      expect(kinshipBetween(1, 4, ps)!.title, '伯父/叔叔');
    });

    test('只填了年份、同年出生 → 长幼不明', () {
      final ps = [
        Person(id: 1, name: '我', fatherId: 3, birthDate: DateTime(1990, 3, 1)),
        Person(
            id: 2,
            name: '兄弟',
            gender: Gender.male,
            fatherId: 3,
            birthDate: DateTime(1990),
            birthPrecision: BirthPrecision.year),
        const Person(id: 3, name: '父', gender: Gender.male),
      ];
      expect(kinshipBetween(1, 2, ps)!.title, '兄弟');
    });

    test('女性视角：丈夫那边', () {
      final ps = [
        const Person(id: 1, name: '我', gender: Gender.female, spouseId: 2),
        const Person(
            id: 2, name: '夫', gender: Gender.male, spouseId: 1, fatherId: 3),
        const Person(id: 3, name: '公', gender: Gender.male),
      ];
      expect(kinshipBetween(1, 2, ps)!.title, '老公');
      expect(kinshipBetween(1, 3, ps)!.title, '公公');
    });

    test('不相连的人没有称呼', () {
      final ps = [
        const Person(id: 1, name: '我'),
        const Person(id: 2, name: '路人'),
      ];
      expect(kinshipBetween(1, 2, ps), isNull);
    });
  });
}
