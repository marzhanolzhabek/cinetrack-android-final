import 'package:flutter/material.dart';

/// Local editorial photography: the opening screen does not depend on internet.
class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key, required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 720;
      return ClipRRect(
        borderRadius: BorderRadius.circular(wide ? 32 : 24),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset('assets/hero.jpg', fit: BoxFit.cover,
                alignment: Alignment.centerRight),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: wide
                      ? const [Color(0xFF111222), Color(0xC4111222), Color(0x00111222)]
                      : const [Color(0xFF111222), Color(0xCC111222), Color(0x60111222)],
                    stops: const [0, .55, 1],
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth, minHeight: wide ? 440 : 350),
              child: Padding(
                padding: EdgeInsets.all(wide ? 54 : 24),
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 540 : double.infinity),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CINETRACK', style: const TextStyle(color: Color(0xFFFFD28E),
                          fontWeight: FontWeight.w700, letterSpacing: 3, fontSize: 13)),
                        const SizedBox(height: 18),
                        Text('Tonight\nstarts here.',
                          style: TextStyle(color: Colors.white, fontSize: wide ? 60 : 39,
                            fontWeight: FontWeight.w800,
                            height: 1.03, letterSpacing: -1.4)),
                        const SizedBox(height: 16),
                        const Text('Discover remarkable series, save your favorites and plan your next cinema night.',
                          style: TextStyle(color: Color(0xFFF5EDE8), fontSize: 16, height: 1.45)),
                        const SizedBox(height: 26),
                        Wrap(spacing: 12, runSpacing: 12, children: [
                          FilledButton.icon(
                            onPressed: onExplore,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFFFD28E),
                              foregroundColor: const Color(0xFF21182D),
                              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16)),
                            icon: const Icon(Icons.play_circle_outline_rounded),
                            label: const Text('Find a series'),
                          ),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
