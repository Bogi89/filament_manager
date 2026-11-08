import 'package:flutter/material.dart';

import 'spool_image_resolver.dart';

class SpoolWidget extends StatelessWidget {
  final Color color;
  final String material;
  final double size;

  const SpoolWidget({
    super.key,
    required this.color,
    required this.material,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          /// Spool Base
          Image.asset('assets/images/spool_base.png', fit: BoxFit.contain),

          /// Filament Color Layer
          ShaderMask(
            shaderCallback: (bounds) {
              return LinearGradient(
                colors: [color, color],
              ).createShader(bounds);
            },
            blendMode: BlendMode.srcATop,
            child: Image.asset(
              'assets/images/filament_mask.png',
              fit: BoxFit.contain,
            ),
          ),

          /// Filament Shading
          Image.asset(
            'assets/images/filament_shading.png',
            fit: BoxFit.contain,
          ),

          /// Material Overlay
          Image.asset(
            SpoolImageResolver.resolve(material),
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Image.asset(
                SpoolImageResolver.fallback,
                fit: BoxFit.contain,
              );
            },
          ),
        ],
      ),
    );
  }
}
