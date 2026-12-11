import 'package:material_ui/material_ui.dart';

import 'package:tezkor_himoya_app/core/utils/links.dart';
import 'package:tezkor_himoya_app/core/widgets/person_avatar.dart';

/// Doiradagi rasm: [url] — https yoki `data:image/…` (SVG emas); bo'sh, noto'g'ri yoki yuklanmagan bo'lsa —
/// ism bosh harflari ([PersonAvatar]; ism bo'lmasa — "TH"). Profil paneli va mutaxassis profili.
class PhotoAvatar extends StatefulWidget {
  const PhotoAvatar({super.key, required this.url, required this.name, required this.size});

  final String url;
  final String name;
  final double size;

  @override
  State<PhotoAvatar> createState() => _PhotoAvatarState();
}

class _PhotoAvatarState extends State<PhotoAvatar> {
  late ImageProvider? _image = _resolve(widget.url);

  @override
  void didUpdateWidget(PhotoAvatar old) {
    super.didUpdateWidget(old);
    if (old.url != widget.url) _image = _resolve(widget.url);
  }

  static ImageProvider? _resolve(String url) {
    final u = url.trim();
    if (u.isEmpty) return null;
    final lower = u.toLowerCase();
    if (lower.startsWith('data:image/') && !lower.startsWith('data:image/svg')) {
      try {
        return MemoryImage(UriData.parse(u).contentAsBytes());
      } catch (_) {
        return null;
      }
    }
    return Links.isHttps(u) ? NetworkImage(u) : null;
  }

  @override
  Widget build(BuildContext context) {
    final initials = PersonAvatar(name: widget.name.trim().isEmpty ? 'Tezkor Himoya' : widget.name, size: widget.size);
    final image = _image;
    if (image == null) return initials;
    return ClipOval(
      child: Image(
        image: image,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => initials,
      ),
    );
  }
}
