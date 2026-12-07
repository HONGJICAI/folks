import 'package:lpinyin/lpinyin.dart';

/// 按拼音排序 / 分组（像手机通讯录那样 A–Z，非字母的归到 "#" 放最后）。
/// 纯本地字典（lpinyin），不联网。

/// 常见多音字姓氏：字典默认取第一个读音（曾→céng），作姓时要改读。
/// 只作用于名字的第一个字。以后有了"读音"字段，用户手填的优先。
const _surnames = {
  '曾': 'zeng',
  '单': 'shan',
  '解': 'xie',
  '仇': 'qiu',
  '区': 'ou',
  '查': 'zha',
  '朴': 'piao',
  '覃': 'qin',
  '翟': 'zhai',
  '乐': 'yue',
  '缪': 'miao',
  '召': 'shao',
  '盖': 'ge',
  '繁': 'po',
  '种': 'chong',
  '秘': 'bi',
  '员': 'yun',
  '柏': 'bai',
  '万': 'wan',
  '贾': 'jia',
  '尉': 'yu',
  '长': 'chang',
  '重': 'chong',
  '藏': 'zang',
  '句': 'gou',
  '能': 'nai',
  '牟': 'mu',
  '宓': 'mi',
  '黑': 'he',
  // 繁体写法（台港用户）
  '單': 'shan',
  '區': 'ou',
  '樂': 'yue',
  '繆': 'miao',
  '蓋': 'ge',
  '種': 'chong',
  '員': 'yun',
  '萬': 'wan',
  '賈': 'jia',
  '長': 'chang',
};

final _cache = <String, String>{};

/// 排序用的拼音串：小写、每个字之间一个空格，如"曾凡" → "zeng fan"。
/// 非汉字原样保留（"Tony" → "t o n y"）。
String pinyinKey(String name) => _cache.putIfAbsent(name, () {
      if (name.isEmpty) return '';
      final first = name[0];
      final head = _surnames[first] ?? PinyinHelper.getPinyinE(first);
      final rest = name.length > 1
          ? ' ${PinyinHelper.getPinyinE(name.substring(1))}'
          : '';
      return '$head$rest'.toLowerCase();
    });

/// 分组字母：A–Z；数字、符号、表情等归 "#"。
String indexLetter(String name) {
  final key = pinyinKey(name.trim());
  if (key.isEmpty) return '#';
  final c = key[0].toUpperCase();
  return RegExp('[A-Z]').hasMatch(c) ? c : '#';
}

/// 按拼音比较："#" 组排在 Z 后面；同拼音再按原字比，保证稳定。
int comparePinyin(String a, String b) {
  final la = indexLetter(a), lb = indexLetter(b);
  if (la != lb) {
    if (la == '#') return 1;
    if (lb == '#') return -1;
    return la.compareTo(lb);
  }
  final c = pinyinKey(a).compareTo(pinyinKey(b));
  return c != 0 ? c : a.compareTo(b);
}

/// 文字是否匹配搜索词：原文包含，或者按拼音匹配。
///
/// 拼音按**音节边界**对齐，不在拼音串里随便找子串（免得"an"把"单 shan""范 fan"都搜出来）。
/// 每个音节可以打全拼或只打首字母，最后一个可以只打前半截：
/// "陈晓明" ← chenxiaoming / cxm / chenxm / xiaom / chenxiaom。
bool textMatches(String text, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  if (text.toLowerCase().contains(q)) return true;
  final compact = q.replaceAll(' ', '');
  if (!RegExp(r'^[a-z]+$').hasMatch(compact)) return false; // 带汉字等就只比原文
  final syllables =
      pinyinKey(text).split(' ').where((s) => s.isNotEmpty).toList();
  for (var start = 0; start < syllables.length; start++) {
    if (_matchFrom(syllables, start, compact)) return true;
  }
  return false;
}

bool _matchFrom(List<String> syllables, int i, String q) {
  if (q.isEmpty) return true;
  if (i >= syllables.length) return false;
  final s = syllables[i];
  // 全拼优先，其次首字母；剩下的查询词比这个音节短时，允许只打前半截（必须是查询的结尾）。
  if (q.startsWith(s) && _matchFrom(syllables, i + 1, q.substring(s.length))) {
    return true;
  }
  if (s.length > 1 &&
      q[0] == s[0] &&
      _matchFrom(syllables, i + 1, q.substring(1))) {
    return true;
  }
  return q.length < s.length && s.startsWith(q);
}
