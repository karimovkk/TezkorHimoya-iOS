import 'dart:async';

import 'package:flutter/foundation.dart' show immutable, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tezkor_himoya_app/core/agent/agent_providers.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_runtime.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_screens.dart';

/// Bajarilmagan ekran amali haqida xabar ([actionId], [code]): matnli suhbatda — `POST /agent/ui/results`, ovozli
/// seansda — `ui_result` xabari.
typedef AgentUiReport = void Function(String actionId, String code);

/// Agent javobidagi ekran qadamlari: oyna xosti bajaradi (matnli suhbat va ovozli seans — bitta navbat).
@immutable
class AgentDriveJob {
  const AgentDriveJob({
    required this.seq,
    required this.runId,
    required this.ui,
    required this.report,
    this.reply = '',
    this.voice = false,
    this.card,
    this.route = '',
  });

  final int seq;
  final String runId;
  final AgentUi ui;
  final AgentUiReport report;

  /// Javob matni (varaq yopiq turganda tugma ustida qisqa ko'rinadi).
  final String reply;
  final bool voice;

  /// Ekran qadami yo'q, lekin ochiladigan yagona karta bor ([AgentUi.soleCard]) — xost uni ochadi.
  final AgentCard? card;

  /// Ekran qadami yo'q — ilova gapning o'zidan topgan sahifa ([AgentLocalIntent]); bo'sh — yo'q.
  final String route;
}

final agentDriveProvider = NotifierProvider<AgentDrive, AgentDriveJob?>(AgentDrive.new);

class AgentDrive extends Notifier<AgentDriveJob?> {
  int _seq = 0;

  @override
  AgentDriveJob? build() {
    ref.watch(agentSellerKeyProvider);
    return null;
  }

  void submit({
    required String runId,
    required AgentUi ui,
    required AgentUiReport report,
    String reply = '',
    bool voice = false,
    AgentCard? card,
    String route = '',
  }) => state = AgentDriveJob(
    seq: ++_seq,
    runId: runId,
    ui: ui,
    report: report,
    reply: reply,
    voice: voice,
    card: card,
    route: route,
  );
}

/// Oyna xosti beradigan imkoniyatlar (testlarda soxta).
abstract interface class AgentUiDriver {
  /// Suhbat varag'i yopiladi — ostidagi sahifa ko'rinsin.
  Future<void> reveal();

  /// Sahifani ochadi (to'liq yo'l, so'rov parametrlari bilan). Ochib bo'lmasa (hisobga yopiq, noma'lum yo'l) — false.
  Future<bool> open(String route);

  /// Oldingi sahifa (yo'q bo'lsa — bosh sahifa).
  void back();

  /// Qisqa xabar ([level]: `info`, `warning`, `error`).
  void toast(String text, {String level = 'info'});

  /// "Ekranda topilmadi".
  void notFound();

  /// Yo'riqnoma (qadamlar ekran ustida).
  Future<void> tour(AgentUiStep step);

  /// Agent ekranni boshqaryapti (ekran chetida nur).
  void working(bool on);
}

/// Bajarilmagan amal kodlari (backend `^[a-z0-9_.-]*$`, ≤ 40).
abstract final class AgentUiCodes {
  /// Sahifa ochilmadi (hisobga yopiq yoki ilova bilmaydi).
  static const screenNotFound = 'screen_not_found';

  /// Qator ekranda topilmadi.
  static const targetNotFound = 'target_not_found';

  /// Forma ochilmadi (agent tayyorlagan maydonlar olinmadi).
  static const formNotFound = 'form_not_found';

  /// Yo'riqnoma qadamlari yo'q.
  static const tourEmpty = 'tour_empty';
}

/// `ui_render.mobile` qadamlarini tartib bilan bajaradi (MD §I.2):
///
/// 1. `navigate` — sahifa to'liq yo'li bilan ochiladi; qadamda yoritiladigan qator bo'lsa, sahifa uni topib
///    yoritgani kutiladi ([AgentFocusHub]); topilmasa — "Ekranda topilmadi" va `target_not_found`.
/// 2. `prefill` — maydonlar [AgentPrefills] orqali formaga beriladi (so'rov qatori ularni ko'tarmaydi); forma ularni
///    olgani kutiladi. Forma HECH QACHON o'zi saqlanmaydi.
/// 3. `tour`, `back`, `toast`.
///
/// Har ish (run) ichida amal bir marta bajariladi (takror javob, ovoz va matn bir xil ishni bersa ham). Bajarilmagan
/// amal jim qayta urinilmaydi — server xabardor qilinadi va uning izohi chatga tushadi.
class AgentUiExecutor {
  AgentUiExecutor({
    required this.driver,
    required this.hub,
    required this.prefills,
    this.wait = const Duration(seconds: 8),
  });

  final AgentUiDriver driver;
  final AgentFocusHub hub;
  final AgentPrefills prefills;

  /// Sahifa qatorni topishi (yoki forma maydonlarni olishi) uchun shuncha kutiladi.
  final Duration wait;

  final _done = <String>{};
  Future<void> _chain = Future.value();
  bool _disposed = false;

  /// Vazifalar sahifasidagi `focus` filtri nomlari (id emas).
  @visibleForTesting
  static const taskFilters = {'todo', 'doing', 'review', 'done', 'open', 'all', 'today', 'overdue', 'week'};

  /// Ish navbatga qo'yiladi: oldingisi tugagach bajariladi.
  Future<void> run(AgentDriveJob job) {
    final next = _chain.then((_) => _run(job));
    _chain = next.catchError((Object _) {});
    return _chain;
  }

  void dispose() => _disposed = true;

  Future<void> _run(AgentDriveJob job) async {
    final ui = job.ui;
    if (_disposed || !ui.drives) return;
    final steps = [
      for (final s in ui.steps)
        if (_done.add('${job.runId}/${s.actionId}')) s,
    ];
    if (steps.isEmpty) return;
    driver.working(true);
    try {
      await driver.reveal();
      for (final s in steps) {
        if (_disposed) return;
        await _step(job, s);
      }
    } finally {
      if (!_disposed) driver.working(false);
    }
  }

  Future<void> _step(AgentDriveJob job, AgentUiStep s) async {
    switch (s.kind) {
      case AgentStepKind.navigate:
        await _navigate(job, s);
      case AgentStepKind.prefill:
        await _prefill(job, s);
      case AgentStepKind.tour:
        if (s.steps.isEmpty) {
          job.report(s.actionId, AgentUiCodes.tourEmpty);
          return;
        }
        await driver.tour(s);
      case AgentStepKind.back:
        driver.back();
      case AgentStepKind.toast:
        if (s.title.isNotEmpty) driver.toast(s.title, level: s.level);
      case AgentStepKind.unknown:
        break;
    }
  }

  Future<void> _navigate(AgentDriveJob job, AgentUiStep s) async {
    final key = focusKeyOf(s);
    final found = key.isEmpty ? null : hub.wait(key, within: wait);
    if (!await driver.open(s.route)) {
      if (key.isNotEmpty) hub.report(key, found: false);
      job.report(s.actionId, AgentUiCodes.screenNotFound);
      return;
    }
    if (found == null) return;
    if (await found == true) return;
    driver.notFound();
    job.report(job.ui.focusActionOf(s), AgentUiCodes.targetNotFound);
  }

  Future<void> _prefill(AgentDriveJob job, AgentUiStep s) async {
    final key = prefillKey(s.actionId);
    prefills.put(AgentPrefill(form: s.form, fields: s.prefill, runId: job.runId, actionId: s.actionId));
    final taken = hub.wait(key, within: wait);
    if (!await driver.open(s.route)) {
      prefills.drop();
      hub.report(key, found: false);
      job.report(s.actionId, AgentUiCodes.screenNotFound);
      return;
    }
    if (await taken == true) return;
    prefills.drop();
    job.report(s.actionId, AgentUiCodes.formNotFound);
  }

  /// Forma agent maydonlarini oldi — shu kalit bilan aytadi.
  static String prefillKey(String actionId) => AgentPrefill.keyOf(actionId);

  /// Qadamda yoritiladigan narsa (sahifa shu kalit bilan "topildi/topilmadi" deydi); bo'sh — kutilmaydi.
  static String focusKeyOf(AgentUiStep s) {
    String v(String k) {
      final x = (s.params[k] ?? '').trim();
      return AgentPlace.validId(x) ? x : '';
    }

    return switch (s.pageId) {
      AgentScreens.files || AgentScreens.clientFolder || AgentScreens.file =>
        v('file').isNotEmpty
            ? v('file')
            : (v('folder').isEmpty
                  ? (v('client').isNotEmpty ? clientFolderKey(v('client')) : '')
                  : (v('client').isEmpty ? v('folder') : '')),
      AgentScreens.clients ||
      AgentScreens.orders ||
      AgentScreens.calendar ||
      AgentScreens.notifications ||
      AgentScreens.docRequests => v('focus'),
      AgentScreens.tasks ||
      AgentScreens.task => v('task').isNotEmpty ? v('task') : (taskFilters.contains(v('focus')) ? '' : v('focus')),
      AgentScreens.chats => v('room'),
      AgentScreens.cases => v('case'),
      _ => '',
    };
  }

  /// "Mijoz papkasi ochildi" kaliti (fayl ko'rsatilmagan, faqat mijoz).
  static String clientFolderKey(String clientId) => 'client:$clientId';
}
