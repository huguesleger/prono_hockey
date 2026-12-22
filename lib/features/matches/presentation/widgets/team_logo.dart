import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:prono_hockey/core/theme/app_colors.dart';
import 'package:prono_hockey/core/theme/app_spacing.dart';
import 'package:prono_hockey/core/theme/app_typo.dart';
import 'package:prono_hockey/features/matches/domain/entity/team.dart';

class TeamLogo extends StatelessWidget {
  const TeamLogo({super.key, required this.team, this.size = AppSize.logo});

  final Team team;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: team.logoUrl.match(
      () => _fallback,
      (url) => url.endsWith('.svg')
          ? SvgPicture.network(url, width: size, height: size, placeholderBuilder: (_) => _fallback)
          : CachedNetworkImage(
              imageUrl: url,
              width: size,
              height: size,
              fit: BoxFit.contain,
              errorWidget: (_, _, _) => _fallback,
              placeholder: (_, _) => _fallback,
            ),
    ),
  );

  Widget get _fallback => DecoratedBox(
    decoration: BoxDecoration(color: AppColors.surfaceHigh, borderRadius: AppRadius.chipBorder),
    child: Center(
      child: Text(team.abbrev, style: AppTypo.caption.copyWith(color: AppColors.text)),
    ),
  );
}
