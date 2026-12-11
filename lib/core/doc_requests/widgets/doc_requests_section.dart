import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/router/open_route.dart';
import 'package:tezkor_himoya_app/core/router/routes.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';
import 'package:tezkor_himoya_app/core/widgets/icon_badge.dart';
import 'package:tezkor_himoya_app/core/widgets/info_capsule.dart';
import 'package:tezkor_himoya_app/core/widgets/inline_action.dart';
import 'package:tezkor_himoya_app/core/widgets/skeleton.dart';
import 'package:tezkor_himoya_app/core/widgets/wide_button.dart';

import '../doc_request.dart';
import '../doc_request_opener.dart';
import '../doc_request_routes.dart';
import '../doc_requests_controller.dart';
import '../doc_requests_repository.dart';
import 'doc_request_card.dart';
import 'doc_request_sheet.dart';
import 'doc_requests_poller.dart';

/// Advokat buyurtma sahifasidagi "Mijozdan hujjatlar" kapsulasi (2026-11-21,
/// sahifaning boshqa kapsulalari uslubida; 2026-12-02 dan kirishda YOPIQ — egasi: "default ochilib qolyapti",
/// holati sarlavha ostidagi qatorda: "1 ta kutilmoqda"): shu mijozdan
/// so'ralgan hujjatlar (ko'pi bilan 3 ta, kutilayotganlari tepada) — har biri
/// ixcham qator: holat doirasi, nomi va bitta holat qatori ("Kutilmoqda ·
/// So'raldi: …" / "Yuborildi · …"; qadamlar faqat sahifadagi ish kartasida),
/// "Barchasi ›" (3 tadan ko'p bo'lsa — shu mijozning hamma so'rovlari) va
/// bitta och ko'k tugma "Hujjat so'rash" ([canRequest] — yopilmagan va javob
/// kutilmayotgan buyurtmada). Yuborilgan fayl — ixcham "Ko'rish" havolasi.
/// Hali so'ralmagan — bitta kulrang qator.
///
/// Yuklanmoqda — bitta skelet qator; xato — ixcham "Qayta urinish"; backend bu
/// imkoniyatni bermasa ("ishlamayapti") yoki mijoz id si yo'q — hech narsa
/// chizilmaydi (joy ham olmaydi). Kutilayotgan so'rov bo'lsa — har 15 s da
/// yangilanadi (sahifa ko'rinib turganda): mijoz yuborgani "Yuborildi" bo'ladi.
///
/// [gap] — ko'ringanda ostidagi joy (sahifa ro'yxatining oralig'i; yashiringanda
/// u ham yo'q).
class DocRequestsSection extends ConsumerStatefulWidget {
  const DocRequestsSection.seller({
    super.key,
    required this.clientUserId,
    required this.clientName,
    required this.canRequest,
    this.gap = 0,
  });

  final String clientUserId;
  final String clientName;
  final bool canRequest;
  final double gap;

  static const maxRows = 3;

  /// Kapsula ostidagi qisqa qiymat: "1 ta kutilmoqda · 2 ta yuborildi".
  static String summary(AppLocalizations l, List<DocRequest> items) {
    if (items.isEmpty) return l.docRequestsSectionNone;
    final waiting = items.where((r) => r.pending).length;
    final sent = items.where((r) => r.fulfilled).length;
    return [
      if (waiting > 0) l.docRequestsSummaryWaiting(waiting),
      if (sent > 0) l.docRequestsSummarySent(sent),
    ].join(' · ');
  }

  /// Bo'lim (yoki buyurtma sahifasidagi «Mijozdan hujjatlar» kartasi) ko'rinadimi: imkoniyat yoqiq, mijoz id si
  /// bor va backend uni "ishlamayapti" demagan (yuklanayotganda — ko'rinadi).
  static bool visibleFor(WidgetRef ref, String clientUserId) {
    final id = clientUserId.trim();
    if (id.isEmpty || !ref.watch(docRequestsEnabledProvider)) return false;
    return !(ref.watch(outgoingForClientProvider(id)).value?.unavailable ?? false);
  }

  /// [summary] — shu mijoz uchun (ro'yxat hali o'qilmagan bo'lsa — '').
  static String summaryFor(WidgetRef ref, AppLocalizations l, String clientUserId) {
    final list = ref.watch(outgoingForClientProvider(clientUserId.trim())).value;
    return list == null ? '' : summary(l, list.items);
  }

  @override
  ConsumerState<DocRequestsSection> createState() => _DocRequestsSectionState();
}

/// Buyurtma sahifasidagi «Mijozdan hujjatlar» kartasining ortidagi ish (2026-12-03): sahifa ochilganda ro'yxat
/// eskirgan bo'lsa yangilanadi va kutilayotgan so'rov bor ekan — har 15 s da (sahifa ko'rinib turganda; ustida
/// oyna ochiq bo'lsa ham). Ko'rinmaydigan bo'limda ([DocRequestsSection.visibleFor]) — faqat [child].
class DocRequestsWatch extends ConsumerStatefulWidget {
  const DocRequestsWatch({super.key, required this.clientUserId, required this.child});

  final String clientUserId;
  final Widget child;

  @override
  ConsumerState<DocRequestsWatch> createState() => _DocRequestsWatchState();
}

class _DocRequestsWatchState extends ConsumerState<DocRequestsWatch> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && DocRequestsSection.visibleFor(ref, widget.clientUserId)) {
        unawaited(ref.read(outgoingDocRequestsProvider.notifier).refreshIfStale(const Duration(seconds: 30)));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!DocRequestsSection.visibleFor(ref, widget.clientUserId)) return widget.child;
    final items = ref.watch(outgoingForClientProvider(widget.clientUserId.trim())).value?.items ?? const [];
    return DocRequestsPoller(
      active: items.any((r) => r.pending),
      onTick: () => unawaited(ref.read(outgoingDocRequestsProvider.notifier).refresh()),
      child: widget.child,
    );
  }
}

/// «Mijozdan hujjatlar» oynasining tarkibi (2026-12-03, egasi: "hujjat so'rash tugmasi u yerda turmasin — u amal,
/// amallar uchun boshqacharoq joy qilamiz"): shu mijozdan so'ralgan HAMMA hujjat (kutilayotganlari tepada) —
/// bo'limdagi ixcham qatorlar; "Hujjat so'rash" tugmasi yo'q. Hali so'ralmagan — o'rtada jonli glif va ikki qator
/// matn (qutisiz). Yuklanmoqda — skelet qator, xato — "Qayta urinish". O'zi kuzatadi: oyna ochiq turganda mijoz
/// hujjat yuborsa — qator "Yuborildi" bo'ladi.
class DocRequestsSheetBody extends ConsumerWidget {
  const DocRequestsSheetBody({super.key, required this.clientUserId, required this.clientName});

  final String clientUserId;
  final String clientName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = clientUserId.trim();
    final value = ref.watch(outgoingForClientProvider(id));
    final list = value.value;
    if (list == null && value.isLoading) return const _LoadingRow();
    if (list == null && value.hasError) {
      return _ErrorRow(
        text: errorText(context, value.error),
        onRetry: () => unawaited(ref.read(outgoingDocRequestsProvider.notifier).refresh(force: true)),
      );
    }
    final items = list?.items ?? const <DocRequest>[];
    if (items.isEmpty) return const _SheetEmpty();
    return _Rows(items: items, clientUserId: id, clientName: clientName, canRequest: false, all: true);
  }
}

class _SheetEmpty extends StatelessWidget {
  const _SheetEmpty();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          const IconBadge(icon: AppIcons.duoDocument, size: 64),
          const SizedBox(height: 12),
          Text(
            l.docRequestsSheetEmptyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            l.docRequestsSheetEmptyText,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _DocRequestsSectionState extends ConsumerState<DocRequestsSection> {
  @override
  void initState() {
    super.initState();
    // Sahifa ochilganda: ro'yxat sessiyada avvalroq o'qilgan bo'lsa — yangilanadi.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(docRequestsEnabledProvider)) {
        unawaited(ref.read(outgoingDocRequestsProvider.notifier).refreshIfStale(const Duration(seconds: 30)));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final clientUserId = widget.clientUserId;
    final clientName = widget.clientName;
    final canRequest = widget.canRequest;
    final gap = widget.gap;
    final summary = DocRequestsSection.summary;
    final id = clientUserId.trim();
    if (!ref.watch(docRequestsEnabledProvider) || id.isEmpty) return const SizedBox.shrink();
    final value = ref.watch(outgoingForClientProvider(id));
    final list = value.value;
    if (list != null && list.unavailable) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final items = list?.items ?? const <DocRequest>[];
    final Widget content;
    if (list == null && value.isLoading) {
      content = const _LoadingRow();
    } else if (list == null && value.hasError) {
      content = _ErrorRow(
        text: errorText(context, value.error),
        onRetry: () => unawaited(ref.read(outgoingDocRequestsProvider.notifier).refresh(force: true)),
      );
    } else {
      content = _Rows(items: items, clientUserId: id, clientName: clientName, canRequest: canRequest);
    }
    return Padding(
      padding: EdgeInsets.only(bottom: gap),
      child: DocRequestsPoller(
        active: items.any((r) => r.pending),
        onTick: () => unawaited(ref.read(outgoingDocRequestsProvider.notifier).refresh()),
        child: InfoCapsule(
          icon: AppIcons.upload,
          title: l.docRequestsSectionTitle,
          summary: list == null ? '' : summary(l, items),
          child: content,
        ),
      ),
    );
  }
}

class _Rows extends ConsumerStatefulWidget {
  const _Rows({
    required this.items,
    required this.clientUserId,
    required this.clientName,
    required this.canRequest,
    this.all = false,
  });

  final List<DocRequest> items;
  final String clientUserId;
  final String clientName;
  final bool canRequest;

  /// Hammasi ([DocRequestsSheetBody] — oyna suriladi), "Barchasi ›" havolasisiz.
  final bool all;

  @override
  ConsumerState<_Rows> createState() => _RowsState();
}

class _RowsState extends ConsumerState<_Rows> {
  String _opening = '';

  Future<void> _open(DocRequest r) async {
    if (_opening.isNotEmpty) return;
    setState(() => _opening = r.id);
    final msg = await DocRequestOpener.open(context, ref.read(docRequestsRepositoryProvider), r, seller: true);
    if (!mounted) return;
    setState(() => _opening = '');
    if (msg != null && msg.isNotEmpty) showSnack(context, msg);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final shown = widget.all ? widget.items : widget.items.take(DocRequestsSection.maxRows).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shown.isEmpty)
          Text(
            l.docRequestsSectionEmpty,
            style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
          ),
        for (var i = 0; i < shown.length; i++) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Divider(height: 1, color: cs.outlineVariant.withValues(alpha: 0.7)),
            ),
          DocRequestCard(
            request: shown[i],
            seller: true,
            compact: true,
            opening: _opening == shown[i].id,
            onOpen: () => _open(shown[i]),
          ),
        ],
        // Hammasi ko'rinmasa — shu mijozning barcha so'rovlari sahifasi (yo'li bo'lsa).
        if (!widget.all &&
            widget.items.length > DocRequestsSection.maxRows &&
            DocRequestRoutes.registered(context, Routes.sellerDocRequests)) ...[
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: InlineAction(
              label: l.docRequestsAll,
              onPressed: () => openRoute(context, Routes.sellerDocRequestsFor(client: widget.clientUserId)),
            ),
          ),
        ],
        if (widget.canRequest) ...[
          const SizedBox(height: 12),
          WideButton(
            label: l.docRequestsAsk,
            icon: AppIcons.documentAdd,
            kind: WideButtonKind.tonal,
            onPressed: () =>
                showDocRequestSheet(context, clientUserId: widget.clientUserId, clientName: widget.clientName),
          ),
        ],
      ],
    );
  }
}

class _LoadingRow extends StatelessWidget {
  const _LoadingRow();

  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Skeleton(width: 36, height: 36, radius: 10),
      SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Skeleton(width: 160, height: 14), SizedBox(height: 6), Skeleton(width: 96, height: 12)],
        ),
      ),
    ],
  );
}

class _ErrorRow extends StatelessWidget {
  const _ErrorRow({required this.text, required this.onRetry});

  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.35)),
        const SizedBox(height: 8),
        InlineAction(
          label: AppLocalizations.of(context).commonRetry,
          icon: AppIcons.refresh,
          chevron: false,
          onPressed: onRetry,
        ),
      ],
    );
  }
}
