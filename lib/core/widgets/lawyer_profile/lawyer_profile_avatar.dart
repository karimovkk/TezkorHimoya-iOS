import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/theme/app_icons.dart';
import 'package:tezkor_himoya_app/core/widgets/photo_avatar.dart';

/// Mutaxassis profilidagi katta avatar: [photoUrl] (ommaviy javobdagi `avatar_url`; hozircha backend bermaydi —
/// `TEZKOR_HIMOYA_MOBILE_BACKEND_AVATAR_2026_12_02.md`), bo'lmasa ism bosh harflari ko'k gradient doirada,
/// atrofida karta rangidagi halqa; [verified] — pastki o'ngda tasdiq muhri,
/// [online] — yuqori o'ngda ko'k nuqta (statuslar bitta brend ko'kida).
class LawyerProfileAvatar extends StatelessWidget {
  const LawyerProfileAvatar({
    super.key,
    required this.name,
    this.photoUrl = '',
    this.size = 96,
    this.verified = false,
    this.online = false,
  });

  final String name;
  final String photoUrl;
  final double size;
  final bool verified;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final ring = theme.brightness == Brightness.dark ? cs.surfaceContainerLow : cs.surface;
    final seal = (size * 0.3).clamp(18.0, 30.0);
    final dot = (size * 0.2).clamp(12.0, 20.0);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: cs.primary.withValues(alpha: theme.brightness == Brightness.dark ? 0.0 : 0.18),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: PhotoAvatar(url: photoUrl, name: name.trim().isEmpty ? 'TH' : name, size: size),
              ),
            ),
            if (online)
              Positioned(
                right: size * 0.04,
                top: size * 0.04,
                child: Container(
                  width: dot,
                  height: dot,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: ring, width: 2.5),
                  ),
                ),
              ),
            if (verified)
              PositionedDirectional(
                end: -1,
                bottom: -1,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: ring, shape: BoxShape.circle),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(AppIcons.sealCheckFill, size: seal, color: cs.primary),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
