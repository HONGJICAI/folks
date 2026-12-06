import '../models/person.dart';
import 'pinyin.dart';

/// 人物是否匹配搜索词：显示名 / 真名 / 手填称呼 / 标签，支持拼音（见 [textMatches]）。
/// 全局搜索、记一笔挑人、家人挑人共用。
bool personMatches(Person p, String query) {
  if (query.trim().isEmpty) return true;
  return textMatches(p.name, query) ||
      (p.realName != null && textMatches(p.realName!, query)) ||
      (p.customAppellation != null &&
          textMatches(p.customAppellation!, query)) ||
      p.tags.any((t) => textMatches(t, query));
}
