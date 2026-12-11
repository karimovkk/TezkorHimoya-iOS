import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show GestureBinding;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/live_stt/dictation_text.dart';
import 'package:tezkor_himoya_app/core/live_stt/live_dictation.dart';
import 'package:tezkor_himoya_app/core/live_stt/live_stt_providers.dart';
import 'package:tezkor_himoya_app/core/live_stt/widgets/stt_variant_sheet.dart';
import 'package:tezkor_himoya_app/core/providers.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/voice_note/voice_note_file.dart';
import 'package:tezkor_himoya_app/core/voice_note/voice_note_platform.dart';
import 'package:tezkor_himoya_app/core/voice_note/voice_recorder.dart';
import 'package:tezkor_himoya_app/core/voice_note/widgets/voice_note_recorder_bar.dart';
import 'package:tezkor_himoya_app/core/voice_note/widgets/voice_permission_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';

import 'chat_dictation_strip.dart';
import 'chat_voice_hold.dart';

/// Yozish qatori: fayl biriktirish, yumaloq matn maydoni va dumaloq tugma —
/// matn yoki fayl bo'lsa "Yuborish", bo'sh bo'lsa (va [onVoiceNote] berilsa)
/// "Ovozli xabar yozish" (mikrofon). Mikrofon bosilganda qator o'rnida yozish
/// paneli ([VoiceNoteRecorderBar]) chiqadi: to'lqin, vaqt, pauza/davom,
/// 10 daqiqa chegarasi, eshitib ko'rish, "Yuborish" va "O'chirish".
///
/// Qo'ng'iroq paytida yozilmaydi (qisqa xabar); mikrofon ruxsati rad etilgan
/// bo'lsa — "Sozlamalarni ochish" oynasi.
///
/// Telegram'dagidek (2026-11-26): mikrofonni BOSIB TURISH — darhol yoziladi, katta ko'k doira
/// va qulf chiqadi ([ChatVoiceHoldOverlay]); chapga surilsa — bekor, tepaga — qulflanadi (panel,
/// qo'lni qo'yib gapirish mumkin), qo'yib yuborilsa — yuboriladi. Qisqa bosish — avvalgidek panel.
///
/// Gapirib yozish (kd3.md, 2026-12-07 egasi: "bitta mikrofon"; faqat ochiq hisobda — [liveSttAvailableProvider]):
/// o'sha mikrofonni BOSIB TURISH — gapirilgan so'zlar maydonda jonli paydo bo'ladi (o'zgarishi mumkin bo'lgan qismi
/// kulrang), qo'yib yuborilsa — yakuniy matn qoladi va TAHRIRLASH mumkin (o'zi yuborilmaydi); chapga surish — bekor,
/// tepaga — qo'l bilan ushlamasdan davom etadi («×» bekor, «✓» tayyor, til yorlig'i bosiladi). QISQA bosish — avvalgidek
/// ovozli xabar paneli. Yozish qatori ustida — til, vaqt va surish yo'riqnomasi yoki to'lqin ([ChatDictationStrip]).
class ChatComposer extends ConsumerStatefulWidget {
  const ChatComposer({
    super.key,
    required this.controller,
    required this.hint,
    required this.hasFiles,
    required this.onAttach,
    required this.onSend,
    this.onVoiceNote,
    this.dictation = true,
  });

  final TextEditingController controller;
  final String hint;

  /// Fayl tanlangan bo'lsa, bo'sh matn bilan ham yuborsa bo'ladi.
  final bool hasFiles;
  final VoidCallback onAttach;
  final VoidCallback onSend;

  /// Tayyor ovozli xabar (fayl endi chaqiruvchiniki). null — mikrofon yo'q.
  final ValueChanged<VoiceNoteFile>? onVoiceNote;

  /// Gapirib yozish tugmasi (hisobda ochiq bo'lsa). [controller] [DraftTextController] bo'lsa — jonli qism kulrang.
  final bool dictation;

  @override
  ConsumerState<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends ConsumerState<ChatComposer> with WidgetsBindingObserver {
  TextEditingController get controller => widget.controller;
  String get hint => widget.hint;
  bool get hasFiles => widget.hasFiles;
  VoidCallback get onAttach => widget.onAttach;
  VoidCallback get onSend => widget.onSend;
  ValueChanged<VoiceNoteFile>? get onVoiceNote => widget.onVoiceNote;

  final _micKey = GlobalKey();
  int? _pointer;
  bool _routed = false;
  final _hold = ValueNotifier<VoiceHold?>(null);
  OverlayEntry? _overlay;
  Timer? _holdTimer;
  Offset? _downAt;

  /// Barmoq hali bosib turibdi (hold boshlanishi kutilmoqda yoki davom etmoqda).
  bool _pressing = false;

  /// Bosib turib boshlangan yozuv (qisqa bosish emas).
  bool _holding = false;

  // ── Gapirib yozish (kd3) ───────────────────────────────────────────

  /// null — bu qurilmada yoki testda gapirib yozish yo'q (yozish qatori avvalgidek).
  LiveDictation? _dictation;
  ProviderSubscription<DictationState>? _dictSub;
  final _dictHold = ValueNotifier<VoiceHold?>(null);
  final _dictLevel = ValueNotifier<double>(0);
  final _fieldScroll = ScrollController();
  OverlayEntry? _dictOverlay;
  bool _dictRouted = false;
  bool _dictHolding = false;

  /// Shu maydon boshlagan seans: boshqa ekrandagi yozish qatorining seansi bu maydonga yozilmaydi.
  int _dictSession = -1;

  /// Keyingi boshlangan seans shu maydonniki (tugma bosildi yoki til almashtirildi).
  bool _adoptNext = false;

  /// Seans boshidagi maydon va aytilgan matn qo'yiladigan joy.
  DictationSplice? _splice;

  @override
  void initState() {
    super.initState();
    if (!widget.dictation || !ref.read(liveSttEnabledProvider)) return;
    WidgetsBinding.instance.addObserver(this);
    _dictation = ref.read(liveDictationProvider.notifier);
    _dictSub = ref.listenManual(liveDictationProvider, _onDictation);
    // Oldingi tekshiruv internet yo'qligida tugagan bo'lsa — qaytadan.
    ref.read(liveSttPrefsProvider.notifier).retry();
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    if (_routed) GestureBinding.instance.pointerRouter.removeGlobalRoute(_route);
    _removeOverlay();
    _hold.dispose();
    if (_dictRouted) GestureBinding.instance.pointerRouter.removeGlobalRoute(_dictRoute);
    _dictOverlay?.remove();
    _dictOverlay = null;
    _dictSub?.close();
    final d = _dictation;
    if (d != null) {
      WidgetsBinding.instance.removeObserver(this);
      // Sahifadan chiqildi — shu maydon boshlagan seans yopiladi (daraxt yopilayotganda emas, keyingi mikrovazifada).
      final session = _dictSession;
      scheduleMicrotask(() => d.cancelSession(session));
    }
    _dictHold.dispose();
    _dictLevel.dispose();
    _fieldScroll.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_dictation == null) return;
    // Ustida boshqa sahifa ochildi (sarlavha, havola, bildirishnoma): mikrofon ko'rinmayotgan maydonga yozib
    // qolmaydi — shu paytgacha aytilgani yakunlanadi. Pastki oyna (til tanlash) sahifani yopmaydi.
    if (!TickerMode.valuesOf(context).enabled && _splice != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _splice == null || _onStage) return;
        _endDictHold();
        _dictation?.finish();
      });
    }
  }

  /// Maydon ko'rinib turibdi (ustida boshqa sahifa yo'q).
  bool get _onStage => TickerMode.getValuesNotifier(context).value.enabled;

  /// Gapirib yozish shu hisobda ochiq: mikrofonni bosib turish matn yozadi.
  bool get _dictOpen => _dictation != null && ref.read(liveSttAvailableProvider) != null;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Ilova fonga ketdi — shu paytgacha aytilgani yakunlanadi (mikrofon fonda ishlamaydi).
    if ((state == AppLifecycleState.paused || state == AppLifecycleState.hidden) && _splice != null) {
      _endDictHold();
      _dictation?.finish();
    }
  }

  void _removeOverlay() {
    _overlay?.remove();
    _overlay = null;
  }

  // ── Bosib turib yozish ─────────────────────────────────────────────

  void _onDown(PointerDownEvent e) {
    _pointer = e.pointer;
    _downAt = e.position;
    _pressing = true;
    _holdTimer?.cancel();
    // Qisqa bosishdan ajratish uchun biroz kutiladi.
    _holdTimer = Timer(const Duration(milliseconds: 220), _beginHold);
  }

  Future<void> _beginHold() async {
    if (!_pressing || !mounted) return;
    // Gapirib yozish ochiq — bosib turish matn yozadi (kd3); ovozli xabar — qisqa bosishda (panel).
    if (_dictOpen) return _beginDictHold();
    _holding = true;
    FocusScope.of(context).unfocus();
    final box = _micKey.currentContext?.findRenderObject() as RenderBox?;
    final result = await ref.read(voiceRecorderProvider.notifier).start();
    if (!mounted) return;
    if (result != VoiceStartResult.started) {
      _holding = false;
      _showStartProblem(result);
      return;
    }
    unawaited(HapticFeedback.mediumImpact());
    if (!_pressing) {
      // Ruxsat oynasi turganda barmoq ko'tarildi — yozuv qulflangan paneldek davom etadi.
      _holding = false;
      return;
    }
    _hold.value = const VoiceHold();
    // Barmoq umumiy kuzatiladi: yozish qatori almashganda mikrofon tugmasi daraxtdan chiqadi.
    final id = _pointer;
    if (id != null) {
      GestureBinding.instance.pointerRouter.addGlobalRoute(_route);
      _routed = true;
    }
    if (box != null && box.attached) {
      final rect = box.localToGlobal(Offset.zero) & box.size;
      _overlay = OverlayEntry(
        builder: (_) => ChatVoiceHoldOverlay(anchor: rect, hold: _hold),
      );
      Overlay.of(context, rootOverlay: true).insert(_overlay!);
    }
    setState(() {});
  }

  void _route(PointerEvent e) {
    if (e.pointer != _pointer) return;
    if (e is PointerMoveEvent) {
      _onMove(e);
    } else if (e is PointerUpEvent || e is PointerCancelEvent) {
      unawaited(_release(e));
    }
  }

  void _onMove(PointerMoveEvent e) {
    final h = _hold.value;
    final start = _downAt;
    if (!_holding || h == null || start == null) return;
    final d = e.position - start;
    final next = VoiceHold(dx: math.min(0, d.dx), dy: math.min(0, d.dy));
    _hold.value = next;
    if (next.cancelProgress >= 1) {
      // Chapga surildi — bekor.
      unawaited(HapticFeedback.heavyImpact());
      _endHold();
      unawaited(ref.read(voiceRecorderProvider.notifier).discard());
    } else if (next.lockProgress >= 1) {
      // Tepaga surildi — qulf: yozish davom etadi, qator o'rnida panel (pauza, eshitish, yuborish).
      unawaited(HapticFeedback.mediumImpact());
      _endHold();
    }
  }

  void _onUp(PointerEvent e) {
    _pressing = false;
    final timer = _holdTimer;
    _holdTimer = null;
    if (timer != null && timer.isActive) {
      // Qisqa bosish — avvalgidek panel bilan yozish.
      timer.cancel();
      unawaited(_startVoice());
    }
    // Bosib turishning qo'yib yuborilishi — umumiy kuzatuvda ([_route]).
  }

  Future<void> _release(PointerEvent e) async {
    _pressing = false;
    if (!_holding) return;
    final cancelled = e is PointerCancelEvent;
    _endHold();
    final rec = ref.read(voiceRecorderProvider.notifier);
    if (cancelled) {
      await rec.discard();
      return;
    }
    // Qo'yib yuborildi — yuboriladi (juda qisqa bo'lsa — tashlanadi va yo'riqnoma).
    final note = await rec.finish();
    if (!mounted) return;
    if (note == null) {
      showSnack(context, AppLocalizations.of(context).chatVoiceHoldHint);
      return;
    }
    onVoiceNote?.call(note);
  }

  void _endHold() {
    if (_routed) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_route);
      _routed = false;
    }
    _holding = false;
    _hold.value = null;
    _removeOverlay();
    if (mounted) setState(() {});
  }

  void _showStartProblem(VoiceStartResult result) {
    final l = AppLocalizations.of(context);
    switch (result) {
      case VoiceStartResult.denied:
        unawaited(showMicDeniedSheet(context, openSettings: ref.read(voiceNotePlatformProvider).openSettings));
      case VoiceStartResult.inCall:
        showSnack(context, l.voiceNoteInCall);
      case VoiceStartResult.failed:
        showSnack(context, l.voiceNoteFailed);
      case VoiceStartResult.started:
        break;
    }
  }

  Future<void> _startVoice() async {
    final l = AppLocalizations.of(context);
    FocusScope.of(context).unfocus();
    final result = await ref.read(voiceRecorderProvider.notifier).start();
    if (!mounted) return;
    switch (result) {
      case VoiceStartResult.started:
        unawaited(HapticFeedback.mediumImpact());
      case VoiceStartResult.denied:
        await showMicDeniedSheet(context, openSettings: ref.read(voiceNotePlatformProvider).openSettings);
      case VoiceStartResult.inCall:
        showSnack(context, l.voiceNoteInCall);
      case VoiceStartResult.failed:
        showSnack(context, l.voiceNoteFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final voice = onVoiceNote;
    final recording = voice != null && ref.watch(voiceRecorderProvider.select((s) => s.active));
    final motion = motionDurationOf(context, const Duration(milliseconds: 220));
    final dictOn = _dictation != null;
    final stt = dictOn ? ref.watch(liveSttAvailableProvider) : null;
    final dict = dictOn ? ref.watch(liveDictationProvider.select((s) => (s.session, s.phase, s.locked))) : null;
    final dictating = dict != null && dict.$1 == _dictSession && dict.$2 != DictationPhase.idle;
    // Bosib turilganda — Telegram'dagi qator (barmoq umumiy kuzatiladi — [_route]).
    final child = _holding && _hold.value != null
        ? KeyedSubtree(
            key: const ValueKey('voice-hold'),
            child: ChatVoiceHoldStrip(hold: _hold),
          )
        : recording
        ? VoiceNoteRecorderBar(key: const ValueKey('voice-bar'), onSend: voice)
        : KeyedSubtree(
            key: const ValueKey('text-row'),
            // Gapirib yozish bor qurilmada qator doim ustun ichida: tepada qator paydo bo'lganda matn maydoni qayta
            // yaratilmaydi (kalit bilan).
            child: dictOn
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (dictating)
                        ChatDictationStrip(
                          key: const ValueKey('dictation-strip'),
                          hold: _dictHold,
                          onLanguage: dict.$3 && dict.$2 != DictationPhase.finishing ? _pickLanguage : null,
                        ),
                      KeyedSubtree(
                        key: const ValueKey('composer-row'),
                        child: _textRow(context, dictOpen: stt != null, dictation: dictating ? dict : null),
                      ),
                    ],
                  )
                : _textRow(context),
          );
    // "Harakatni kamaytirish"da AnimatedSize ishlatilmaydi (nol muddatda o'zini qayta "iflos" qiladi).
    if (motion == Duration.zero) return child;
    return AnimatedSize(
      duration: motion,
      curve: Curves.easeOutCubic,
      alignment: Alignment.bottomCenter,
      child: AnimatedSwitcher(duration: motion, child: child),
    );
  }

  /// [dictOpen] — gapirib yozish ochiq (mikrofonni bosib turish matn yozadi); [dictation] — shu maydon seansi ketmoqda:
  /// chapda «×», o'ngda bosib turilganda — mikrofon (ustida doira), qo'l bilan ushlanmaganda — «✓», yakuniy matn
  /// kutilayotganda — aylana; maydon faqat ko'rsatadi.
  Widget _textRow(BuildContext context, {bool dictOpen = false, (int, DictationPhase, bool)? dictation}) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final pill = OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none);
    final motion = motionDurationOf(context, const Duration(milliseconds: 220));
    final fill = dark ? cs.surfaceContainerHigh : cs.surfaceContainer;
    final dictating = dictation != null;
    // Bosib turilmoqda: o'ngdagi katta doira maydon chetini yopadi — matn undan oldin o'raladi.
    final underCircle = dictating && !dictation.$3 && dictation.$2 != DictationPhase.finishing;
    final style = theme.textTheme.bodyLarge?.copyWith(fontSize: 15.5);
    final Widget field;
    if (_dictation == null) {
      field = TextField(
        controller: controller,
        minLines: 1,
        maxLines: 5,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        style: style,
        decoration: InputDecoration(
          hintText: hint,
          // Katta matnda yo'riqnoma "…" bilan kesilmaydi — ikkinchi qatorga o'tadi.
          hintMaxLines: 2,
          isDense: true,
          filled: true,
          fillColor: fill,
          border: pill,
          enabledBorder: pill,
          focusedBorder: pill,
          disabledBorder: pill,
          // Bosish maydoni kamida 48 pt (bir qatorda: 12,5 + 23 + 12,5).
          contentPadding: const EdgeInsets.fromLTRB(16, 12.5, 16, 12.5),
        ),
      );
    } else {
      // Gapirib yozish bor qurilmada: o'sha yumaloq maydon, matn bo'lsa (o'ngda «Yuborish») ichida o'ngda kichik
      // mikrofon — davom ettirib gapirish. Maydon doim shu qatorning birinchi bolasi (kalit bilan): mikrofon paydo
      // bo'lganda ham, seans boshlanib-tugaganda ham qayta yaratilmaydi — klaviatura va kursor joyida qoladi.
      field = ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          final fieldMic = dictOpen && !dictating && !_mainMicFor(value);
          return DecoratedBox(
            decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(22)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('chat-field'),
                    controller: controller,
                    scrollController: _fieldScroll,
                    readOnly: dictating,
                    minLines: 1,
                    maxLines: 5,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    style: style,
                    decoration: InputDecoration(
                      // Seans paytida faqat ko'rsatadi, yo'riqnoma — "Gapiring…".
                      hintText: dictating ? l.liveSttListening : hint,
                      hintMaxLines: 2,
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      contentPadding: EdgeInsets.fromLTRB(16, 12.5, fieldMic ? 2 : (underCircle ? 38 : 16), 12.5),
                    ),
                  ),
                ),
                if (fieldMic) Padding(padding: const EdgeInsets.only(right: 2, bottom: 2), child: _dictButton(context)),
              ],
            ),
          );
        },
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 8, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Chapdagi joy doim bitta (kalit bilan): «×» va «📎» almashganda keyingi bolalar — matn maydoni ham —
          // o'z joyida yangilanadi, qayta yaratilmaydi.
          KeyedSubtree(
            key: const ValueKey('composer-lead'),
            child: dictating
                ? IconButton(
                    key: const ValueKey('dictation-cancel'),
                    tooltip: l.liveSttCancel,
                    onPressed: () => _dictation?.cancel(),
                    style: IconButton.styleFrom(foregroundColor: cs.onSurfaceVariant),
                    icon: const Icon(AppIcons.close, size: 23),
                  )
                : IconButton(
                    tooltip: l.chatAttach,
                    onPressed: onAttach,
                    style: IconButton.styleFrom(foregroundColor: cs.onSurfaceVariant),
                    icon: const Icon(AppIcons.attach, size: 23),
                  ),
          ),
          Expanded(child: field),
          const SizedBox(width: 6),
          if (dictating)
            dictation.$2 == DictationPhase.finishing || dictation.$3
                ? _dictDone(context, finishing: dictation.$2 == DictationPhase.finishing)
                // Bosib turilmoqda — mikrofon joyida (ustida doira; barmoq umumiy kuzatiladi).
                : _micButton(context, dictOpen: true)
          else
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                final on = value.text.trim().isNotEmpty || hasFiles;
                final mic = _mainMicFor(value);
                // Almashganda yangi tugma "otilib" chiqadi; eskisi darhol yo'qoladi — bir
                // joyda ikki tugma ustma-ust turmaydi (bosish doim ko'rinib turganiga tushadi).
                return TweenAnimationBuilder<double>(
                  key: ValueKey(mic),
                  tween: Tween(begin: motion == Duration.zero ? 1.0 : 0.6, end: 1),
                  duration: motion,
                  curve: Curves.easeOutBack,
                  builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                  child: mic
                      ? _micButton(context, dictOpen: dictOpen)
                      : AnimatedScale(
                          key: const ValueKey('chat-send'),
                          scale: on ? 1 : 0.88,
                          duration: motion,
                          curve: on ? Curves.easeOutBack : Curves.easeOut,
                          child: IconButton.filled(
                            tooltip: l.chatSend,
                            onPressed: on ? onSend : null,
                            style: IconButton.styleFrom(
                              // Tema hamma IconButton belgisini `onSurface` qiladi — to'ldirilganida oq.
                              backgroundColor: cs.primary,
                              foregroundColor: cs.onPrimary,
                              disabledBackgroundColor: dark ? cs.surfaceContainerHighest : cs.surfaceContainerHigh,
                              disabledForegroundColor: cs.onSurfaceVariant.withValues(alpha: 0.7),
                              fixedSize: const Size(44, 44),
                              minimumSize: const Size(44, 44),
                            ),
                            icon: const Icon(AppIcons.sendFill, size: 20),
                          ),
                        ),
                );
              },
            ),
        ],
      ),
    );
  }

  /// Mikrofon: qisqa bosish — yozish paneli; bosib turish — Telegram'dagidek yozish.
  /// Bosish [Listener] da eshitiladi (tugma o'zi bosishni olmaydi), barmoq siljishi ham shu yerda.
  ///
  /// [dictOpen] — gapirib yozish ochiq: bosib turish matn yozadi (ekran o'quvchida — alohida amal «Gapirib yozish»).
  /// Telefonda maslahat (tooltip) yo'q: bosib turilganda doira ustida chiqib qolmasin; u gapirib yozish ochilib-
  /// yopilganda ham almashmaydi — barmoq tugmada turganda tugma ichi qayta qurilmasin.
  Widget _micButton(BuildContext context, {bool dictOpen = false}) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return Listener(
      key: _micKey,
      onPointerDown: _onDown,
      onPointerUp: _onUp,
      onPointerCancel: _onUp,
      child: Semantics(
        button: true,
        label: l.voiceNoteRecord,
        onTap: () => unawaited(_startVoice()),
        customSemanticsActions: dictOpen
            ? {CustomSemanticsAction(label: l.liveSttDictate): () => unawaited(_startDictation(locked: true))}
            : null,
        child: ExcludeSemantics(
          child: IconButton.filled(
            key: const ValueKey('chat-mic'),
            tooltip: _dictation == null ? l.voiceNoteRecord : null,
            // Bosish [Listener] da — tugma faqat ko'rinish va ripple uchun.
            onPressed: () {},
            style: IconButton.styleFrom(
              backgroundColor: dark ? cs.primaryContainer : cs.primary.withValues(alpha: 0.1),
              foregroundColor: dark ? cs.onPrimaryContainer : cs.primary,
              fixedSize: const Size(44, 44),
              minimumSize: const Size(44, 44),
            ),
            icon: const Icon(AppIcons.micFill, size: 21),
          ),
        ),
      ),
    );
  }

  // ── Gapirib yozish (kd3) ───────────────────────────────────────────

  /// O'ngda (yuborish o'rnida) mikrofon: matn va fayl yo'q, ovozli xabar bor.
  bool _mainMicFor(TextEditingValue value) => value.text.trim().isEmpty && !hasFiles && onVoiceNote != null;

  /// Maydon ichidagi kichik mikrofon (o'ngda «Yuborish» turganda): bosilsa — qo'l bilan ushlamasdan gapirib yozish,
  /// aytilgani kursor turgan joyga qo'shiladi; tugatish — «✓».
  Widget _dictButton(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    return IconButton(
      key: const ValueKey('chat-dictate'),
      tooltip: l.liveSttDictate,
      onPressed: () => unawaited(_startDictation(locked: true)),
      style: IconButton.styleFrom(
        foregroundColor: cs.onSurfaceVariant,
        fixedSize: const Size(44, 44),
        minimumSize: const Size(44, 44),
      ),
      icon: const Icon(AppIcons.mic, size: 22),
    );
  }

  /// «✓» — gapirib yozishni tugatish; yakuniy matn kutilayotganda — aylana.
  Widget _dictDone(BuildContext context, {required bool finishing}) {
    final l = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    if (finishing) {
      // «✓» bilan bir xil joy (44 pt tugma + bosish maydoni 48 pt) — maydon eni sakramaydi.
      return SizedBox.square(
        key: const ValueKey('dictation-finishing'),
        dimension: 48,
        child: Center(
          child: SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator.adaptive(strokeWidth: 2.4, valueColor: AlwaysStoppedAnimation(cs.primary)),
          ),
        ),
      );
    }
    return IconButton.filled(
      key: const ValueKey('dictation-done'),
      tooltip: l.liveSttDone,
      onPressed: () => _dictation?.finish(),
      style: IconButton.styleFrom(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        fixedSize: const Size(44, 44),
        minimumSize: const Size(44, 44),
      ),
      icon: const Icon(AppIcons.check, size: 22),
    );
  }

  /// Til yorlig'i bosildi: tanlansa — shu paytgacha aytilgani yakunlanadi va yangi tilda davom etadi.
  Future<void> _pickLanguage() async {
    final v = await showSttVariantSheet(context, ref);
    final d = _dictation;
    if (v == null || d == null || !mounted || _splice == null) return;
    final s = ref.read(liveDictationProvider);
    if (s.variant == v) return;
    // Mikrofon hali ochilmagan — shu seans yangi tilda boshlanadi (qayta boshlanmaydi, kutiladigan seans yo'q).
    if (s.phase != DictationPhase.starting) _adoptNext = true;
    d.switchVariant(v);
  }

  Future<bool> _startDictation({required bool locked}) async {
    final d = _dictation;
    final stt = ref.read(liveSttAvailableProvider);
    if (d == null || stt == null || _splice != null) return false;
    FocusScope.of(context).unfocus();
    _adoptNext = true;
    final lang = AppLanguage.fromLocale(Localizations.localeOf(context));
    final ok = await d.start(stt.effective(lang), locked: locked);
    _adoptNext = false;
    return ok;
  }

  /// Mikrofon bosib turildi (gapirib yozish ochiq): seans boshlanadi, barmoq ostida doira va qulf.
  Future<void> _beginDictHold() async {
    _dictHolding = true;
    final ok = await _startDictation(locked: false);
    if (!mounted) return;
    if (!ok) {
      _dictHolding = false;
      return;
    }
    unawaited(HapticFeedback.mediumImpact());
    if (!_pressing) {
      // Ruxsat oynasi turganda barmoq ko'tarildi — qo'l bilan ushlamasdan davom etadi.
      _dictHolding = false;
      _dictation?.lock();
      return;
    }
    _dictHold.value = const VoiceHold();
    if (_pointer != null) {
      // Barmoq umumiy kuzatiladi: qator seans holatiga o'tganda tugma qayta quriladi.
      GestureBinding.instance.pointerRouter.addGlobalRoute(_dictRoute);
      _dictRouted = true;
    }
    final at = _downAt;
    if (at != null) {
      // Doira barmoq ostida (klaviatura yopilib, yozish qatori pastga tushsa ham).
      _dictOverlay = OverlayEntry(
        builder: (_) => ChatVoiceHoldOverlay(
          anchor: Rect.fromCenter(center: at, width: 44, height: 44),
          hold: _dictHold,
          level: _dictLevel,
        ),
      );
      Overlay.of(context, rootOverlay: true).insert(_dictOverlay!);
    }
    setState(() {});
  }

  void _dictRoute(PointerEvent e) {
    if (e.pointer != _pointer) return;
    if (e is PointerMoveEvent) {
      _onDictMove(e);
    } else if (e is PointerUpEvent || e is PointerCancelEvent) {
      _dictRelease(e);
    }
  }

  void _onDictMove(PointerMoveEvent e) {
    final start = _downAt;
    if (!_dictHolding || _dictHold.value == null || start == null) return;
    final d = e.position - start;
    final next = VoiceHold(dx: math.min(0, d.dx), dy: math.min(0, d.dy));
    _dictHold.value = next;
    if (next.cancelProgress >= 1) {
      // Chapga surildi — bekor.
      unawaited(HapticFeedback.heavyImpact());
      _endDictHold();
      _dictation?.cancel();
    } else if (next.lockProgress >= 1) {
      // Tepaga surildi — qo'l bilan ushlamasdan davom etadi.
      unawaited(HapticFeedback.mediumImpact());
      _endDictHold();
      _dictation?.lock();
    }
  }

  void _dictRelease(PointerEvent e) {
    _pressing = false;
    if (!_dictHolding) return;
    final cancelled = e is PointerCancelEvent;
    _endDictHold();
    if (cancelled) {
      _dictation?.cancel();
    } else {
      _dictation?.finish();
    }
  }

  void _endDictHold() {
    if (_dictRouted) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_dictRoute);
      _dictRouted = false;
    }
    _dictHolding = false;
    _dictHold.value = null;
    _dictOverlay?.remove();
    _dictOverlay = null;
    if (mounted) setState(() {});
  }

  /// Seans holati: jonli matn maydonga, yakunda — yakuniy matn (yoki avvalgi holat) va qisqa xabar.
  void _onDictation(DictationState? prev, DictationState next) {
    if (!mounted) return;
    if (_adoptNext && next.active && next.session != _dictSession) {
      _adoptNext = false;
      _dictSession = next.session;
      _splice = DictationSplice.of(controller.value);
    }
    if (next.session != _dictSession) {
      // Seansimiz yakunsiz yo'qoldi (hisob almashdi): aytilgani maydonda qoladi, maydon odatdagi holiga qaytadi.
      final splice = _splice;
      if (splice != null && prev != null && prev.session == _dictSession) {
        _splice = null;
        final text = prev.text;
        scheduleMicrotask(() {
          if (!mounted) return;
          _endDictHold();
          _setField(splice.apply(text, stable: text).$1, null);
        });
      }
      return;
    }
    if (next.active) {
      if (prev == null || prev.session != next.session || prev.text != next.text || prev.stable != next.stable) {
        _applyDraft(next.text, next.stable);
      }
      _dictLevel.value = next.levels.isEmpty ? 0 : next.levels.last;
    }
    if (prev != null && prev.ends != next.ends && next.end != null) _onDictationEnd(next);
  }

  void _applyDraft(String text, String stable) {
    final splice = _splice;
    if (splice == null) return;
    final (value, pending) = splice.apply(text, stable: stable);
    _setField(value, pending);
    // Uzun matn: maydon oxiri (jonli qism) ko'rinib tursin.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _fieldScroll.hasClients) _fieldScroll.jumpTo(_fieldScroll.position.maxScrollExtent);
    });
  }

  void _setField(TextEditingValue value, TextRange? pending) {
    final c = controller;
    if (c is DraftTextController) {
      c.setDraft(value, pending);
    } else {
      c.value = value;
    }
  }

  void _onDictationEnd(DictationState s) {
    final end = s.end!;
    final splice = _splice;
    _splice = null;
    _endDictHold();
    if (splice != null) {
      final (value, _) = end.dropsText ? (splice.base, null) : splice.apply(s.text, stable: s.text);
      _setField(value, null);
    }
    final restart =
        end.kind == DictationEndKind.done || end.kind == DictationEndKind.empty || end.kind == DictationEndKind.short;
    // Til almashtirildi — yangi seans o'zi boshlanadi, xabar yo'q.
    if (_adoptNext && restart) return;
    _adoptNext = false;
    // Ustida boshqa sahifa — matn maydonda, xabar boshqa sahifada chiqmaydi.
    if (!_onStage) return;
    final l = AppLocalizations.of(context);
    switch (end.kind) {
      case DictationEndKind.done:
        unawaited(HapticFeedback.lightImpact());
        if (end.maxDuration) {
          showSnack(context, l.liveSttMaxDuration(math.max(1, ((end.maxSeconds ?? 300) / 60).round())));
        } else if (!end.complete) {
          showSnack(context, l.liveSttIncomplete);
        }
      case DictationEndKind.empty:
        showSnack(context, l.liveSttEmpty);
      case DictationEndKind.short:
        showSnack(context, l.liveSttShort);
      case DictationEndKind.cancelled || DictationEndKind.unavailable:
        break;
      case DictationEndKind.offline:
        showSnack(context, l.commonOffline);
      case DictationEndKind.lost:
        showSnack(context, l.liveSttLost);
      case DictationEndKind.busy:
        showSnack(context, l.liveSttBusy);
      case DictationEndKind.rateLimited:
        final wait = end.retryAfter ?? 60;
        showSnack(
          context,
          wait < 60 ? l.liveSttRateSeconds(math.max(1, wait)) : l.liveSttRateMinutes((wait / 60).ceil()),
        );
      case DictationEndKind.duplicate:
        showSnack(context, l.liveSttDuplicate);
      case DictationEndKind.micDenied:
        unawaited(
          showMicDeniedSheet(
            context,
            openSettings: ref.read(voiceNotePlatformProvider).openSettings,
            text: l.liveSttMicDenied,
          ),
        );
      case DictationEndKind.inCall:
        showSnack(context, l.liveSttInCall);
      case DictationEndKind.micBusy:
        showSnack(context, l.liveSttMicBusy);
      case DictationEndKind.micFailed:
        showSnack(context, l.voiceNoteFailed);
      case DictationEndKind.failed:
        showSnack(context, l.liveSttFailed);
    }
  }
}
