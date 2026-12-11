import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../../utils/date_format.dart';
import 'agent_ui_screens.dart';

/// Ro'yxat sahifasiga havola (agent yoki bildirishnoma) bergan sana oralig'i (MD §F): `date_from`/`date_to`
/// (`YYYY-MM-DD`, Toshkent kunlari) doim ustun, faqat `date` bo'lsa (`today`, `this_week`…) — bugungi Toshkent kuniga
/// nisbatan (backend `terms.range_for` bilan bir qoida: hafta dushanbadan). `date` — kapsula nomi uchun.
@immutable
class LinkDays {
  const LinkDays({required this.from, required this.to, this.preset = ''});

  /// Oraliq boshi (UTC, kiradi) va oxiri (UTC, kirmaydi).
  final DateTime from;
  final DateTime to;

  /// `today`, `yesterday`, `tomorrow`, `this_week`, `last_week`, `next_week`, `this_month`, `last_month`,
  /// `month_to_date` yoki '' (boshqa oraliq — nomi sanalardan).
  final String preset;

  static const presets = {
    'today',
    'yesterday',
    'tomorrow',
    'this_week',
    'last_week',
    'next_week',
    'this_month',
    'last_month',
    'month_to_date',
  };

  /// [t] shu oraliqqa tushadimi.
  bool contains(DateTime? t) {
    if (t == null) return false;
    final u = t.toUtc();
    return !u.isBefore(from) && u.isBefore(to);
  }

  /// Birinchi va oxirgi kun (`YYYY-MM-DD`, Toshkent).
  String get firstDay => tashkentDay(from);
  String get lastDay => tashkentDay(to.subtract(const Duration(days: 1)));

  /// Sahifa agentga aytadigan filtr (`ui_context.filters`).
  Map<String, Object> get report => {if (preset.isNotEmpty) 'date': preset, 'date_from': firstDay, 'date_to': lastDay};

  /// Havoladan; sana yo'q yoki noto'g'ri — null.
  static LinkDays? of(Map<String, String> q, {DateTime? now}) {
    final raw = (q['date'] ?? '').trim().toLowerCase();
    final preset = switch (raw) {
      'week' => 'this_week',
      'month' => 'this_month',
      _ => raw,
    };
    final named = presets.contains(preset) ? preset : '';
    final pair = tashkentDays(q['date_from'] ?? '', q['date_to'] ?? '');
    if (pair != null) return LinkDays(from: pair.from, to: pair.to, preset: named);
    if (named.isEmpty) return null;
    return presetOf(named, now: now);
  }

  /// [preset] oralig'i hozirgi Toshkent kuniga nisbatan.
  static LinkDays presetOf(String preset, {DateTime? now}) {
    final t = tashkentOf(now ?? DateTime.now());
    final today = DateTime.utc(t.year, t.month, t.day);
    DateTime start(DateTime day) => day.subtract(const Duration(hours: 5));
    LinkDays span(DateTime a, DateTime bInclusive) =>
        LinkDays(from: start(a), to: start(bInclusive.add(const Duration(days: 1))), preset: preset);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final monthStart = DateTime.utc(today.year, today.month);
    final nextMonth = DateTime.utc(today.year, today.month + 1);
    return switch (preset) {
      'yesterday' => span(today.subtract(const Duration(days: 1)), today.subtract(const Duration(days: 1))),
      'tomorrow' => span(today.add(const Duration(days: 1)), today.add(const Duration(days: 1))),
      'this_week' => span(monday, monday.add(const Duration(days: 6))),
      'last_week' => span(monday.subtract(const Duration(days: 7)), monday.subtract(const Duration(days: 1))),
      'next_week' => span(monday.add(const Duration(days: 7)), monday.add(const Duration(days: 13))),
      'this_month' => span(monthStart, nextMonth.subtract(const Duration(days: 1))),
      'last_month' => span(DateTime.utc(today.year, today.month - 1), monthStart.subtract(const Duration(days: 1))),
      'month_to_date' => span(monthStart, today),
      _ => span(today, today),
    };
  }

  /// Kapsula nomi: "Bugun", "Shu hafta"… yoki "3 dek – 7 dek" / "7 dek".
  String label(AppLocalizations l) {
    final lang = l.localeName;
    final named = switch (preset) {
      'today' => l.agentFilterToday,
      'yesterday' => l.agentFilterYesterday,
      'tomorrow' => l.agentFilterTomorrow,
      'this_week' => l.agentFilterThisWeek,
      'last_week' => l.agentFilterLastWeek,
      'next_week' => l.agentFilterNextWeek,
      'this_month' => l.agentFilterThisMonth,
      'last_month' => l.agentFilterLastMonth,
      'month_to_date' => l.agentFilterMonthToDate,
      _ => '',
    };
    if (named.isNotEmpty) return named;
    // Kun sanasi (Toshkent kuni) — mahalliy soat mintaqasidan qat'i nazar o'sha kun chiqsin.
    DateTime local(String day) {
      final p = day.split('-').map(int.parse).toList();
      return DateTime(p[0], p[1], p[2], 12);
    }

    final a = formatDatePattern(local(firstDay), 'd MMM', lang);
    if (firstDay == lastDay) return a;
    return l.agentFilterRange(a, formatDatePattern(local(lastDay), 'd MMM', lang));
  }

  @override
  bool operator ==(Object other) =>
      other is LinkDays && other.from == from && other.to == to && other.preset == preset;

  @override
  int get hashCode => Object.hash(from, to, preset);
}
