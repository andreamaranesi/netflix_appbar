import 'package:flutter/widgets.dart';

/// Called when a [NetflixTab] that acts as a button is tapped.
///
/// The [context] sits below the [NetflixAppBar], so it can be used to show
/// dialogs, sheets or to look up `NetflixAppBar.of(context)`.
typedef NetflixTabCallback = void Function(BuildContext context);

/// A category chip shown in the [NetflixAppBar] chip row.
///
/// A tab either opens content ([builder]) or acts as a button ([onPressed]),
/// like the "Categories ▾" chip that opens a genre picker.
///
/// Top-level tabs can declare [subTabs]: once the tab is opened, the chip row
/// becomes `✕  <tab>  <subTabs...>`, exactly like the Netflix app.
@immutable
class NetflixTab {
  /// Creates a category chip.
  ///
  /// At least one of [builder] and [onPressed] must be provided. When both are
  /// set, tapping the chip calls [onPressed] and does not open the [builder].
  const NetflixTab({
    required this.id,
    required this.label,
    this.builder,
    this.onPressed,
    this.subTabs = const [],
    this.showDropdownIcon = false,
    this.tint,
    this.semanticLabel,
  }) : assert(
         builder != null || onPressed != null,
         'A NetflixTab needs a builder, an onPressed callback, or both.',
       );

  /// A unique, stable identifier. Used for selection, the controller and as
  /// the key of the content transition.
  final String id;

  /// The text shown on the chip.
  final String label;

  /// Builds the page shown when this tab is selected.
  ///
  /// The page is laid out behind the app bar, and
  /// `MediaQuery.paddingOf(context).top` already accounts for the bar height,
  /// so a `ListView` or `SafeArea` will start right below it.
  final WidgetBuilder? builder;

  /// When set, tapping the chip calls this instead of selecting the tab.
  final NetflixTabCallback? onPressed;

  /// Chips revealed next to this tab once it is selected.
  ///
  /// Only used on top-level tabs.
  final List<NetflixTab> subTabs;

  /// Whether to show a ▾ icon after the label (for dropdown-like chips).
  final bool showDropdownIcon;

  /// The colour tinting the top gradient while this tab is visible.
  ///
  /// Falls back to the parent tab's tint, then to `NetflixAppBar.homeTint`.
  final Color? tint;

  /// An optional accessibility label, defaults to [label].
  final String? semanticLabel;

  /// Whether tapping this chip selects it (as opposed to running [onPressed]).
  bool get isSelectable => onPressed == null;

  @override
  bool operator ==(Object other) =>
      other is NetflixTab &&
      other.id == id &&
      other.label == label &&
      other.builder == builder &&
      other.onPressed == onPressed &&
      other.showDropdownIcon == showDropdownIcon &&
      other.tint == tint &&
      other.semanticLabel == semanticLabel &&
      _listEquals(other.subTabs, subTabs);

  @override
  int get hashCode => Object.hash(
    id,
    label,
    builder,
    onPressed,
    showDropdownIcon,
    tint,
    semanticLabel,
    Object.hashAll(subTabs),
  );

  @override
  String toString() => 'NetflixTab($id, "$label")';
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
