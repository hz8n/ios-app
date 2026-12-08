import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 24,
    this.onTap,
    this.gradient,
    this.borderColor,
    this.glow = false,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? borderColor;
  final bool glow;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final decoration = BoxDecoration(
      color: gradient == null
          ? (color ??
                (isDark
                    ? AppColors.card.withValues(alpha: 0.72)
                    : Colors.white))
          : null,
      gradient:
          gradient ??
          (isDark
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.055),
                    Colors.white.withValues(alpha: 0.018),
                  ],
                )
              : null),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color:
            borderColor ??
            (isDark
                ? Colors.white.withValues(alpha: 0.075)
                : AppColors.lightOutline),
      ),
      boxShadow: glow
          ? [
              BoxShadow(
                color: AppColors.primary.withValues(
                  alpha: isDark ? 0.22 : 0.14,
                ),
                blurRadius: 40,
                spreadRadius: -8,
                offset: const Offset(0, 18),
              ),
            ]
          : null,
    );

    final content = Padding(padding: padding, child: child);

    if (onTap == null) {
      return Container(decoration: decoration, child: content);
    }

    return Container(
      decoration: decoration,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: content),
      ),
    );
  }
}
