import 'package:flutter/foundation.dart';

/// Holds which category of a [NetflixAppBar] is open.
///
/// Pass one to `NetflixAppBar.controller` to drive the bar from outside
/// (deep links, a bottom navigation bar, tests...). Without one, the bar
/// creates its own; reach it from below the bar with `NetflixAppBar.of`.
///
/// Ids that do not match any tab are treated as "home".
class NetflixAppBarController extends ChangeNotifier {
  /// Creates a controller, optionally starting on a tab and sub-tab.
  NetflixAppBarController({String? initialTabId, String? initialSubTabId})
    : assert(
        initialSubTabId == null || initialTabId != null,
        'A sub-tab needs a parent tab.',
      ),
      _tabId = initialTabId,
      _subTabId = initialSubTabId;

  String? _tabId;
  String? _subTabId;

  /// The id of the open top-level tab, or `null` on the home page.
  String? get tabId => _tabId;

  /// The id of the open sub-tab, if any.
  String? get subTabId => _subTabId;

  /// Whether no category is open.
  bool get isHome => _tabId == null;

  /// Opens the top-level tab [tabId], closing any open sub-tab.
  void select(String tabId) => _set(tabId, null);

  /// Opens [subTabId] inside the currently open tab.
  ///
  /// Pass [tabId] to open a different parent tab at the same time.
  void selectSubTab(String subTabId, {String? tabId}) {
    final parent = tabId ?? _tabId;
    assert(parent != null, 'Select a tab before selecting a sub-tab.');
    if (parent == null) return;
    _set(parent, subTabId);
  }

  /// Closes every category and goes back to the home page.
  void goHome() => _set(null, null);

  /// Goes one level up: sub-tab → tab → home.
  ///
  /// Returns `false` when already on the home page.
  bool back() {
    if (_subTabId != null) {
      _set(_tabId, null);
      return true;
    }
    if (_tabId != null) {
      _set(null, null);
      return true;
    }
    return false;
  }

  void _set(String? tabId, String? subTabId) {
    if (tabId == _tabId && subTabId == _subTabId) return;
    _tabId = tabId;
    _subTabId = subTabId;
    notifyListeners();
  }
}
