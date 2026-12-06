import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// 指纹 / 面容验证。真实实现接 `local_auth`（Android 需声明 USE_BIOMETRIC、
/// MainActivity 改为 FlutterFragmentActivity；iOS 需 NSFaceIDUsageDescription）。
abstract class Biometrics {
  /// 这台设备能不能用。Web 不支持。
  bool get available;

  /// 弹出验证；通过返回 true，取消 / 失败返回 false。
  Future<bool> authenticate(BuildContext context);
}

/// 演示用：明确标着"模拟"的对话框，让人选成功或取消。
/// 只为了先把界面流程走通，接入 local_auth 后整个替换掉。
class FakeBiometrics implements Biometrics {
  @override
  bool get available => !kIsWeb;

  @override
  Future<bool> authenticate(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.fingerprint, size: 40),
        title: Text(ctx.l10n.biometricFakeTitle),
        content: Text(ctx.l10n.biometricFakeBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.l10n.actionCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.l10n.biometricFakeOk)),
        ],
      ),
    );
    return ok == true;
  }
}
