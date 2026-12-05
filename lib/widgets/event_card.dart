import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/l10n.dart';
import '../models/event.dart';
import '../models/person.dart';
import '../theme/app_theme.dart';
import '../util/dates.dart';
import 'event_style.dart';
import 'local_image.dart';

/// 回忆 / 人情往来事件卡片。回忆 Tab 和成员详情页的时光轴共用。
class EventCard extends StatelessWidget {
  const EventCard(
      {super.key, required this.event, required this.byId, this.onTap});

  final Event event;

  /// person id → Person，用于把绑定的人 id 还原成人名。
  final Map<int, Person> byId;

  /// 点击回调（如打开编辑）。为空则不可点。
  final VoidCallback? onTap;

  String get _names => event.boundPersonIds
      .map((id) => byId[id]?.displayName ?? '#$id')
      .join('、');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final when = relativePast(event.occurDate, DateTime.now(), context.l10n);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
        padding: const EdgeInsets.all(Dim.pad),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TypeBadge(type: event.type),
            const SizedBox(width: Dim.gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(event.title,
                            style: theme.textTheme.titleMedium),
                      ),
                      if (event.isMoney) _AmountBadge(event: event),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _names.isEmpty ? when : '$when · $_names',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (event.boundPersonIds.isEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person_off_outlined,
                            size: 13, color: scheme.tertiary),
                        const SizedBox(width: 4),
                        Text(context.l10n.noLinkedMembers,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: scheme.tertiary)),
                      ],
                    ),
                  ],
                  if (event.detail != null && event.detail!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(event.detail!,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                  if (event.tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final tag in event.tags)
                          Chip(
                            label: Text('#$tag'),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                      ],
                    ),
                  ],
                  if (event.photoPaths.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 72,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: event.photoPaths.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 6),
                        itemBuilder: (_, i) => LocalImage(event.photoPaths[i]),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

/// 事件类型的小方块图标（线条图标 + 浅绿底）。
class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.type});
  final EventType type;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(eventTypeIcon(type), size: 20, color: scheme.primary),
    );
  }
}

class _AmountBadge extends StatelessWidget {
  const _AmountBadge({required this.event});
  final Event event;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isExpense = event.direction == MoneyDirection.expense;

    // 无金额 = 实物礼物：不显示金钱，只标送出/收到。
    if (event.amount == null) {
      final label =
          isExpense ? context.l10n.giftGiven : context.l10n.giftReceived;
      return Text(label,
          style: TextStyle(
              color: moneyColor(scheme, isExpense: isExpense),
              fontSize: 12,
              fontWeight: FontWeight.w500));
    }

    final sign = isExpense ? '−' : '+';
    return Text(
      '$sign${formatYuan(event.amount!)}',
      style: TextStyle(
        color: moneyColor(scheme, isExpense: isExpense),
        fontWeight: FontWeight.w700,
        fontSize: 15,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

/// 时间线上的一条回忆：左边圆点 + 竖线，右边日期、标题、相关的人，往来金额靠右。
/// 首页"最近的回忆"、人物详情"一起的回忆"用；回忆 Tab 仍用带照片的 [EventCard]。
class EventTimelineRow extends StatelessWidget {
  const EventTimelineRow({
    super.key,
    required this.event,
    required this.byId,
    this.first = false,
    this.last = false,
    this.padding = const EdgeInsets.symmetric(horizontal: Dim.pad + 4),
    this.onTap,
  });

  final Event event;
  final Map<int, Person> byId;
  final EdgeInsetsGeometry padding;
  final bool first; // 第一条用实心圆点
  final bool last; // 最后一条不画下方竖线、不画分隔线
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final names = event.boundPersonIds
        .map((id) => byId[id]?.displayName)
        .nonNulls
        .join('、');
    // 今年的只写月日，往年的带上年份，免得把前年的事看成今年。
    final locale = Localizations.localeOf(context).toLanguageTag();
    final d = event.occurDate;
    final date = (d.year == DateTime.now().year
            ? DateFormat.MMMd(locale)
            : DateFormat.yMMMd(locale))
        .format(d);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: padding,
        // 行高由右侧内容决定；圆点和竖线叠在左边，不用 IntrinsicHeight
        // （web 上文字的估算高度和实际差 1px，会溢出）。
        child: Stack(
          children: [
            if (!last)
              Positioned(
                left: 5.5,
                top: 29,
                bottom: 0,
                child: Container(width: 1, color: scheme.outlineVariant),
              ),
            Positioned(
              left: 1.5,
              top: 20,
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: first ? scheme.primary : null,
                  border: first
                      ? null
                      : Border.all(color: scheme.primary, width: 1.5),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 26),
              child: Container(
                  padding: const EdgeInsets.fromLTRB(0, 14, 0, 16),
                  decoration: BoxDecoration(
                    border: last
                        ? null
                        : Border(
                            bottom: BorderSide(color: scheme.outlineVariant)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(date, style: theme.textTheme.bodySmall),
                            const SizedBox(height: 4),
                            Text(event.title,
                                style: theme.textTheme.titleMedium),
                            if (names.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(names,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall),
                            ],
                          ],
                        ),
                      ),
                      if (event.isMoney) ...[
                        const SizedBox(width: 10),
                        _AmountBadge(event: event),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
