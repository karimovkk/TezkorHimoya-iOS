import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Ildiz navigatori kuzatuvchisi: ochiq oynalar (pastki oyna, dialog) soni va eng ustki sahifa nomi. Agent tugmasi
/// oynalar ustida va to'liq ekranli sahifalarda (qo'ng'iroq, kamera) chizilmaydi.
///
/// Navigator o'zgarishi qurish paytida ham bo'lishi mumkin (router sahifalarni almashtirganda) — tinglovchilar kadr
/// oxirida xabardor qilinadi.
class RouteWatch extends NavigatorObserver {
  RouteWatch() {
    _formsVersion.addListener(_changed);
  }

  /// Ochiq oynalar ([PopupRoute]) soni.
  final popups = ValueNotifier<int>(0);

  /// Eng ustki sahifa nomi (`RouteSettings.name`).
  final topName = ValueNotifier<String?>(null);

  /// Eng ustki sahifa — forma ([markForm]): agent shari uning ustida chetga suriladi (maydonlarni yopmasin).
  final topIsForm = ValueNotifier<bool>(false);

  /// Forma sahifalari yo'llari (forma o'zi belgilaydi — [markForm]).
  static final _forms = <Route<dynamic>>{};
  static final _formsVersion = ValueNotifier<int>(0);

  /// Forma sahifasi o'z yo'lini belgilaydi: ochilganda — `open: true`, yopilganda — `false`.
  static void markForm(Route<dynamic> route, {required bool open}) {
    if (open ? _forms.add(route) : _forms.remove(route)) _formsVersion.value++;
  }

  final _stack = <Route<dynamic>>[];
  bool _queued = false;
  bool _disposed = false;

  void dispose() {
    _disposed = true;
    _formsVersion.removeListener(_changed);
    popups.dispose();
    topName.dispose();
    topIsForm.dispose();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.add(route);
    _changed();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.remove(route);
    _changed();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stack.remove(route);
    _changed();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final i = oldRoute == null ? -1 : _stack.indexOf(oldRoute);
    if (i >= 0) _stack.removeAt(i);
    if (newRoute != null) _stack.insert(i >= 0 ? i : _stack.length, newRoute);
    _changed();
  }

  void _changed() {
    if (_queued) return;
    _queued = true;
    final binding = SchedulerBinding.instance;
    if (binding.schedulerPhase == SchedulerPhase.idle) {
      // Hodisa ichida (bosish) — darhol, keyingi mikrovazifada.
      Future.microtask(_flush);
    } else {
      binding.addPostFrameCallback((_) => _flush());
    }
  }

  void _flush() {
    _queued = false;
    if (_disposed) return;
    popups.value = _stack.whereType<PopupRoute<dynamic>>().where((r) => r.isActive).length;
    final top = _stack.isEmpty ? null : _stack.last;
    topName.value = top?.settings.name;
    Route<dynamic>? page;
    for (final r in _stack.reversed) {
      if (r is PopupRoute<dynamic>) continue;
      page = r;
      break;
    }
    topIsForm.value = page != null && _forms.contains(page);
  }
}

/// Ilovaning ildiz navigatori kuzatuvchisi (router bilan birga yaratiladi — kuzatuvchi bitta navigatorga ulanadi).
final routeWatchProvider = Provider<RouteWatch>((ref) {
  final watch = RouteWatch();
  ref.onDispose(watch.dispose);
  return watch;
});
