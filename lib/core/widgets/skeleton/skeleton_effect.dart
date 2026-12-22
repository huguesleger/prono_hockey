import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SkeletonEffect {
  static const minimumDuration = Duration(milliseconds: 400);

  static const shimmer = ShimmerEffect(
    baseColor: AppColors.surfaceHigh,
    highlightColor: AppColors.line,
    duration: Duration(milliseconds: 900),
  );
}
