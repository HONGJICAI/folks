/// 设置的落盘：普通设置走 [Prefs]（shared_preferences），密钥类走 [SecretStore]
/// （flutter_secure_storage → Android Keystore / iOS Keychain）。
///
/// 两者都有内存版，测试和默认构造用，不碰平台通道。
library;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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

/// 密钥类的小数据（App 锁 PIN 的哈希）。
abstract class SecretStore {
  Future<String?> read(String key);

  /// [value] 为 null 时删除该键。
  Future<void> write(String key, String? value);
}

class MemorySecretStore implements SecretStore {
  final Map<String, String> _m = {};

  @override
  Future<String?> read(String key) async => _m[key];

  @override
  Future<void> write(String key, String? value) async {
    if (value == null) {
      _m.remove(key);
    } else {
      _m[key] = value;
    }
  }
}

class DeviceSecretStore implements SecretStore {
  static const _s = FlutterSecureStorage();

  @override
  Future<String?> read(String key) => _s.read(key: key);

  @override
  Future<void> write(String key, String? value) =>
      value == null ? _s.delete(key: key) : _s.write(key: key, value: value);
}
