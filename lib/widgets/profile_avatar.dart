import 'package:material_ui/material_ui.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.size = 49, this.borderColor, this.borderWidth = 0});
  final double size;
  final Color? borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final image = ClipOval(
      child: Image.asset(
        'assets/images/profile_avatar.webp',
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: 'Profile picture',
      ),
    );
    if (borderColor == null || borderWidth <= 0) return image;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: borderColor!, width: borderWidth)),
      child: image,
    );
  }
}
