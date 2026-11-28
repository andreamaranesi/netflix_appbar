import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'netflix_app_bar_controller.dart';
import 'netflix_app_bar_style.dart';
import 'netflix_tab.dart';
import 'top_bar.dart';

/// Builds the title of the bar for the open [tab] (`null` on the home page).
typedef NetflixTitleBuilder =
    Widget Function(BuildContext context, NetflixTab? tab);

/// Called when the open tab or sub-tab changes.
typedef NetflixSelectionChanged =
    void Function(NetflixTab? tab, NetflixTab? subTab);

/// A full-screen scaffold with a Netflix-style app bar.
///
/// ```dart
/// NetflixAppBar(
///   titleBuilder: (context, tab) => Text(tab?.label ?? 'For You'),
///   actions: [IconButton(icon: const Icon(Icons.search), onPressed: () {})],
///   homeBuilder: (context) => const HomePage(),
///   tabs: [
///     NetflixTab(id: 'tv', label: 'TV Shows', builder: (_) => const TvPage()),
///     NetflixTab(id: 'movies', label: 'Movies', builder: (_) => const MoviesPage()),
///     NetflixTab(
///       id: 'categories',
///       label: 'Categories',
///       showDropdownIcon: true,
///       onPressed: (context) => showCategories(context),
///     ),
///   ],
/// )
/// ```
///
/// Pages are laid out behind the bar, so a hero image can run under it. The
/// bar height is added to `MediaQuery.paddingOf(context).top` for the pages.
///
/// The bar reacts to the first vertical scrollable of the page: the title row
/// hides while scrolling down and comes back on scroll up, and the background
/// turns into a frosted dark bar.
class NetflixAppBar extends StatefulWidget {
  /// Creates a Netflix-style scaffold.
  const NetflixAppBar({
    super.key,
    required this.homeBuilder,
    required this.tabs,
    this.titleBuilder,
    this.leading,
    this.actions = const [],
    this.controller,
    this.style = const NetflixAppBarStyle(),
    this.homeTint,
    this.hideTitleOnScroll = true,
    this.onSelectionChanged,
    this.bottomNavigationBar,
  });

  /// Builds the page shown when no tab is open.
  final WidgetBuilder homeBuilder;

  /// The top-level category chips.
  final List<NetflixTab> tabs;

  /// Builds the title for the open tab. Title changes cross-fade.
  final NetflixTitleBuilder? titleBuilder;

  /// A widget before the title, typically a logo.
  final Widget? leading;

  /// Widgets after the title, typically cast, downloads and search buttons.
  final List<Widget> actions;

  /// Drives the open tab. When `null`, the bar owns one.
  final NetflixAppBarController? controller;

  /// Colours, sizes and motion of the bar.
  final NetflixAppBarStyle style;

  /// The colour tinting the top gradient on the home page, usually picked
  /// from the hero artwork. Defaults to [NetflixAppBarStyle.backgroundColor].
  final Color? homeTint;

  /// Whether the title row slides away while scrolling down.
  final bool hideTitleOnScroll;

  /// Called after the open tab or sub-tab changes.
  final NetflixSelectionChanged? onSelectionChanged;

  /// An optional bottom navigation bar, forwarded to the [Scaffold].
  final Widget? bottomNavigationBar;

  /// The controller of the closest [NetflixAppBar].
  ///
  /// Widgets calling this rebuild when the open tab changes.
  static NetflixAppBarController of(BuildContext context) {
    final controller = maybeOf(context);
    assert(controller != null, 'No NetflixAppBar found in context.');
    return controller!;
  }

  /// Like [of], but returns `null` when there is no [NetflixAppBar] above.
  static NetflixAppBarController? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_NetflixAppBarScope>()
      ?.notifier;

  @override
  State<NetflixAppBar> createState() => _NetflixAppBarState();
}

class _NetflixAppBarState extends State<NetflixAppBar>
    with TickerProviderStateMixin {
  NetflixAppBarController? _ownController;

  /// 0 = title row fully shown, 1 = title row hidden.
  late final AnimationController _collapse = AnimationController(vsync: this);

  /// 0 = transparent tint gradient, 1 = opaque frosted bar.
  late final AnimationController _scrim = AnimationController(vsync: this);

  NetflixAppBarController get _controller =>
      widget.controller ?? (_ownController ??= NetflixAppBarController());

  NetflixTab? get _tab => _find(widget.tabs, _controller.tabId);

  NetflixTab? get _subTab => _find(_tab?.subTabs, _controller.subTabId);

  NetflixTab? _shownTab;
  NetflixTab? _shownSubTab;

  @override
  void initState() {
    super.initState();
    assert(_debugCheckUniqueIds());
    _controller.addListener(_handleSelectionChange);
    _shownTab = _tab;
    _shownSubTab = _subTab;
  }

  @override
  void didUpdateWidget(NetflixAppBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    assert(_debugCheckUniqueIds());
    if (widget.controller != oldWidget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(
        _handleSelectionChange,
      );
      if (widget.controller != null) {
        _ownController?.dispose();
        _ownController = null;
      }
      _controller.addListener(_handleSelectionChange);
    }
    _shownTab = _tab;
    _shownSubTab = _subTab;
  }

  @override
  void dispose() {
    _controller.removeListener(_handleSelectionChange);
    _ownController?.dispose();
    _collapse.dispose();
    _scrim.dispose();
    super.dispose();
  }

  bool _debugCheckUniqueIds() {
    final ids = <String>{};
    for (final tab in [
      ...widget.tabs,
      for (final t in widget.tabs) ...t.subTabs,
    ]) {
      assert(ids.add(tab.id), 'Duplicate NetflixTab id "${tab.id}".');
    }
    return true;
  }

  static NetflixTab? _find(List<NetflixTab>? tabs, String? id) {
    if (tabs == null || id == null) return null;
    for (final tab in tabs) {
      if (tab.id == id && tab.isSelectable) return tab;
    }
    return null;
  }

  Duration get _duration => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : widget.style.transitionDuration;

  void _handleSelectionChange() {
    final tab = _tab;
    final subTab = _subTab;
    if (tab == _shownTab && subTab == _shownSubTab) return;
    setState(() {
      _shownTab = tab;
      _shownSubTab = subTab;
    });
    // A new page starts at the top: bring the full bar back.
    _collapse.animateTo(0, duration: _duration, curve: Curves.easeOutCubic);
    _scrim.animateTo(0, duration: _duration, curve: Curves.easeOutCubic);
    widget.onSelectionChanged?.call(tab, subTab);
  }

  void _handleChipTap(
    BuildContext context,
    NetflixTab tab, {
    NetflixTab? parent,
  }) {
    HapticFeedback.selectionClick();
    if (tab.onPressed case final onPressed?) {
      onPressed(context);
    } else if (parent == null) {
      _controller.select(tab.id);
    } else {
      _controller.selectSubTab(tab.id, tabId: parent.id);
    }
  }

  bool _handleScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    final style = widget.style;
    final pixels =
        notification.metrics.pixels - notification.metrics.minScrollExtent;

    _scrim.value = (pixels / style.scrimFadeExtent).clamp(0.0, 1.0);

    if (!widget.hideTitleOnScroll) return false;
    final height = style.titleBarHeight;
    switch (notification) {
      case ScrollUpdateNotification(:final scrollDelta?):
        if (pixels <= 0) {
          _collapse.value = 0;
        } else {
          _collapse.value = (_collapse.value + scrollDelta / height).clamp(
            0.0,
            // Never hide more of the title than what has been scrolled.
            (pixels / height).clamp(0.0, 1.0),
          );
        }
      case ScrollEndNotification():
        // Snap so the title is never left half-way.
        final target = _collapse.value > 0.5 && pixels > height ? 1.0 : 0.0;
        _collapse.animateTo(
          target,
          duration: _duration * 0.5,
          curve: Curves.easeOutCubic,
        );
      default:
        break;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final tab = _shownTab;
    final subTab = _shownSubTab;
    final page = subTab ?? tab;
    final duration = _duration;
    final tint =
        subTab?.tint ?? tab?.tint ?? widget.homeTint ?? style.backgroundColor;

    return _NetflixAppBarScope(
      controller: _controller,
      child: PopScope(
        canPop: _controller.isHome,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _controller.back();
        },
        child: Scaffold(
          backgroundColor: style.backgroundColor,
          extendBodyBehindAppBar: true,
          bottomNavigationBar: widget.bottomNavigationBar,
          appBar: NetflixTopBar(
            style: style,
            collapse: _collapse,
            scrim: _scrim,
            tint: tint,
            duration: duration,
            leading: widget.leading,
            actions: widget.actions,
            title: widget.titleBuilder == null
                ? null
                : KeyedSubtree(
                    key: ValueKey(tab?.id),
                    child: Builder(
                      builder: (context) => widget.titleBuilder!(context, tab),
                    ),
                  ),
            chips: NetflixChipRow(
              style: style,
              duration: duration,
              tabs: widget.tabs,
              selected: tab,
              selectedSubTab: subTab,
              onClose: _controller.goHome,
              onTap: _handleChipTap,
            ),
          ),
          body: NotificationListener<ScrollNotification>(
            onNotification: _handleScroll,
            child: AnimatedSwitcher(
              duration: duration,
              // The old page leaves quickly, the new one settles in after it.
              switchInCurve: Interval(0.3, 1, curve: style.transitionCurve),
              switchOutCurve: const Interval(0.6, 1, curve: Curves.easeIn),
              layoutBuilder: (current, previous) => Stack(
                fit: StackFit.expand,
                children: [...previous, ?current],
              ),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.015),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey(page?.id),
                child: Builder(builder: page?.builder ?? widget.homeBuilder),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NetflixAppBarScope extends InheritedNotifier<NetflixAppBarController> {
  const _NetflixAppBarScope({
    required NetflixAppBarController controller,
    required super.child,
  }) : super(notifier: controller);
}
