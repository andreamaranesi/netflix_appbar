import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../catalog.dart';

/// Full-screen genre list over a frosted backdrop, closed by a round ✕ at the
/// bottom, like the "Categories" picker in the Netflix app.
///
/// Returns the picked genre, `''` for "Home", or `null` when dismissed.
Future<String?> showGenrePicker(BuildContext context, {String? selected}) {
  return Navigator.of(context).push<String>(
    PageRouteBuilder(
      opaque: false,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, _, _) => _GenrePicker(selected: selected),
      transitionsBuilder: (context, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    ),
  );
}

class _GenrePicker extends StatelessWidget {
  const _GenrePicker({this.selected});

  final String? selected;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final items = ['Home', 'My List', ...genres];

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
      child: ColoredBox(
        color: Colors.black.withValues(alpha: 0.82),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final item = items[i];
                    final isSelected =
                        item == selected || (selected == null && i == 0);
                    return InkWell(
                      onTap: () => Navigator.pop(context, i == 0 ? '' : item),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          item,
                          textAlign: TextAlign.center,
                          style:
                              (isSelected
                                      ? textTheme.titleLarge
                                      : textTheme.titleMedium)
                                  ?.copyWith(
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.white60,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 24, top: 8),
                child: IconButton.filled(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  iconSize: 30,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    fixedSize: const Size.square(64),
                  ),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
