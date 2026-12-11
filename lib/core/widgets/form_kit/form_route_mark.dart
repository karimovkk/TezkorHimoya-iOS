import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/router/route_watch.dart';

/// Forma sahifasi ([FormPage], [FormScaffold]) o'z yo'lini [RouteWatch.markForm] ga belgilaydi: eng ustki sahifa forma
/// bo'lsa, suzuvchi agent shari kichrayib chetga suriladi — maydonlar va «⌄» ni yopmaydi.
mixin FormRouteMark<T extends StatefulWidget> on State<T> {
  Route<dynamic>? _markedRoute;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (identical(route, _markedRoute)) return;
    final old = _markedRoute;
    if (old != null) RouteWatch.markForm(old, open: false);
    _markedRoute = route;
    if (route != null) RouteWatch.markForm(route, open: true);
  }

  @override
  void dispose() {
    final old = _markedRoute;
    _markedRoute = null;
    if (old != null) RouteWatch.markForm(old, open: false);
    super.dispose();
  }
}
