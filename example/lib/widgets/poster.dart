import 'package:flutter/material.dart';

import '../catalog.dart';

/// Generated key art: a diagonal gradient, a soft light source and the title.
class Poster extends StatelessWidget {
  const Poster({
    super.key,
    required this.show,
    this.radius = 6,
    this.titleSize = 15,
    this.showTitle = true,
  });

  final Show show;
  final double radius;
  final double titleSize;

  /// Hide the painted title when the caller lays out its own.
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final [dark, light] = show.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [light, dark, Colors.black],
            stops: const [0, 0.6, 1],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.6, -0.5),
                  radius: 0.9,
                  colors: [
                    Colors.white.withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            if (showTitle)
              Padding(
                padding: EdgeInsets.all(titleSize * 0.6),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    show.title.toUpperCase(),
                    maxLines: 3,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: titleSize,
                      height: 0.95,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                      shadows: const [Shadow(blurRadius: 12)],
                    ),
                  ),
                ),
              ),
            if (show.isSeries)
              Positioned(
                top: titleSize * 0.5,
                left: titleSize * 0.5,
                child: Text(
                  'SERIES',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: titleSize * 0.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
