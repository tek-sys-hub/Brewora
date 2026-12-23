import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme/app_colors.dart';

/// Renders a Font Awesome v11 icon with the exact font weight matching its
/// registered family (`w900` for Solid, `w400` for Regular/Brands), which
/// prevents missing-glyph boxes on Flutter Web (CanvasKit).
class BreworaIcon extends StatelessWidget {
  const BreworaIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
  });

  final FaIconData icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final weight = icon.fontFamily == 'FontAwesomeSolid'
        ? FontWeight.w900
        : FontWeight.w400;
    return FaIcon(
      icon,
      size: size,
      color: color,
      fontWeight: weight,
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.backgroundColor,
    this.textColor = Colors.white,
    this.compact = false,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class FoodThumbnail extends StatelessWidget {
  const FoodThumbnail({
    super.key,
    required this.icon,
    required this.accentColor,
    this.imagePath,
    this.size = 50,
  });

  final FaIconData icon;
  final Color accentColor;
  final String? imagePath;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: RadialGradient(
          colors: [
            accentColor.withValues(alpha: 0.38),
            AppColors.surfaceElevated,
          ],
        ),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.45),
          width: 1,
        ),
      ),
      child: imagePath != null
          ? Image.asset(
              imagePath!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Center(
                child: BreworaIcon(
                  icon,
                  color: accentColor,
                  size: size * 0.44,
                ),
              ),
            )
          : Center(
              child: BreworaIcon(
                icon,
                color: accentColor,
                size: size * 0.44,
              ),
            ),
    );
  }
}

class StaffAvatar extends StatelessWidget {
  const StaffAvatar({
    super.key,
    required this.icon,
    required this.avatarColor,
    this.imagePath,
    this.size = 46,
  });

  final FaIconData icon;
  final Color avatarColor;
  final String? imagePath;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: avatarColor.withValues(alpha: 0.22),
        border: Border.all(
          color: avatarColor.withValues(alpha: 0.55),
          width: 1.2,
        ),
      ),
      child: imagePath != null
          ? Image.asset(
              imagePath!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Center(
                child: BreworaIcon(
                  icon,
                  color: avatarColor,
                  size: size * 0.38,
                ),
              ),
            )
          : Center(
              child: BreworaIcon(
                icon,
                color: avatarColor,
                size: size * 0.38,
              ),
            ),
    );
  }
}

class BreworaSwitch extends StatelessWidget {
  const BreworaSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 48,
        height: 27,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: value ? AppColors.accent : AppColors.surfaceElevated,
          border: Border.all(
            color: value ? AppColors.accent : AppColors.border,
          ),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? AppColors.onAccent : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
