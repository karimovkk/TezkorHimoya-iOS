import 'package:material_ui/material_ui.dart';

/// "Harakatni kamaytirish" yoqilgan: Android `disableAnimations` yoki iOS
/// `reduceMotion` — tariflar sahifasidagi hamma harakat (surish, almashish,
/// o'lcham) darhol.
bool plansStill(BuildContext context) => MediaQuery.disableAnimationsOf(context) || MediaQuery.reduceMotionOf(context);

/// [d] yoki "Harakatni kamaytirish"da — 0.
Duration plansDuration(BuildContext context, Duration d) => plansStill(context) ? Duration.zero : d;
