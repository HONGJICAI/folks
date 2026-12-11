/// 设置的落盘：[Prefs]（shared_preferences）。
///
/// 有内存版 [MemoryPrefs]，测试和默认构造用，不碰平台通道。
library;

import 'package:shared_preferences/shared_preferences.dart';

/// 键值设置：启动时整份读进来，之后同步读、异步写。值一律存字符串，由各控制器自己编码。
abstract class Prefs {
  String? get(String key);

  /// [value] 为 null 时删除该键。
  Future<void> set(String key, String? value);
}

class MemoryPrefs implements Prefs {
  MemoryPrefs([Map<String, String>? initial]) : _m = {...?initial};
  final Map<String, String> _m;

  @override
  String? get(String key) => _m[key];

  @override
  Future<void> set(String key, String? value) async {
    if (value == null) {
      _m.remove(key);
    } else {
      _m[key] = value;
    }
  }
}

class SharedPrefs implements Prefs {
  SharedPrefs._(this._p);
  final SharedPreferencesWithCache _p;

  static Future<SharedPrefs> load() async => SharedPrefs._(
      await SharedPreferencesWithCache.create(
          cacheOptions: const SharedPreferencesWithCacheOptions()));

  @override
  String? get(String key) => _p.getString(key);

  @override
  Future<void> set(String key, String? value) =>
      value == null ? _p.remove(key) : _p.setString(key, value);
}
