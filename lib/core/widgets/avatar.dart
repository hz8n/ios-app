import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../utils/app_utils.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    this.size = 44,
    this.colorIndex = 0,
    this.imageUrl,
    this.ring = false,
    this.badge,
  });

  final String name;
  final double size;
  final int colorIndex;
  final String? imageUrl;
  final bool ring;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final gradient = AppUtils.toneGradient(colorIndex);
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: imageUrl == null ? gradient : null,
        image: imageUrl == null
            ? null
            : DecorationImage(
                image: NetworkImage(imageUrl!),
                fit: BoxFit.cover,
              ),
        border: ring
            ? Border.all(color: Colors.white.withValues(alpha: 0.18), width: 2)
            : null,
      ),
      alignment: Alignment.center,
      child: imageUrl == null
          ? Text(
              AppUtils.initials(name),
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.31,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            )
          : null,
    );

    if (!ring && badge == null) return avatar;

    return SizedBox(
      width: size + (ring ? 6 : 0),
      height: size + (ring ? 6 : 0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (ring)
            Container(
              width: size + 6,
              height: size + 6,
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.electricGradient,
              ),
              child: avatar,
            )
          else
            avatar,
          if (badge != null) Positioned(right: -2, bottom: -2, child: badge!),
        ],
      ),
    );
  }
}

class AvatarStack extends StatelessWidget {
  const AvatarStack({
    super.key,
    required this.names,
    this.size = 30,
    this.max = 4,
    this.colors = const [],
  });

  final List<String> names;
  final double size;
  final int max;
  final List<int> colors;

  @override
  Widget build(BuildContext context) {
    final visible = names.take(max).toList();
    final extra = names.length - visible.length;
    final count = visible.length + (extra > 0 ? 1 : 0);
    final width = count == 0 ? size : size + (count - 1) * size * 0.68;
    return SizedBox(
      width: width,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < visible.length; i++)
            Positioned(
              left: i * (size * 0.68),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    width: 2,
                  ),
                ),
                child: AppAvatar(
                  name: visible[i],
                  size: size,
                  colorIndex: colors.isEmpty ? i : colors[i % colors.length],
                ),
              ),
            ),
          if (extra > 0)
            Positioned(
              left: visible.length * (size * 0.68),
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.cardSoft,
                  border: Border.all(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    width: 2,
                  ),
                ),
                child: Text(
                  '+$extra',
                  style: TextStyle(
                    fontSize: size * 0.28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSoft,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
