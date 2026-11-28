import 'package:flutter/material.dart';

/// Visual configuration of a [NetflixAppBar].
///
/// The defaults follow the current Netflix mobile app.
@immutable
class NetflixAppBarStyle {
  /// Creates a style. Every value has a Netflix-like default.
  const NetflixAppBarStyle({
    this.backgroundColor = Colors.black,
    this.barColor = const Color(0xE6141414),
    this.foregroundColor = Colors.white,
    this.chipBorderColor = const Color(0x8CFFFFFF),
    this.selectedChipColor = const Color(0x33FFFFFF),
    this.selectedChipBorderColor = Colors.white,
    this.titleTextStyle = const TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
    this.chipTextStyle = const TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
    ),
    this.titleBarHeight = 56,
    this.chipBarHeight = 52,
    this.chipHeight = 34,
    this.horizontalPadding = 16,
    this.blurSigma = 24,
    this.scrimFadeExtent = 160,
    this.transitionDuration = const Duration(milliseconds: 420),
    this.transitionCurve = Curves.easeOutCubic,
  });

  /// The colour behind the pages.
  final Color backgroundColor;

  /// The bar colour once content has scrolled under it. Use some
  /// transparency so the frosted blur shows through.
  final Color barColor;

  /// The colour of the title, the icons and the chip labels.
  final Color foregroundColor;

  /// The outline of unselected chips.
  final Color chipBorderColor;

  /// The fill of the selected chip.
  final Color selectedChipColor;

  /// The outline of the selected chip.
  final Color selectedChipBorderColor;

  /// The text style of the title row (merged with [foregroundColor]).
  final TextStyle titleTextStyle;

  /// The text style of the chip labels (merged with [foregroundColor]).
  final TextStyle chipTextStyle;

  /// Height of the collapsible title row.
  final double titleBarHeight;

  /// Height of the pinned chip row.
  final double chipBarHeight;

  /// Height of each chip.
  final double chipHeight;

  /// Horizontal padding of both rows.
  final double horizontalPadding;

  /// Sigma of the frosted-glass blur once scrolled. `0` disables the blur.
  final double blurSigma;

  /// Scroll distance, in logical pixels, over which the bar goes from the
  /// tint gradient to [barColor].
  final double scrimFadeExtent;

  /// Duration of the chip morph and of the page cross-fade.
  final Duration transitionDuration;

  /// Curve of the chip morph and of the page cross-fade.
  final Curve transitionCurve;

  /// The total height of the bar, without the status bar.
  double get height => titleBarHeight + chipBarHeight;

  /// Returns a copy of this style with the given fields replaced.
  NetflixAppBarStyle copyWith({
    Color? backgroundColor,
    Color? barColor,
    Color? foregroundColor,
    Color? chipBorderColor,
    Color? selectedChipColor,
    Color? selectedChipBorderColor,
    TextStyle? titleTextStyle,
    TextStyle? chipTextStyle,
    double? titleBarHeight,
    double? chipBarHeight,
    double? chipHeight,
    double? horizontalPadding,
    double? blurSigma,
    double? scrimFadeExtent,
    Duration? transitionDuration,
    Curve? transitionCurve,
  }) {
    return NetflixAppBarStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      barColor: barColor ?? this.barColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      chipBorderColor: chipBorderColor ?? this.chipBorderColor,
      selectedChipColor: selectedChipColor ?? this.selectedChipColor,
      selectedChipBorderColor:
          selectedChipBorderColor ?? this.selectedChipBorderColor,
      titleTextStyle: titleTextStyle ?? this.titleTextStyle,
      chipTextStyle: chipTextStyle ?? this.chipTextStyle,
      titleBarHeight: titleBarHeight ?? this.titleBarHeight,
      chipBarHeight: chipBarHeight ?? this.chipBarHeight,
      chipHeight: chipHeight ?? this.chipHeight,
      horizontalPadding: horizontalPadding ?? this.horizontalPadding,
      blurSigma: blurSigma ?? this.blurSigma,
      scrimFadeExtent: scrimFadeExtent ?? this.scrimFadeExtent,
      transitionDuration: transitionDuration ?? this.transitionDuration,
      transitionCurve: transitionCurve ?? this.transitionCurve,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NetflixAppBarStyle &&
      other.backgroundColor == backgroundColor &&
      other.barColor == barColor &&
      other.foregroundColor == foregroundColor &&
      other.chipBorderColor == chipBorderColor &&
      other.selectedChipColor == selectedChipColor &&
      other.selectedChipBorderColor == selectedChipBorderColor &&
      other.titleTextStyle == titleTextStyle &&
      other.chipTextStyle == chipTextStyle &&
      other.titleBarHeight == titleBarHeight &&
      other.chipBarHeight == chipBarHeight &&
      other.chipHeight == chipHeight &&
      other.horizontalPadding == horizontalPadding &&
      other.blurSigma == blurSigma &&
      other.scrimFadeExtent == scrimFadeExtent &&
      other.transitionDuration == transitionDuration &&
      other.transitionCurve == transitionCurve;

  @override
  int get hashCode => Object.hash(
    backgroundColor,
    barColor,
    foregroundColor,
    chipBorderColor,
    selectedChipColor,
    selectedChipBorderColor,
    titleTextStyle,
    chipTextStyle,
    titleBarHeight,
    chipBarHeight,
    chipHeight,
    horizontalPadding,
    blurSigma,
    scrimFadeExtent,
    transitionDuration,
    transitionCurve,
  );
}
