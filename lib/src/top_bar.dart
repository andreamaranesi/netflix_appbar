import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'netflix_app_bar_style.dart';
import 'netflix_tab.dart';

/// The bar drawn by `NetflixAppBar`: a collapsible title row over a pinned
/// chip row, on a background that goes from a tint gradient to frosted glass.
class NetflixTopBar extends StatelessWidget implements PreferredSizeWidget {
  /// Creates the bar. Internal to the package.
  const NetflixTopBar({
    super.key,
    required this.style,
    required this.collapse,
    required this.scrim,
    required this.tint,
    required this.duration,
    required this.chips,
    this.title,
    this.leading,
    this.actions = const [],
  });

  /// Visual configuration.
  final NetflixAppBarStyle style;

  /// 0 = title row shown, 1 = title row hidden.
  final Animation<double> collapse;

  /// 0 = tint gradient, 1 = frosted bar.
  final Animation<double> scrim;

  /// The colour of the top gradient.
  final Color tint;

  /// Motion duration (zero when animations are disabled).
  final Duration duration;

  /// The chip row.
  final Widget chips;

  /// The title, keyed by the open tab so it cross-fades.
  final Widget? title;

  /// Widget before the title.
  final Widget? leading;

  /// Widgets after the title.
  final List<Widget> actions;

  @override
  Size get preferredSize => Size.fromHeight(style.height);

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final foreground = style.foregroundColor;

    final titleRow = SizedBox(
      height: style.titleBarHeight,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: style.horizontalPadding,
          end: style.horizontalPadding - 8,
        ),
        child: Row(
          children: [
            if (leading case final leading?) ...[
              leading,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: DefaultTextStyle(
                style: style.titleTextStyle.copyWith(color: foreground),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                child: Semantics(
                  header: true,
                  child: AnimatedSwitcher(
                    duration: duration,
                    switchInCurve: style.transitionCurve,
                    layoutBuilder: (current, previous) => Stack(
                      alignment: AlignmentDirectional.centerStart,
                      children: [...previous, ?current],
                    ),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0.06, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: title ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );

    final chipRow = SizedBox(height: style.chipBarHeight, child: chips);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: IconTheme.merge(
        data: IconThemeData(color: foreground, size: 26),
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: tint),
          duration: duration,
          curve: style.transitionCurve,
          builder: (context, tint, _) => AnimatedBuilder(
            animation: Listenable.merge([collapse, scrim]),
            builder: (context, _) {
              final hidden = collapse.value * style.titleBarHeight;
              return Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height: topInset + style.height - hidden,
                  child: _BarBackground(
                    style: style,
                    tint: tint ?? style.backgroundColor,
                    scrim: scrim.value,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: topInset),
                        // Slides up under the status bar while it fades.
                        ClipRect(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            heightFactor: 1 - collapse.value,
                            child: Opacity(
                              opacity: (1 - collapse.value * 1.6).clamp(
                                0.0,
                                1.0,
                              ),
                              child: titleRow,
                            ),
                          ),
                        ),
                        chipRow,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BarBackground extends StatelessWidget {
  const _BarBackground({
    required this.style,
    required this.tint,
    required this.scrim,
    required this.child,
  });

  final NetflixAppBarStyle style;
  final Color tint;
  final double scrim;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // At rest: the tint fades down into the page so icons stay legible on
    // bright artwork. Scrolled: a frosted, near-opaque bar.
    final gradient = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            tint.withValues(alpha: 0.95),
            tint.withValues(alpha: 0.6),
            tint.withValues(alpha: 0),
          ],
          stops: const [0, 0.55, 1],
        ),
      ),
    );
    final bar = ColoredBox(
      color: style.barColor.withValues(alpha: style.barColor.a * scrim),
    );

    Widget background = Stack(
      fit: StackFit.expand,
      children: [
        Opacity(opacity: 1 - scrim, child: gradient),
        bar,
      ],
    );

    if (style.blurSigma > 0 && scrim > 0) {
      final sigma = style.blurSigma * scrim;
      background = ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: background,
        ),
      );
    }

    return Stack(fit: StackFit.expand, children: [background, child]);
  }
}

/// The pinned chip row. On the home page it shows every tab; once a tab is
/// open it morphs into `✕  <tab>  <sub-tabs>`: the other chips collapse,
/// letting the selected one glide into place next to the close button.
class NetflixChipRow extends StatelessWidget {
  /// Creates the chip row. Internal to the package.
  const NetflixChipRow({
    super.key,
    required this.style,
    required this.duration,
    required this.tabs,
    required this.selected,
    required this.selectedSubTab,
    required this.onClose,
    required this.onTap,
  });

  /// Visual configuration.
  final NetflixAppBarStyle style;

  /// Motion duration.
  final Duration duration;

  /// Top-level tabs.
  final List<NetflixTab> tabs;

  /// The open tab, if any.
  final NetflixTab? selected;

  /// The open sub-tab, if any.
  final NetflixTab? selectedSubTab;

  /// Called by the close chip.
  final VoidCallback onClose;

  /// Called when a chip is tapped.
  final void Function(
    BuildContext context,
    NetflixTab tab, {
    NetflixTab? parent,
  })
  onTap;

  @override
  Widget build(BuildContext context) {
    final isHome = selected == null;
    const gap = 8.0;

    Widget reveal({required bool visible, required Widget child}) => _Reveal(
      visible: visible,
      duration: duration,
      curve: style.transitionCurve,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: gap),
        child: child,
      ),
    );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: style.horizontalPadding - 2),
      child: Row(
        children: [
          reveal(
            visible: !isHome,
            child: _CloseChip(style: style, onPressed: onClose),
          ),
          for (final tab in tabs)
            reveal(
              visible: isHome || tab.id == selected!.id,
              child: _Chip(
                style: style,
                duration: duration,
                tab: tab,
                selected: tab.id == selected?.id && selectedSubTab == null,
                highlighted: tab.id == selected?.id,
                onTap: () => onTap(context, tab),
              ),
            ),
          for (final tab in tabs)
            for (final sub in tab.subTabs)
              reveal(
                visible: tab.id == selected?.id,
                child: _Chip(
                  style: style,
                  duration: duration,
                  tab: sub,
                  selected: sub.id == selectedSubTab?.id,
                  highlighted: sub.id == selectedSubTab?.id,
                  onTap: () => onTap(context, sub, parent: tab),
                ),
              ),
        ],
      ),
    );
  }
}

/// Grows/shrinks its child horizontally while fading it, so neighbours slide
/// smoothly instead of jumping.
class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.visible,
    required this.duration,
    required this.curve,
    required this.child,
  });

  final bool visible;
  final Duration duration;
  final Curve curve;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: ExcludeSemantics(
        excluding: !visible,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: visible ? 1 : 0),
          duration: duration,
          curve: curve,
          child: child,
          builder: (context, t, child) => ClipRect(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: t,
              child: Opacity(
                // Fade faster than the size changes, like the real app.
                opacity: Curves.easeIn.transform(t),
                child: Transform.scale(
                  scale: 0.9 + 0.1 * t,
                  alignment: AlignmentDirectional.centerStart.resolve(
                    Directionality.of(context),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.style,
    required this.duration,
    required this.tab,
    required this.selected,
    required this.highlighted,
    required this.onTap,
  });

  final NetflixAppBarStyle style;
  final Duration duration;
  final NetflixTab tab;

  /// Whether the chip's page is the visible one.
  final bool selected;

  /// Whether to paint the chip filled (selected, or parent of the selection).
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = style.foregroundColor;
    final shape = StadiumBorder(
      side: BorderSide(
        color: highlighted
            ? style.selectedChipBorderColor
            : style.chipBorderColor,
      ),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: tab.semanticLabel ?? tab.label,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: duration,
        curve: style.transitionCurve,
        height: style.chipHeight,
        decoration: ShapeDecoration(
          shape: shape,
          color: highlighted
              ? style.selectedChipColor
              : style.selectedChipColor.withValues(alpha: 0),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: 14,
                end: tab.showDropdownIcon ? 8 : 14,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tab.label,
                    style: style.chipTextStyle.copyWith(color: foreground),
                  ),
                  if (tab.showDropdownIcon)
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: foreground,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CloseChip extends StatelessWidget {
  const _CloseChip({required this.style, required this.onPressed});

  final NetflixAppBarStyle style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final size = style.chipHeight;
    return Tooltip(
      message: MaterialLocalizations.of(context).closeButtonTooltip,
      child: Semantics(
        button: true,
        child: Material(
          type: MaterialType.transparency,
          shape: CircleBorder(side: BorderSide(color: style.chipBorderColor)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onPressed();
            },
            child: SizedBox.square(
              dimension: size,
              child: Icon(
                Icons.close_rounded,
                size: 20,
                color: style.foregroundColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
