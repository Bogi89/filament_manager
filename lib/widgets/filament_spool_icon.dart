import 'package:flutter/material.dart';

import '../models/filament.dart';
import '../theme/app_spacing.dart';
import 'spool_image_resolver.dart';

class FilamentSpoolIcon extends StatelessWidget {
  final Filament filament;
  final double size;
  final double? rightMargin;

  const FilamentSpoolIcon({
    super.key,
    required this.filament,
    this.size = 92,
    this.rightMargin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      margin: EdgeInsets.only(right: rightMargin ?? AppSpacing.lg),
      decoration: const BoxDecoration(shape: BoxShape.circle),
      child: ClipOval(
        child: Image.asset(
          SpoolImageResolver.resolve(filament.material),
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Image.asset(
              SpoolImageResolver.fallback,
              fit: BoxFit.contain,
            );
          },
        ),
      ),
    );
  }
}
