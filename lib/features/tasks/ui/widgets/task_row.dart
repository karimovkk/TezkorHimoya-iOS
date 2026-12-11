import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/client_avatar.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';

import 'package:tezkor_himoya_app/features/tasks/data/models/work_task.dart';
import 'package:tezkor_himoya_app/features/tasks/logic/task_rules.dart';
import 'package:tezkor_himoya_app/features/tasks/ui/widgets/task_labels.dart';
import 'package:tezkor_himoya_app/features/tasks/ui/widgets/task_priority_mark.dart';

/// Vazifa kartasi (2026-12-02, egasi namunasi `design/references/2026-12-02/2.png` — "mana shunaqa joylashuv
/// yoqdi"): har vazifa — alohida oq karta. Tepada qalin nom (bajarilgani — ustidan chizilgan, kulrang), ostida
/// kulrang ish nomi (bo'lmasa — mijoz), o'ngda bosqich doirasi (bo'sh — bajarilishi kerak, sekundomer — jarayonda,
/// ko'z — tekshiruvda, ✓ — bajarildi; bosilsa — keyingi bosqich, bajarilganda — qayta ochiladi). Ingichka
/// chiziqdan keyin pastki qator: muddat ("Bugun", "Ertaga", "28-noy"; o'tgani qizil, bugungisi ko'k), bosqich va
/// ro'yxat ("Jarayonda · Ro'yxat 2/4"), muhimida ko'k bayroqcha, o'ngda mijoz avatari. Bosish — tafsilot, bosib
/// turish — amallar oynasi. Hech narsa "…" bilan kesilmaydi.
class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.task,
    required this.today,
    this.readOnly = false,
    this.busy = false,
    this.divider = true,
    this.onOpen,
    this.onStage,
    this.onMenu,
    this.ringKey,
  });

  final WorkTask task;
  final DateTime today;
  final bool readOnly;
  final bool busy;

  /// Eski guruh ro'yxati uchun edi (qatorlar orasidagi chiziq); karta ko'rinishida e'tiborga olinmaydi.
  final bool divider;
  final VoidCallback? onOpen;

  /// Doira bosildi: yangi bosqich (keyingisi yoki bajarilgandan — "bajarilishi kerak").
  final ValueChanged<TaskStage>? onStage;
  final VoidCallback? onMenu;

  /// Tanishtiruv ko'rsatkichi uchun doira kaliti.
  final Key? ringKey;

  static const radius = 18.0;

  /// Qisqa muddat: "Bugun", "Ertaga", "28-noy".
  static String shortDue(AppLocalizations l, String key, DateTime today, String lang) {
    final d = TaskRules.parseDay(key);
    if (d == null) return '';
    if (key == TaskRules.dayKey(today)) return l.tasksDueTodayShort;
    if (key == TaskRules.dayKey(today.add(const Duration(days: 1)))) return l.tasksDueTomorrowShort;
    return TaskLabels.dayShort(d, lang, today: today);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final lang = TaskLabels.langOf(context);
    final t = task;
    final todayKey = TaskRules.dayKey(today);
    final stage = TaskRules.stageOf(t.status);
    final done = stage == TaskStage.done;
    final blocked = TaskRules.blocked(t) && !done;
    final overdue = TaskRules.overdue(t, todayKey);
    final high = TaskRules.priorityOf(t.priority) == 'high' && !done;
    final target = done ? TaskStage.todo : TaskRules.next(stage);
    final canMove = !readOnly && !busy && onStage != null && target != null;
    final due = shortDue(l, t.dueDate, today, lang);
    final subtitle = t.caseTitle.isNotEmpty ? t.caseTitle : t.clientName;
    final meta = [
      blocked ? l.tasksBlocked : TaskLabels.stage(l, stage),
      if (t.checklist.isNotEmpty) l.tasksChecklistCount(t.checkedCount, t.checklist.length),
    ].join(' · ');
    final dueColor = done
        ? cs.onSurfaceVariant
        : (overdue ? cs.error : (t.dueDate == todayKey ? cs.primary : cs.onSurface));
    final ringLabel = done ? l.tasksStageTodo : (target == null ? '' : TaskLabels.nextAction(l, target));
    final muted = cs.onSurfaceVariant;

    final ring = KeyedSubtree(
      key: ringKey,
      child: Semantics(
        button: true,
        label: ringLabel,
        child: InkResponse(
          key: ValueKey('task-ring-${t.id}'),
          radius: 24,
          onTap: canMove
              ? () {
                  HapticFeedback.selectionClick();
                  onStage!(target);
                }
              : null,
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: busy
                  ? SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2, color: cs.primary))
                  : TaskStageRing(stage: stage, blocked: blocked, size: 26),
            ),
          ),
        ),
      ),
    );

    final head = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Uzun so'z sig'masa shrift biroz kichrayadi — so'z o'rtasidan bo'linmaydi.
                FitText(
                  t.title,
                  minScale: 0.5,
                  style: theme.textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    color: done ? muted : cs.onSurface,
                    decoration: done ? TextDecoration.lineThrough : null,
                    decorationColor: muted,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  FitText(
                    subtitle,
                    minScale: 0.6,
                    style: theme.textTheme.bodySmall!.copyWith(color: muted, height: 1.35),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 4),
        ring,
      ],
    );

    final foot = Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: due.isEmpty ? TaskLabels.time(l, TaskTime.noDue) : due,
                  style: TextStyle(color: due.isEmpty ? muted : dueColor, fontWeight: FontWeight.w600),
                ),
                const TextSpan(text: '   '),
                TextSpan(
                  text: meta,
                  style: TextStyle(color: blocked ? cs.error : muted.withValues(alpha: 0.85)),
                ),
              ],
            ),
            style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
          ),
        ),
        // Yuqori muhimlik — «!!!» (formadagi va tafsilotdagi belgi; avval bayroqcha edi).
        if (high) ...[
          const SizedBox(width: 8),
          Semantics(
            label: TaskLabels.priorityTag(l, t.priority),
            child: TaskPriorityMark(key: const ValueKey('task-row-high'), priority: t.priority, size: 20),
          ),
        ],
        if (t.clientName.isNotEmpty) ...[const SizedBox(width: 10), const ClientAvatar(size: 26)],
      ],
    );

    final radiusAll = BorderRadius.circular(radius);
    return Semantics(
      customSemanticsActions: {CustomSemanticsAction(label: l.tasksMore): ?onMenu},
      child: Material(
        color: dark ? cs.surfaceContainer : cs.surface,
        borderRadius: radiusAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('task-row-${t.id}'),
          onTap: onOpen,
          onLongPress: onMenu == null
              ? null
              : () {
                  HapticFeedback.mediumImpact();
                  onMenu!();
                },
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 6, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                head,
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10, top: 6, bottom: 10),
                  child: Divider(height: 1, thickness: 0.6, color: cs.outlineVariant.withValues(alpha: 0.8)),
                ),
                Padding(padding: const EdgeInsetsDirectional.only(end: 10), child: foot),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bosqich doirasi. Bosqich almashganda yangisi yengil "otilib" chiqadi ("Harakatni kamaytirish"da
/// darhol).
class TaskStageRing extends StatelessWidget {
  const TaskStageRing({super.key, required this.stage, this.blocked = false, this.size = 24});

  final TaskStage stage;
  final bool blocked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final ring = switch (stage) {
      TaskStage.done => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: cs.primary),
        child: Icon(AppIcons.check, size: size * 0.62, color: cs.onPrimary),
      ),
      TaskStage.todo => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: blocked ? cs.error : cs.outline, width: 2),
        ),
        child: blocked ? Icon(AppIcons.pause, size: size * 0.55, color: cs.error) : null,
      ),
      // "Jarayonda": ko'k halqa ichida sekundomer (2026-12-03, egasi: yarim doira "juda g'alati, tushunarsiz").
      TaskStage.doing => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: cs.primary.withValues(alpha: 0.1),
          border: Border.all(color: cs.primary, width: 2),
        ),
        child: Icon(AppIcons.timer, size: size * 0.6, color: cs.primary),
      ),
      TaskStage.review => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: cs.primary, width: 2),
        ),
        child: Icon(AppIcons.visibility, size: size * 0.58, color: cs.primary),
      ),
    };
    return AnimatedSwitcher(
      duration: motionDurationOf(context, const Duration(milliseconds: 260)),
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
      child: KeyedSubtree(key: ValueKey('${stage.name}-$blocked'), child: ring),
    );
  }
}
