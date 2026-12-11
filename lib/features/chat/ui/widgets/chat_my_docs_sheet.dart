import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/my_docs/my_docs.dart';
import 'package:tezkor_himoya_app/core/scanner/local_scans.dart';
import 'package:tezkor_himoya_app/core/scanner/saved_scan.dart';
import 'package:tezkor_himoya_app/core/scanner/scans_store.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/date_format.dart';
import 'package:tezkor_himoya_app/core/widgets/action_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/dialogs.dart';

import '../../logic/picked_chat_file.dart';

/// 📎 → «Hujjatlarim» (2026-11-28, egasi: "ichida Tezkor Himoyadagi hujjatlari bo'lsin"): telefondagi skanerlar va
/// ilovadagi hujjatlar — advokat/yurist «Fayllarim», mijoz tayyor yuridik hujjatlari ([MyDocsRepository]). Bittasi
/// bosilsa — (server fayli bo'lsa, yuklanib) xabar maydoniga qo'shiladi ([PickedChatFile]); yuborish — o'sha yerdan.
Future<PickedChatFile?> showChatMyDocsSheet(BuildContext context) =>
    showActionSheet<PickedChatFile>(context, padBottom: false, builder: (_) => const ChatMyDocsSheet());

class ChatMyDocsSheet extends ConsumerStatefulWidget {
  const ChatMyDocsSheet({super.key});

  @override
  ConsumerState<ChatMyDocsSheet> createState() => _ChatMyDocsSheetState();
}

class _ChatMyDocsSheetState extends ConsumerState<ChatMyDocsSheet> {
  late final bool _seller = ref.read(sessionProvider).isSeller;
  late Future<List<MyDoc>> _remote = _load();

  /// Olinayotgan hujjat (id) — qatorda aylana, boshqalari bosilmaydi.
  String? _fetching;

  Future<List<MyDoc>> _load() {
    final repo = ref.read(myDocsRepositoryProvider);
    return _seller ? repo.workspace() : repo.legal();
  }

  Future<void> _pickScan(SavedScan s) async {
    if (_fetching != null) return;
    final l = AppLocalizations.of(context);
    final userId = ref.read(sessionProvider).user?.id ?? '';
    setState(() => _fetching = 'scan-${s.id}');
    try {
      final pdf = await ref.read(scansStoreProvider).pdfOf(userId, s.id);
      if (!mounted) return;
      if (pdf == null) {
        setState(() => _fetching = null);
        showSnack(context, l.chatMyDocsFetchError);
        return;
      }
      final name = s.name.toLowerCase().endsWith('.pdf') ? s.name : '${s.name}.pdf';
      // Asl skan — telefonda qoladi (vaqtinchalik emas, yuborilgach o'chirilmaydi).
      Navigator.of(context).pop(PickedChatFile(path: pdf.path, name: name, size: s.bytes));
    } catch (_) {
      if (!mounted) return;
      setState(() => _fetching = null);
      showSnack(context, l.chatMyDocsFetchError);
    }
  }

  Future<void> _pickRemote(MyDoc d) async {
    if (_fetching != null) return;
    final l = AppLocalizations.of(context);
    setState(() => _fetching = d.id);
    try {
      final file = await ref.read(myDocsRepositoryProvider).fetch(d);
      if (!mounted) return;
      final name = file.uri.pathSegments.isEmpty ? d.name : file.uri.pathSegments.last;
      Navigator.of(context).pop(PickedChatFile(path: file.path, name: name, size: await file.length(), temp: true));
    } catch (_) {
      if (!mounted) return;
      setState(() => _fetching = null);
      showSnack(context, l.chatMyDocsFetchError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final scans = ref.watch(localScansProvider).value ?? const <SavedScan>[];
    final maxHeight = MediaQuery.sizeOf(context).height * 0.72;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: FutureBuilder<List<MyDoc>>(
        future: _remote,
        builder: (context, snap) {
          final loading = snap.connectionState != ConnectionState.done;
          final remote = snap.data ?? const <MyDoc>[];
          final empty = !loading && !snap.hasError && remote.isEmpty && scans.isEmpty;
          return ListView(
            shrinkWrap: true,
            padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.paddingOf(context).bottom),
            children: [
              Row(
                children: [
                  Icon(AppIcons.folder, size: 28, color: cs.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l.chatAttachMyDocs,
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(l.chatMyDocsLead, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
              const SizedBox(height: 14),
              if (empty)
                _Empty(title: l.chatMyDocsEmpty, text: l.chatMyDocsEmptyText)
              else ...[
                if (scans.isNotEmpty) ...[
                  _SectionTitle(l.chatMyDocsScans),
                  _Group(
                    children: [
                      for (final s in scans)
                        _DocRow(
                          key: ValueKey('my-doc-scan-${s.id}'),
                          icon: AppIcons.scan,
                          name: s.name,
                          meta: '${_size(s.bytes)} · ${formatDate(s.createdAt)}',
                          busy: _fetching == 'scan-${s.id}',
                          onTap: _fetching == null ? () => _pickScan(s) : null,
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
                _SectionTitle(_seller ? l.chatMyDocsFiles : l.chatMyDocsLegal),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator.adaptive()),
                  )
                else if (snap.hasError)
                  _Group(
                    children: [
                      ListTile(
                        leading: Icon(AppIcons.warning, color: cs.error),
                        title: Text(l.chatMyDocsLoadError),
                        trailing: TextButton(
                          onPressed: () => setState(() => _remote = _load()),
                          child: Text(l.commonRetry),
                        ),
                      ),
                    ],
                  )
                else if (remote.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      l.chatMyDocsEmpty,
                      style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  )
                else
                  _Group(
                    children: [
                      for (final d in remote)
                        _DocRow(
                          key: ValueKey('my-doc-${d.id}'),
                          icon: AppIcons.file,
                          name: d.name,
                          meta: [if (d.size > 0) _size(d.size), if (d.at != null) formatDate(d.at)].join(' · '),
                          busy: _fetching == d.id,
                          onTap: _fetching == null ? () => _pickRemote(d) : null,
                        ),
                    ],
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  static String _size(int bytes) {
    if (bytes <= 0) return '';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).ceil()} KB';
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(mb < 10 ? 1 : 0)} MB';
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
  );
}

/// Oq guruh kartasi (qatorlar orasida ingichka chiziq).
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: 56, color: cs.outlineVariant.withValues(alpha: 0.5)),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _DocRow extends StatelessWidget {
  const _DocRow({
    super.key,
    required this.icon,
    required this.name,
    required this.meta,
    required this.busy,
    required this.onTap,
  });

  final IconData icon;
  final String name;
  final String meta;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Row(
            children: [
              Icon(icon, size: 26, color: cs.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.fade,
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    if (meta.isNotEmpty)
                      Text(meta, style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (busy)
                const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
              else
                Icon(AppIcons.add, size: 20, color: cs.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Icon(AppIcons.folder, size: 44, color: cs.primary),
          const SizedBox(height: 10),
          Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
