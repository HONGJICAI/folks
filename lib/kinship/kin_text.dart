/// 称呼推算结果的多语言输出层。
///
/// 引擎（kinship.dart）只认中文称谓表，算出的是简体中文称呼 + 一条与语言无关的关系链
/// （`f,ob` = 父亲的哥哥）。这里按界面语言转成最终文字：
/// - 简体：原样；
/// - 繁体：逐字转换（称谓用字很少，手写对照表，避免通用转换表的一字多义错误）；
/// - 英文：按关系链拼英文说法（"uncle · father's older brother"），不硬套中文的细分。
library;

import 'package:flutter/widgets.dart';

import 'kinship.dart';

enum KinLang { hans, hant, en }

/// 界面语言 → 称呼语言。繁体看 scriptCode，或台湾/香港/澳门地区。
KinLang kinLangOf(Locale locale) {
  if (locale.languageCode != 'zh') return KinLang.en;
  if (locale.scriptCode == 'Hant' ||
      const {'TW', 'HK', 'MO'}.contains(locale.countryCode)) {
    return KinLang.hant;
  }
  return KinLang.hans;
}

/// 称谓表、引擎拼接用语、农历月日名里出现的简体字 → 繁体。
/// 只收确实会出现的字；其余字简繁同形（爸、叔、姑、舅、岳……）。
const _hant = {
  '亲': '親', '儿': '兒', '内': '內', '妇': '婦', '妈': '媽', '婶': '嬸',
  '孙': '孫', '爷': '爺', '腊': '臘', '连': '連', '闰': '閏', '随': '隨',
  '侄': '姪', // 台港习惯写"姪"（姪子、內姪）
};

/// 当前界面语言对应的称呼语言（随语言切换重建）。
KinLang watchKinLang(BuildContext context) =>
    kinLangOf(Localizations.localeOf(context));

/// 简体称呼 → 繁体（只转 [_hant] 里的字）。
String toHant(String s) =>
    s.split('').map((c) => _hant[c] ?? c).join();

/// 称呼文字。[compact] 用于家族树的窄格子。
String kinTitle(Kinship k, KinLang lang, {bool compact = false}) {
  switch (lang) {
    case KinLang.hans:
      return compact ? _compactZh(k.title) : k.title;
    case KinLang.hant:
      return toHant(compact ? _compactZh(k.title) : k.title);
    case KinLang.en:
      return kinEnglish(k.chain, compact: compact);
  }
}

String _compactZh(String t) =>
    t.replaceAll('（随老婆叫）', '·随妻').replaceAll('（随老公叫）', '·随夫');

// ---------------------------------------------------------------------------
// 英文

/// 每一步的英文说法。
const _stepEn = {
  'f': 'father',
  'm': 'mother',
  'h': 'husband',
  'w': 'wife',
  'sp': 'spouse',
  's': 'son',
  'd': 'daughter',
  'c': 'child',
  'ob': 'older brother',
  'lb': 'younger brother',
  'xb': 'brother',
  'os': 'older sister',
  'ls': 'younger sister',
  'xs': 'sister',
  'sib': 'sibling',
};

/// 英语里有专门叫法的关系（链已归并：长幼去掉、兄弟→b、姐妹→x、配偶统一 p、
/// 父母 P、子女 C）。英语不分父系母系、不分长幼，所以比中文表粗得多。
const _termEn = {
  'P': 'parent',
  'C': 'child',
  'b': 'brother',
  'x': 'sister',
  'P,P': 'grandparent',
  'P,P,P': 'great-grandparent',
  'C,C': 'grandchild',
  'C,C,C': 'great-grandchild',
  'p,P': 'parent-in-law',
  'C,p': 'child-in-law',
  'b,p': 'sister-in-law',
  'p,x': 'sister-in-law',
  'x,p': 'brother-in-law',
  'p,b': 'brother-in-law',
  'b,C': 'nephew/niece',
  'x,C': 'nephew/niece',
  'P,b': 'uncle',
  'P,x': 'aunt',
  'P,b,p': 'aunt',
  'P,x,p': 'uncle',
  'P,P,b': 'great-uncle',
  'P,P,x': 'great-aunt',
  'P,b,C': 'cousin',
  'P,x,C': 'cousin',
};

String _norm(String step) {
  final s = step.replaceAll(RegExp(r'[+-]$'), '');
  return switch (s) {
    'f' || 'm' => 'P',
    's' || 'd' || 'c' => 'C',
    'h' || 'w' || 'sp' => 'p',
    'ob' || 'lb' || 'xb' => 'b',
    'os' || 'ls' || 'xs' => 'x',
    _ => s,
  };
}

/// 一段链的专门叫法，按性别细化（parent → father 等）。没有专门叫法返回 null。
String? _term(List<String> steps) {
  final key = steps.map(_norm).join(',');
  final t = _termEn[key];
  if (t == null) return null;
  final last = steps.last.replaceAll(RegExp(r'[+-]$'), '');
  final male = const {'f', 's', 'h', 'ob', 'lb', 'xb'}.contains(last);
  final female = const {'m', 'd', 'w', 'os', 'ls', 'xs'}.contains(last);
  if (steps.length == 1) return _stepEn[last];
  String pick(String m, String f, String n) => male ? m : (female ? f : n);
  return switch (t) {
    'grandparent' => pick('grandfather', 'grandmother', t),
    'great-grandparent' => pick('great-grandfather', 'great-grandmother', t),
    'grandchild' => pick('grandson', 'granddaughter', t),
    'great-grandchild' => pick('great-grandson', 'great-granddaughter', t),
    'parent-in-law' => pick('father-in-law', 'mother-in-law', t),
    'child-in-law' => pick('son-in-law', 'daughter-in-law', t),
    'nephew/niece' => pick('nephew', 'niece', t),
    _ => t,
  };
}

/// 逐步直译："father's older brother"。
String _path(List<String> steps) => steps
    .map((s) => _stepEn[s.replaceAll(RegExp(r'[+-]$'), '')] ?? s)
    .join("'s ");

/// 拼描述：整段有叫法就用叫法；以配偶开头的先说配偶（"wife's grandfather"）；
/// 否则取最长的有叫法的前缀，再接剩下的。
String _describe(List<String> steps) {
  final whole = _term(steps);
  if (whole != null) return whole;
  if (steps.length > 1 && _norm(steps.first) == 'p') {
    return "${_path(steps.sublist(0, 1))}'s ${_describe(steps.sublist(1))}";
  }
  for (var k = steps.length - 1; k >= 1; k--) {
    final head = _term(steps.sublist(0, k));
    if (head != null) return "$head's ${_describe(steps.sublist(k))}";
  }
  return _path(steps);
}

/// 关系链 → 英文称呼。
/// 有专门叫法且不止一步时，后面附上直译，补回英语丢掉的父系/母系、长幼信息：
/// "uncle · father's older brother"。[compact] 只给叫法（窄格子）。
String kinEnglish(String chain, {bool compact = false}) {
  if (chain.isEmpty) return 'self';
  final steps = chain.split(',');
  final described = _describe(steps);
  if (compact || steps.length == 1) return described;
  final literal = _path(steps);
  return described == literal ? literal : '$described · $literal';
}
