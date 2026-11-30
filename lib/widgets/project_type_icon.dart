import 'package:material_ui/material_ui.dart';

import '../core/theme/app_dimensions.dart';

/// Displays the supplied icon that matches a named project/task group.
/// Unknown/custom groups keep a Material fallback icon.
class ProjectTypeIcon extends StatelessWidget {
  const ProjectTypeIcon({
    super.key,
    required this.groupName,
    required this.fallbackIcon,
    required this.fallbackColor,
    this.size = AppDimensions.icon,
  });

  final String groupName;
  final IconData fallbackIcon;
  final Color fallbackColor;
  final double size;

  String? get _assetPath => switch (groupName.trim().toLowerCase()) {
        'office project' => 'assets/icons/projects/briefcase.png',
        'daily study' => 'assets/icons/projects/book.png',
        'personal project' => 'assets/icons/projects/user-octagon.png',
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final asset = _assetPath;
    if (asset == null) {
      return Icon(fallbackIcon, color: fallbackColor, size: size);
    }

    return Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: '$groupName icon',
    );
  }
}
