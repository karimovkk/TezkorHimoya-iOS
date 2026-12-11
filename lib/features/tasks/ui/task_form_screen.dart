import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_runtime.dart';
import 'package:tezkor_himoya_app/core/agent/ui/agent_ui_screens.dart' show tashkentDay;
import 'package:tezkor_himoya_app/core/l10n/gen/app_localizations.dart';
import 'package:tezkor_himoya_app/core/network/api_error.dart';
import 'package:tezkor_himoya_app/core/session/session_controller.dart';
import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/utils/error_text.dart';
import 'package:tezkor_himoya_app/core/utils/reduce_motion.dart';
import 'package:tezkor_himoya_app/core/widgets/agent_prefill_note.dart';
import 'package:tezkor_himoya_app/core/widgets/form_kit/form_kit.dart';
import 'package:tezkor_himoya_app/core/widgets/select_sheet.dart';
import 'package:tezkor_himoya_app/core/widgets/fit_text.dart';
import 'package:tezkor_himoya_app/core/widgets/time_sheet.dart';

import 'package:tezkor_himoya_app/features/tasks/data/models/task_case.dart';
import 'package:tezkor_himoya_app/features/tasks/data/models/task_input.dart';
import 'package:tezkor_himoya_app/features/tasks/data/models/work_task.dart';
import 'package:tezkor_himoya_app/features/tasks/logic/task_rules.dart';
import 'package:tezkor_himoya_app/features/tasks/logic/tasks_controller.dart';
import 'package:tezkor_himoya_app/features/tasks/ui/widgets/task_form_rows.dart';
import 'package:tezkor_himoya_app/features/tasks/ui/widgets/task_labels.dart';
import 'package:tezkor_himoya_app/features/tasks/ui/widgets/task_priority_mark.dart';

/// Vazifa formasini alohida sahifada ochadi (ildiz navigatorida). [task] —
/// tahrirlanadigan vazifa (null — yangi); [caseId]/[caseTitle] — yangi
/// vazifa shu ishga bog'lanadi. Natija — saqlangan vazifa.
Future<WorkTask?> openTaskForm(
  BuildContext context, {
  WorkTask? task,
  String caseId = '',
  String caseTitle = '',
  String clientId = '',
  String clientName = '',
}) => openFormPage<WorkTask>(
  context,
  builder: (_) =>
      TaskFormScreen(task: task, caseId: caseId, caseTitle: caseTitle, clientId: clientId, clientName: clientName),
);

/// Muddat ro'yxatidagi tanlovlar ("Muddat" qatori bosilganda; 2026-12-02, egasi: kapsulalar emas — ro'yxat).
enum _Due {
  today(0),
  tomorrow(1),
  days3(3),
  week(7),
  none(null),

  /// Boshqa sana — sana oynasi ochiladi.
  other(null);

  const _Due(this.days);

  /// Bugundan necha kun keyin (null — muddatsiz).
  final int? days;
}

/// Vazifa yaratish (`POST /tasks`) va tahrirlash (`PATCH /tasks/{id}`) — to'liq forma sahifasi ([FormPage],
/// 2026-12-02, egasi: "umuman o'zgartirish kerak, ayniqsa iconlari tushunarsiz — o'rta, yuqori"; namuna
/// `design/references/2026-12-02/12.png`): `AppBar` da sarlavha (bir marta), yangi vazifada glif va bir gap izoh,
/// so'ng oq kartalar —
///
/// - «Vazifa»: Nomi * (≤ 200), Tavsif (≤ 2000), Muhimlik (ro'yxat: «!!!» Yuqori, «!!» O'rta, «!» Past —
///   [TaskPriorityMark], har birida bir gap izoh), Muddat (ro'yxat: Bugun · Ertaga · 3 kundan keyin · Bir haftadan
///   keyin · Muddatsiz · Boshqa sana — g'ildirakli sana oynasi; `YYYY-MM-DD`);
/// - «Ish»: Mijoz (tanlansa — ishi bitta bo'lsa o'zi bog'lanadi, bir nechta — ro'yxat), Ish — "Mening ishlarim"dan
///   (`case_id` + `case_title`, "×" — uzish) yoki erkin matn;
/// - «Nazorat ro'yxati»: bandlar (belgilash, matn, "×") va «Band qo'shish».
///
/// Formada kapsula yoki tanlov kartasi yo'q (6-qoida) — har tanlov bosilganda pastdan ochiladigan ro'yxat. Pastda
/// bitta tugma: saqlanayotganda aylana, saqlangach ✓ va sahifa yopiladi. Saqlanmagan ma'lumot bilan chiqishda
/// "O'zgarishlar saqlanmasinmi?" oynasi; saqlanayotganda chiqib bo'lmaydi.
///
/// Agent tayyorlagan yangi vazifa (`prefill`, forma `task`, MD §F/I.3): nomi, tavsifi, muhimligi (`low` → Past,
/// `normal` → O'rta, `high`/`urgent` → Yuqori) va muddati (`due_at` — Toshkent kuni) to'ldiriladi, tepada
/// "Agent tayyorladi, tekshirib saqlang"; forma o'zi saqlanmaydi, chiqishda — "O'zgarishlar saqlanmasinmi?".
///
/// Web: `components/portal/TaskBoard.tsx` (`TaskModal`), `desk/apps/TasksApp.tsx`.
class TaskFormScreen extends ConsumerStatefulWidget {
  const TaskFormScreen({
    super.key,
    this.task,
    this.caseId = '',
    this.caseTitle = '',
    this.dueDate = '',
    this.clientId = '',
    this.clientName = '',
  });

  static const routeName = 'task-form';

  final WorkTask? task;
  final String caseId;
  final String caseTitle;

  /// Yangi vazifa muddati (`YYYY-MM-DD`; kalendardan — tanlangan kun).
  final String dueDate;

  /// Yangi vazifa shu mijozga (mijoz kartasidagi "Vazifalar"dan).
  final String clientId;
  final String clientName;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

/// Nazorat bandi (formada): kalit, matn maydoni va belgisi.
class _Item {
  _Item({required this.key, required String text, this.done = false, this.fresh = false})
    : controller = TextEditingController(text: text);

  final int key;
  final TextEditingController controller;
  bool done;

  /// Yangi qo'shilgan — maydon fokus oladi.
  final bool fresh;
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  WorkTask? get _old => widget.task;
  bool get _editing => widget.task != null;

  late final _title = TextEditingController(text: _old?.title ?? '');
  late final _description = TextEditingController(text: _old?.description ?? '');
  late final _caseText = TextEditingController(text: _old?.caseTitle ?? widget.caseTitle);
  late String _priority = TaskRules.priorityOf(_old?.priority ?? 'medium');
  late String _due = _old?.dueDate ?? (TaskRules.parseDay(widget.dueDate) == null ? '' : widget.dueDate.trim());
  late String _caseId = _old?.caseId ?? widget.caseId.trim();

  /// Tanlangan mijoz (`client_user_id`, MD 2026-11-26 §1 — ishsiz ham bog'lanadi). '' — tanlanmagan
  /// (bog'langan ishning mijozi ko'rsatiladi).
  late String _clientId = _old?.clientUserId ?? widget.clientId.trim();
  late String _clientName = _old?.clientName ?? widget.clientName.trim();
  late final List<_Item> _items = [
    for (final c in _old?.checklist ?? const <TaskCheckItem>[]) _Item(key: _nextKey(), text: c.text, done: c.done),
  ];

  bool _tried = false;
  bool _sending = false;
  bool _leaving = false;
  bool _wasDirty = false;

  /// Saqlangan vazifa: tugma ✓ ga aylangach sahifa shu natija bilan yopiladi.
  WorkTask? _saved;
  late final String _initial;
  Map<String, String> _fieldErrors = const {};
  String _formError = '';

  static int _seq = 0;
  static int _nextKey() => ++_seq;

  static const _knownFields = {
    'title',
    'priority',
    'due_date',
    'case_id',
    'case_title',
    'description',
    'checklist',
    'client_user_id',
  };

  /// Agent to'ldirgan (yangi vazifa) — tepada belgi.
  bool _byAgent = false;

  @override
  void initState() {
    super.initState();
    _initial = _snapshot();
    if (!_editing) _takeAgent();
    _title.addListener(_onText);
    _description.addListener(_onText);
    _caseText.addListener(_onText);
  }

  /// Agent tayyorlagan maydonlar ([agentPrefillPeek]); boshlang'ich holat ulardan oldin olinadi — chiqishda so'raladi.
  void _takeAgent() {
    final p = agentPrefillPeek(ref, 'task');
    if (p == null) return;
    String cut(String v, int max) => v.length > max ? v.substring(0, max) : v;
    final title = p.field('title');
    final description = p.field('description');
    if (title.isNotEmpty) _title.text = cut(title, TaskInput.titleMax);
    if (description.isNotEmpty) _description.text = cut(description, TaskInput.descriptionMax);
    _priority = switch (p.field('priority').toLowerCase()) {
      'low' => 'low',
      'high' || 'urgent' => 'high',
      _ => 'medium',
    };
    // Muddat kun darajasida ("2026-12-10", soatsiz) — o'sha kun (vaqt mintaqasiga qarab surilmaydi).
    final rawDue = p.field('due_at').isNotEmpty ? p.field('due_at') : p.field('due_date');
    final due = DateTime.tryParse(rawDue);
    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(rawDue) && due != null) {
      _due = rawDue;
    } else if (due != null) {
      _due = tashkentDay(due);
    }
    _byAgent = true;
    _wasDirty = _snapshot() != _initial;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _caseText.dispose();
    for (final i in _items) {
      i.controller.dispose();
    }
    super.dispose();
  }

  String _snapshot() => [
    _title.text.trim(),
    _description.text.trim(),
    _priority,
    _due,
    _caseId,
    _caseText.text.trim(),
    for (final i in _items) '${i.done ? 'x' : ' '}${i.controller.text.trim()}',
  ].join('|');

  void _onText() {
    final dirty = _snapshot() != _initial;
    if (dirty != _wasDirty && mounted) setState(() => _wasDirty = dirty);
  }

  void _set(VoidCallback change) => setState(() {
    change();
    _wasDirty = _snapshot() != _initial;
  });

  DateTime get _today {
    final now = ref.read(tasksClockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  bool get _locked => _sending || _saved != null;

  /// Hozirgi muddatga mos tezkor tanlov (qo'lda tanlangan boshqa sana — null).
  _Due? get _quick {
    if (_due.isEmpty) return _Due.none;
    final d = TaskRules.parseDay(_due);
    if (d == null) return null;
    final days = (DateTime.utc(d.year, d.month, d.day).difference(_utcDay(_today)).inHours / 24).round();
    for (final q in _Due.values) {
      if (q.days == days) return q;
    }
    return null;
  }

  static DateTime _utcDay(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  void _pickQuick(_Due q) {
    final days = q.days;
    final t = _today;
    _set(() => _due = days == null ? '' : TaskRules.dayKey(DateTime(t.year, t.month, t.day + days)));
  }

  /// "Muddat" qatori: pastdan ro'yxat — Bugun, Ertaga, 3 kundan keyin, Bir haftadan keyin, Muddatsiz, Boshqa sana.
  Future<void> _openDue() async {
    final l = AppLocalizations.of(context);
    final q = await showSelectSheet<_Due>(
      context,
      title: l.tasksFieldDue,
      options: [
        SelectOption(value: _Due.today, label: l.tasksFilterToday),
        SelectOption(value: _Due.tomorrow, label: l.tasksDueTomorrow),
        SelectOption(value: _Due.days3, label: l.tasksDueIn3Days),
        SelectOption(value: _Due.week, label: l.tasksDueInWeek),
        SelectOption(value: _Due.none, label: l.tasksDueNoDate),
        SelectOption(value: _Due.other, label: l.tasksDueOther),
      ],
      selected: _quick ?? _Due.other,
    );
    if (q == null || !mounted || _locked) return;
    if (q == _Due.other) return _pickDue();
    _pickQuick(q);
  }

  Future<void> _pickDue() async {
    final l = AppLocalizations.of(context);
    final today = _today;
    final picked = await showDateSheet(
      context,
      title: l.tasksFieldDue,
      initial: TaskRules.parseDay(_due) ?? today,
      min: DateTime(today.year - 5),
      max: DateTime(today.year + 10, 12, 31),
    );
    if (picked != null && mounted) _set(() => _due = TaskRules.dayKey(picked));
  }

  Future<void> _pickCase(List<TaskCase> cases) async {
    final l = AppLocalizations.of(context);
    final picked = await showSelectSheet<String>(
      context,
      title: l.tasksCaseSheet,
      selected: _caseId,
      options: [
        for (final c in cases)
          SelectOption(
            value: c.id,
            label: c.label,
            subtitle: c.title.isNotEmpty && c.number.isNotEmpty ? c.number : null,
            icon: AppIcons.folder,
          ),
      ],
    );
    if (picked == null || !mounted) return;
    final c = cases.where((x) => x.id == picked).firstOrNull;
    _set(() {
      _caseId = picked;
      if (c != null) _caseText.text = c.label;
    });
  }

  /// Mijoz tanlash (2026-11-26, egasi: "mijoz tanlanadi, keyin uning ishi; bitta bo'lsa — o'zi"): ishi bitta —
  /// o'zi bog'lanadi, bir nechta — ishlari ro'yxati ochiladi, yo'q — mijoz ismi ish nomi o'rnida.
  Future<void> _pickClient(List<TaskClient> clients) async {
    final l = AppLocalizations.of(context);
    final picked = await showSelectSheet<String>(
      context,
      title: l.tasksClientSheet,
      selected: _clientId,
      options: [
        for (final c in clients)
          SelectOption(value: c.id, label: c.name.isNotEmpty ? c.name : l.tasksClientUnnamed, icon: AppIcons.person),
      ],
    );
    if (picked == null || !mounted) return;
    final client = clients.where((c) => c.id == picked).firstOrNull;
    if (client == null) return;
    final cases = (ref.read(taskCasesProvider).value ?? const <TaskCase>[])
        .where((c) => c.clientUserId == client.id)
        .toList();
    _set(() {
      _clientId = client.id;
      _clientName = client.name;
      _caseId = '';
      // Mijoz ismi ish nomi o'rniga yozilmaydi — mijoz o'zi bog'lanadi (MD §1).
      _caseText.text = '';
      if (cases.length == 1) {
        _caseId = cases.single.id;
        _caseText.text = cases.single.label;
      }
    });
    if (cases.length > 1 && mounted) await _pickCase(cases);
  }

  /// Yuboriladigan mijoz: tanlangani, bo'lmasa bog'langan ishning mijozi.
  String get _effectiveClient {
    if (_clientId.isNotEmpty) return _clientId;
    if (_caseId.isEmpty) return '';
    final linked = (ref.read(taskCasesProvider).value ?? const <TaskCase>[]).where((c) => c.id == _caseId);
    return linked.firstOrNull?.clientUserId ?? '';
  }

  void _addItem() => _set(() => _items.add(_Item(key: _nextKey(), text: '', fresh: true)));

  void _removeItem(_Item item) {
    _set(() => _items.remove(item));
    // Maydon kadr tugagach yo'q qilinadi (fokusdagi maydon bo'lishi mumkin).
    WidgetsBinding.instance.addPostFrameCallback((_) => item.controller.dispose());
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final lang = TaskLabels.langOf(context);
    FocusScope.of(context).unfocus();
    setState(() {
      _tried = true;
      _formError = '';
      _fieldErrors = const {};
    });
    if (_title.text.trim().isEmpty) return;
    setState(() => _sending = true);
    final old = _old;
    // Ish ro'yxatdan bog'langan, nomi hali yozilmagan bo'lsa — ro'yxatdagi nomi.
    final linked = _caseId.isEmpty || _caseText.text.trim().isNotEmpty
        ? null
        : (ref.read(taskCasesProvider).value ?? const <TaskCase>[]).where((c) => c.id == _caseId).firstOrNull;
    final input = TaskInput(
      title: _title.text,
      priority: _priority,
      dueDate: _due,
      caseId: _caseId,
      caseTitle: linked?.label ?? _caseText.text,
      description: _description.text,
      checklist: [for (final i in _items) TaskCheckItem(text: i.controller.text, done: i.done)],
      clearDue: old != null && old.dueDate.isNotEmpty && _due.isEmpty,
      clearCase: old != null && old.caseId.isNotEmpty && _caseId.isEmpty,
      clientUserId: _effectiveClient,
      clearClient: old != null && old.clientUserId.isNotEmpty && _effectiveClient.isEmpty,
    );
    try {
      final ctl = ref.read(tasksProvider.notifier);
      final saved = old != null ? await ctl.save(old.id, input) : await ctl.create(input);
      if (!mounted) return;
      // Tugma ✓ ga aylanadi, so'ng sahifa yopiladi ([_finish]).
      setState(() {
        _saved = saved ?? _fallback(input);
        _leaving = true;
      });
    } catch (e) {
      if (!mounted) return;
      final fields = fieldErrorsOf(e, lang);
      final shown = fields.keys.any(_knownFields.contains);
      setState(() {
        _fieldErrors = fields;
        _formError = e is ApiError && e.isForbidden ? l.tasksForbidden : (shown ? '' : errorText(context, e));
        if (_formError.isEmpty && !shown) _formError = l.commonServerError;
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// ✓ ko'rsatilgach: sahifa saqlangan vazifa bilan yopiladi (foydalanuvchi
  /// o'zi "orqaga" bosgan bo'lsa — hech narsa).
  void _finish() {
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    Navigator.of(context).pop(_saved);
  }

  /// Javobda vazifa bo'lmasa — kiritilganlardan (ro'yxat baribir yangilanadi).
  WorkTask _fallback(TaskInput input) => WorkTask(
    id: _old?.id ?? '',
    title: input.title.trim(),
    status: _old?.status ?? TaskStage.todo.code,
    priority: input.priority,
    dueDate: input.dueDate,
    caseId: input.caseId,
    caseTitle: input.caseTitle.trim(),
    description: input.description.trim(),
    checklist: [
      for (final c in input.checklist)
        if (c.text.trim().isNotEmpty) TaskCheckItem(text: c.text.trim(), done: c.done),
    ],
  );

  /// "Muhimlik" maydoni: pastdan ro'yxat — har qatorda belgi ("!!!", "!!", "!") va bir gap izoh.
  Future<void> _openPriority() async {
    final l = AppLocalizations.of(context);
    final p = await showSelectSheet<String>(
      context,
      title: l.tasksFieldPriority,
      selected: _priority,
      options: [
        for (final (value, hint) in [
          ('high', l.tasksPriorityHighHint),
          ('medium', l.tasksPriorityMediumHint),
          ('low', l.tasksPriorityLowHint),
        ])
          SelectOption(
            value: value,
            label: TaskLabels.priority(l, value),
            subtitle: hint,
            leading: TaskPriorityMark(priority: value),
          ),
      ],
    );
    if (p == null || !mounted || _locked) return;
    _set(() => _priority = p);
  }

  @override
  Widget build(BuildContext context) {
    // Kalendardan (sahifasiz) ochilganda ham ro'yxat tirik turadi — saqlash uni yangilaydi.
    ref.listen(tasksProvider, (_, _) {});
    final l = AppLocalizations.of(context);
    final lang = TaskLabels.langOf(context);
    final casesOpen = ref.watch(sessionProvider.select(taskCasesOpen));
    final titleError = _fieldErrors['title'] ?? (_tried && _title.text.trim().isEmpty ? l.tasksErrTitle : null);
    final due = TaskRules.parseDay(_due);
    final checklistError = _fieldErrors['checklist'];
    return FormPage(
      title: _editing ? l.tasksFormEdit : l.tasksFormNew,
      icon: AppIcons.checklist,
      lead: _editing ? '' : l.tasksFormNewLead,
      framed: false,
      confirmLabel: _editing ? l.commonSave : l.commonAdd,
      confirmKey: const ValueKey('task-form-save'),
      confirmTarget: 'advocate.tasks.form.submit',
      onConfirm: _locked ? null : _save,
      busy: _sending,
      done: _saved != null,
      onDone: _finish,
      dirty: _wasDirty && !_leaving,
      error: _formError,
      children: [
        if (_byAgent) AgentPrefillNote(text: l.agentPrefillBanner),
        // Nima, qanchalik muhim va qachongacha.
        FormCard(
          title: l.tasksGroupTask,
          children: [
            AgentTarget(
              id: 'advocate.tasks.form.title',
              child: FormInput(
                key: const ValueKey('task-form-title'),
                label: l.tasksFieldTitle,
                required: true,
                hint: l.tasksFieldTitleHint,
                controller: _title,
                minLines: 1,
                maxLines: 4,
                inputFormatters: [LengthLimitingTextInputFormatter(TaskInput.titleMax)],
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                enabled: !_locked,
                error: titleError,
                onChanged: (_) {
                  if (_tried || _fieldErrors.isNotEmpty) setState(() {});
                },
              ),
            ),
            FormInput(
              key: const ValueKey('task-form-description'),
              label: l.tasksGroupDetails,
              hint: l.tasksFieldDescriptionHint,
              controller: _description,
              minLines: 3,
              maxLines: 12,
              inputFormatters: [LengthLimitingTextInputFormatter(TaskInput.descriptionMax)],
              textCapitalization: TextCapitalization.sentences,
              enabled: !_locked,
              error: _fieldErrors['description'],
            ),
            // Muhimlik — tanlash maydoni (2026-12-02, 6-qoida: formada kartalar/kapsulalar emas — ro'yxat).
            TaskSelectBox(
              key: const ValueKey('task-form-priority'),
              label: l.tasksFieldPriority,
              value: TaskLabels.priority(l, _priority),
              prefix: TaskPriorityMark(priority: _priority, size: 22),
              error: _fieldErrors['priority'],
              onTap: _locked ? null : _openPriority,
            ),
            // Muddat — ro'yxat: Bugun … Muddatsiz, oxirida «Boshqa sana».
            TaskSelectBox(
              key: const ValueKey('task-form-due'),
              label: l.tasksFieldDue,
              value: due == null ? l.tasksDueNoDate : TaskLabels.day(due, lang, today: _today),
              error: _fieldErrors['due_date'],
              onTap: _locked ? null : _openDue,
            ),
          ],
        ),
        // Kimga va qaysi ishga.
        FormCard(title: l.tasksGroupCase, children: [_clientRow(l), ..._caseRows(l, casesOpen)]),
        // Nazorat ro'yxati.
        FormCard(
          title: l.tasksGroupChecklist,
          caption: l.tasksChecklistCaption,
          gap: 0,
          children: [
            for (final (n, i) in _items.indexed) ...[
              if (n > 0) const Divider(height: 1, indent: 52),
              _ChecklistEditRow(
                key: ValueKey('task-item-${i.key}'),
                item: i,
                enabled: !_locked,
                onToggle: () => _set(() => i.done = !i.done),
                onRemove: () => _removeItem(i),
                onChanged: (_) => _onText(),
              ),
            ],
            if (_items.isNotEmpty) const Divider(height: 1, indent: 52),
            _AddItemRow(
              key: const ValueKey('task-form-add-item'),
              label: l.tasksChecklistAdd,
              onTap: _locked ? null : _addItem,
            ),
            if (checklistError != null) ...[const SizedBox(height: 8), FormErrorNote(checklistError)],
          ],
        ),
      ],
    );
  }

  /// "Mijoz" maydoni: tanlangani (yoki bog'langan ishning mijozi) va "×"; bo'lmasa — "Mijozni tanlang".
  Widget _clientRow(AppLocalizations l) {
    final clients = ref.watch(taskClientsProvider).value ?? const <TaskClient>[];
    var id = _clientId;
    if (id.isEmpty && _caseId.isNotEmpty) {
      final linked = (ref.watch(taskCasesProvider).value ?? const <TaskCase>[]).where((c) => c.id == _caseId);
      id = linked.firstOrNull?.clientUserId ?? '';
    }
    final name = _clientName.isNotEmpty ? _clientName : (clients.where((c) => c.id == id).firstOrNull?.name ?? '');
    return TaskSelectBox(
      key: const ValueKey('task-form-client'),
      label: l.tasksFieldClient,
      value: name,
      placeholder: l.tasksClientPick,
      error: _fieldErrors['client_user_id'],
      enabled: !_locked,
      onTap: _locked || clients.isEmpty ? null : () => _pickClient(clients),
      clearTooltip: l.tasksClientClear,
      onClear: name.isEmpty
          ? null
          : () => _set(() {
              _clientId = '';
              _clientName = '';
              _caseId = '';
              _caseText.text = '';
            }),
    );
  }

  /// Ish: "Mening ishlarim"dan bog'langan bo'lsa — nomi, raqami va "×"; bo'lmasa — erkin matn va ostida
  /// "Ishlarim ro'yxatidan tanlash".
  List<Widget> _caseRows(AppLocalizations l, bool casesOpen) {
    final cases = casesOpen ? ref.watch(taskCasesProvider) : null;
    final list = cases?.value ?? const <TaskCase>[];
    if (_caseId.isNotEmpty) {
      final linked = list.where((c) => c.id == _caseId).firstOrNull;
      final name = _caseText.text.trim().isNotEmpty ? _caseText.text.trim() : (linked?.label ?? l.tasksCaseSelected);
      return [
        TaskSelectBox(
          key: const ValueKey('task-form-case-linked'),
          label: l.tasksGroupCase,
          value: name,
          helper: [l.tasksCaseLinked, if (linked != null && linked.number.isNotEmpty) linked.number].join(' · '),
          error: _fieldErrors['case_id'],
          enabled: !_locked,
          onTap: _locked || list.isEmpty ? null : () => _pickCase(list),
          clearTooltip: l.tasksCaseUnlink,
          onClear: () => _set(() => _caseId = ''),
        ),
      ];
    }
    final pick = cases != null && !(cases.hasValue && list.isEmpty);
    // Maydon va ostidagi havola — bitta blok (karta oralig'i 18 pt — havola maydonniki emasdek ko'rinardi).
    return [
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormInput(
            key: const ValueKey('task-form-case'),
            label: l.tasksFieldCase,
            hint: l.tasksFieldCaseHint,
            controller: _caseText,
            minLines: 1,
            maxLines: 4,
            inputFormatters: [LengthLimitingTextInputFormatter(TaskInput.titleMax)],
            textCapitalization: TextCapitalization.sentences,
            enabled: !_locked,
            error: _fieldErrors['case_title'],
          ),
          if (pick) ...[
            const SizedBox(height: 4),
            if (cases.hasError && !cases.hasValue)
              TaskActionRow(
                icon: AppIcons.refresh,
                label: l.tasksCasesFailed,
                inset: 0,
                onTap: () => ref.invalidate(taskCasesProvider),
              )
            else
              TaskActionRow(
                key: const ValueKey('task-form-pick-case'),
                image: 'assets/images/glyphs/briefcase.png',
                label: l.tasksCasePick,
                chevron: true,
                inset: 0,
                busy: cases.isLoading && !cases.hasValue,
                onTap: _locked || !cases.hasValue ? null : () => _pickCase(list),
              ),
          ],
        ],
      ),
    ];
  }
}

/// "Band qo'shish": nazorat bandlari bilan bir chiziqda — "+" ular katakchasi o'rnida (48 pt), ko'k qalin nom.
class _AddItemRow extends StatelessWidget {
  const _AddItemRow({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final fg = onTap == null ? cs.onSurfaceVariant : cs.primary;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                SizedBox.square(dimension: 48, child: Icon(AppIcons.add, size: 22, color: fg)),
                Expanded(
                  child: FitText(
                    label,
                    minScale: 0.6,
                    style: theme.textTheme.titleSmall!.copyWith(color: fg, fontWeight: FontWeight.w600, height: 1.3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Nazorat bandi formada: belgi (48 pt), ramkasiz matn maydoni va "×".
class _ChecklistEditRow extends StatelessWidget {
  const _ChecklistEditRow({
    super.key,
    required this.item,
    required this.enabled,
    required this.onToggle,
    required this.onRemove,
    required this.onChanged,
  });

  final _Item item;
  final bool enabled;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
        child: Row(
          children: [
            _CheckButton(value: item.done, label: l.tasksChecklistDone, onTap: enabled ? onToggle : null),
            Expanded(
              child: TextField(
                controller: item.controller,
                autofocus: item.fresh,
                enabled: enabled,
                maxLines: null,
                maxLength: TaskInput.titleMax,
                textCapitalization: TextCapitalization.sentences,
                onChanged: onChanged,
                style: theme.textTheme.bodyLarge?.copyWith(
                  decoration: item.done ? TextDecoration.lineThrough : null,
                  color: item.done ? cs.onSurfaceVariant : cs.onSurface,
                ),
                decoration: taskBareDecoration(hint: l.tasksChecklistHint),
              ),
            ),
            IconButton(
              tooltip: l.tasksChecklistRemove,
              onPressed: enabled ? onRemove : null,
              icon: Icon(AppIcons.close, size: 20, color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// 22 pt katakcha 48 pt bosiladigan joyda: bo'sh — kulrang chegara,
/// belgilangan — ko'k va "✓" (silliq; "Harakatni kamaytirish"da darhol).
class _CheckButton extends StatelessWidget {
  const _CheckButton({required this.value, required this.label, required this.onTap});

  final bool value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      checked: value,
      button: true,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: motionDurationOf(context, const Duration(milliseconds: 160)),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: value ? cs.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: value ? cs.primary : cs.onSurfaceVariant.withValues(alpha: 0.75), width: 2),
              ),
              child: value ? Icon(AppIcons.check, size: 15, color: cs.onPrimary) : null,
            ),
          ),
        ),
      ),
    );
  }
}
