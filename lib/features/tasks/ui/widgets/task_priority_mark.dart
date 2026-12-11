import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/features/tasks/logic/task_rules.dart';

/// Vazifa muhimligi belgisi — kod bilan chizilgan undov belgilari (iPhone «Eslatmalar»idagidek): Yuqori — «!!!»
/// (qizil, shoshilinch), O'rta — «!!» (ko'k), Past — «!» (kulrang). Soni — muhimlik darajasi, rang uni kuchaytiradi.
///
/// 2026-12-02, egasi: "iconlari tushunarsiz — o'rta, yuqori". Avvalgilari rad etilgan: ustunli «signal» belgisi
/// (2026-11-25, "internet belgisiga o'xshab qolgan") va olov / ↑ / ↓ (2026-12-02, "tushunarsiz"). Belgi hamma joyda
/// bitta: forma maydoni va ro'yxati, Vazifalarim qatori va tafsilot. Ekran o'quvchida o'qilmaydi — yonidagi matn
/// ("Yuqori", "Yuqori muhimlik") o'qiladi.
class TaskPriorityMark extends StatelessWidget {
  const TaskPriorityMark({super.key, required this.priority, this.size = 24, this.color});

  /// `high` / `medium` / `low` (boshqasi — `medium`, [TaskRules.priorityOf]).
  final String priority;

  /// Belgi qutisi (kvadrat); undovlar uning o'rtasida.
  final double size;

  /// null — muhimlik rangi ([colorOf]).
  final Color? color;

  /// Undovlar soni: Yuqori — 3, O'rta — 2, Past — 1.
  static int countOf(String priority) => switch (TaskRules.priorityOf(priority)) {
    'high' => 3,
    'low' => 1,
    _ => 2,
  };

  /// Muhimlik rangi: Yuqori — qizil, O'rta — brend ko'ki, Past — kulrang.
  static Color colorOf(ColorScheme cs, String priority) => switch (TaskRules.priorityOf(priority)) {
    'high' => cs.error,
    'low' => cs.onSurfaceVariant,
    _ => cs.primary,
  };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _MarksPainter(count: countOf(priority), color: color ?? colorOf(cs, priority)),
        ),
      ),
    );
  }
}

class _MarksPainter extends CustomPainter {
  const _MarksPainter({required this.count, required this.color});

  final int count;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    // Undov: tepasi biroz keng, pastga torayadigan yumaloq chiziq va ostida nuqta.
    final w = s * 0.15;
    final stem = s * 0.5;
    final gap = w * 0.7;
    final dot = w * 1.02;
    final step = w * 1.9;
    final height = stem + gap + dot;
    final total = w + step * (count - 1);
    final left = (size.width - total) / 2;
    final top = (size.height - height) / 2;
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;
    for (var i = 0; i < count; i++) {
      final x = left + step * i;
      final cx = x + w / 2;
      final r = w / 2;
      final bottom = w * 0.36;
      final path = Path()
        ..moveTo(x, top + r)
        ..arcToPoint(Offset(x + w, top + r), radius: Radius.circular(r))
        ..lineTo(cx + bottom, top + stem - bottom)
        ..arcToPoint(Offset(cx - bottom, top + stem - bottom), radius: Radius.circular(bottom))
        ..close();
      canvas
        ..drawPath(path, paint)
        ..drawCircle(Offset(cx, top + stem + gap + dot / 2), dot / 2, paint);
    }
  }

  @override
  bool shouldRepaint(_MarksPainter old) => old.count != count || old.color != color;
}
