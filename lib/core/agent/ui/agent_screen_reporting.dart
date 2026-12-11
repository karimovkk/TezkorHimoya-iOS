import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'agent_ui_runtime.dart';

/// Sahifa agentga o'z holatini aytadi ([agentScreenReportProvider], `ui_context`): tanlangan obyekt va faol
/// filtrlar. Sahifa ko'ringanda (ustidagi sahifa yopilganda, tab qaytganda) va [reportToAgent] chaqirilganda yoziladi;
/// ko'rinmay turganda yozilmaydi (ustidagi sahifaning holatini bosib ketmasin), yopilganda — o'chiriladi.
mixin AgentScreenReporting<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// Ekran kaliti (`orders`, `files`…).
  String get agentScreen;

  /// Hozirgi holat.
  AgentScreenReport agentReport();

  bool _queued = false;
  bool _visible = false;
  AgentScreenReports? _reports;
  AgentScreenReport? _last;

  /// Holat o'zgardi — keyingi kadrda yoziladi (bir kadrda bir marta).
  void reportToAgent() {
    if (_queued) return;
    _queued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      if (!mounted || !_visible) return;
      final r = agentReport();
      _last = r;
      _reports?.report(r);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reports ??= ref.read(agentScreenReportProvider.notifier);
    final visible = TickerMode.valuesOf(context).enabled;
    final shown = visible && !_visible;
    _visible = visible;
    if (shown) reportToAgent();
  }

  @override
  void dispose() {
    final reports = _reports;
    final last = _last;
    // Daraxt yopilayotganda provayder o'zgartirilmaydi — keyingi mikrovazifada; faqat o'zi yozgani.
    if (reports != null && last != null) {
      scheduleMicrotask(() {
        try {
          reports.clearIf(last);
        } catch (_) {}
      });
    }
    super.dispose();
  }
}
