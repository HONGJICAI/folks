import 'package:flutter_test/flutter_test.dart';
import 'package:folks/util/pinyin.dart';

void main() {
  test('按拼音排，而不是按 Unicode 编码', () {
    final names = ['林婷', '张三', '陈晓明', '阿杰'];
    names.sort(comparePinyin);
    expect(names, ['阿杰', '陈晓明', '林婷', '张三']);
  });

  test('多音字姓按姓氏读音', () {
    expect(indexLetter('曾凡'), 'Z');
    expect(indexLetter('单雨'), 'S');
    expect(indexLetter('解晓东'), 'X');
    expect(pinyinKey('曾凡'), 'zeng fan');
  });

  test('英文名按字母；数字、符号归 "#" 并排在最后', () {
    expect(indexLetter('Tony'), 'T');
    expect(indexLetter('7号'), '#');
    final names = ['7号', 'Tony', '赵一鸣', '陈晓明'];
    names.sort(comparePinyin);
    expect(names, ['陈晓明', 'Tony', '赵一鸣', '7号']);
  });

  test('拼音搜索：全拼、首字母、混打、只打前半截', () {
    for (final q in ['chenxiaoming', 'cxm', 'chenxm', 'xiaom', 'chenx', 'CXM']) {
      expect(textMatches('陈晓明', q), isTrue, reason: q);
    }
    expect(textMatches('曾凡', 'zf'), isTrue); // 多音字姓按姓氏读音
    expect(textMatches('现同事', 'xts'), isTrue); // 标签也能拼音搜
  });

  test('拼音搜索按音节对齐，不乱匹配子串', () {
    expect(textMatches('单雨', 'an'), isFalse); // shan yu 里有 an，但不在音节开头
    expect(textMatches('陈晓明', 'hen'), isFalse);
    expect(textMatches('陈晓明', 'cxmx'), isFalse);
    expect(textMatches('陈晓明', '晓明'), isTrue); // 原文照样能搜
  });

  test('繁体名字：按拼音排，多音字姓的繁体写法也认', () {
    expect(pinyinKey('張偉'), 'zhang wei');
    expect(indexLetter('單雨'), 'S');
    expect(indexLetter('區家明'), 'O');
    expect(textMatches('陳曉明', 'cxm'), isTrue);
  });
}
