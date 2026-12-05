import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/event.dart';

/// 回忆类型的线条图标（替代 emoji，跟随主题色）。
IconData eventTypeIcon(EventType type) => switch (type) {
      EventType.material => Icons.redeem_outlined,
      EventType.experience => Icons.landscape_outlined,
      EventType.milestone => Icons.flag_outlined,
    };

final _yuan = NumberFormat('#,##0.##');

/// 金额：`¥1,000`（千分位，小数有则留）。
String formatYuan(double amount) => '¥${_yuan.format(amount)}';

/// 往来金额的颜色：送出用正文色（像账单的支出），收到用品牌绿。
/// 不用红绿对立——这里记的是人情，不是盈亏。
Color moneyColor(ColorScheme scheme, {required bool isExpense}) =>
    isExpense ? scheme.onSurface : scheme.primary;
