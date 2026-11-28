# netflix_appbar

A Netflix-style app bar for Flutter.

<img src="https://raw.githubusercontent.com/andreamaranesi/netflix_appbar/master/netflix_appbar.png" width="320" alt="Netflix AppBar example" />

- **Collapsing title row**: slides away while scrolling down, comes back on scroll up, and snaps so it's never left half-way.
- **Pinned category chips**: tap one and the row morphs into `✕  TV Shows  All Categories ▾`. The other chips collapse, so the selected one slides into place next to the close button.
- **Tint-aware background**: at the top, a gradient tinted with the hero artwork's colour. Once content scrolls under it, a frosted, near-opaque bar.
- **Smooth page changes**: the old page fades out, then the new one fades in and settles.
- **Back navigation**: system back (including Android predictive back) walks sub-tab → tab → home.
- **Pure Dart**: no platform channels, so it works everywhere Flutter runs. It respects "reduce motion" and exposes semantics for screen readers.

## Install

```yaml
dependencies:
  netflix_appbar: ^2.0.0
```

## Usage

```dart
import 'package:netflix_appbar/netflix_appbar.dart';

NetflixAppBar(
  leading: Image.asset('assets/logo.png', width: 30),
  titleBuilder: (context, tab) => Text(tab?.label ?? 'For You'),
  actions: [
    IconButton(icon: const Icon(Icons.cast_rounded), onPressed: () {}),
    IconButton(icon: const Icon(Icons.search_rounded), onPressed: () {}),
  ],
  homeTint: const Color(0xFF7A4B12),
  homeBuilder: (context) => const HomePage(),
  tabs: [
    NetflixTab(
      id: 'tv',
      label: 'TV Shows',
      tint: const Color(0xFF3B1F5C),
      builder: (context) => const TvPage(),
      subTabs: [
        NetflixTab(
          id: 'tv-genres',
          label: 'All Categories',
          showDropdownIcon: true,
          onPressed: (context) => showGenres(context),
        ),
      ],
    ),
    NetflixTab(id: 'movies', label: 'Movies', builder: (context) => const MoviesPage()),
    NetflixTab(
      id: 'categories',
      label: 'Categories',
      showDropdownIcon: true,
      onPressed: (context) => showGenres(context),
    ),
  ],
)
```

Pages are drawn **behind** the bar, so a hero image can run under it. The bar height is added to `MediaQuery.paddingOf(context).top`. A `ListView` or `SafeArea` starts right below the bar, and a `CustomScrollView` can use that padding however it likes.

The bar follows the first vertical scrollable of each page, so there is no controller to wire up. Give each page's scroll view a `PageStorageKey` to keep its offset when you come back to it.

### `NetflixTab`

| Property           | Description                                                                 |
| ------------------ | --------------------------------------------------------------------------- |
| `id`               | Unique, stable id. Used by the controller and to key the page transition.   |
| `label`            | Chip text.                                                                  |
| `builder`          | Page shown when the tab is selected.                                        |
| `onPressed`        | Makes the chip a button (e.g. open a genre picker) instead of a page.        |
| `subTabs`          | Chips revealed next to this tab once it is selected.                        |
| `showDropdownIcon` | Adds a ▾ after the label.                                                   |
| `tint`             | Colour of the top gradient while this tab is shown.                         |

### `NetflixAppBar`

| Property             | Description                                                     |
| -------------------- | --------------------------------------------------------------- |
| `homeBuilder`        | Page shown when no tab is open.                                 |
| `tabs`               | Top-level chips.                                                |
| `titleBuilder`       | Title for the open tab (`null` = home). Changes cross-fade.     |
| `leading`, `actions` | Logo and icon buttons of the title row.                         |
| `controller`         | Optional `NetflixAppBarController` to drive the selection.      |
| `style`              | `NetflixAppBarStyle`: colours, sizes, blur, motion.             |
| `homeTint`           | Top gradient colour on the home page.                           |
| `hideTitleOnScroll`  | Whether the title row hides on scroll (default `true`).         |
| `onSelectionChanged` | Called with the new `(tab, subTab)`.                            |
| `bottomNavigationBar`| Forwarded to the underlying `Scaffold`.                         |

### Controlling the bar

```dart
final controller = NetflixAppBarController();

controller.select('tv');               // open a tab
controller.selectSubTab('tv-drama');   // open a sub-tab of the current tab
controller.back();                     // sub-tab → tab → home
controller.goHome();
```

From any widget below the bar, `NetflixAppBar.of(context)` returns the controller and rebuilds the widget when the selection changes.

### Styling

```dart
NetflixAppBar(
  style: const NetflixAppBarStyle().copyWith(
    blurSigma: 0,                                   // no frosted glass
    transitionDuration: const Duration(milliseconds: 300),
    chipTextStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
  ),
  ...
)
```

## Migrating from 1.x

Version 2 is a rewrite. The ideas are the same, but the API is now declarative:

| 1.x                                                  | 2.x                                                        |
| ---------------------------------------------------- | ---------------------------------------------------------- |
| `DrTextTransitionTitleObject(name, heroTag, widget)` | `NetflixTab(id:, label:, builder:)`                        |
| `titles[0]` is the current page                      | `homeBuilder` + `tabs`                                      |
| `newTitles`                                          | `subTabs`                                                   |
| `overrideAction` / `personalized`                    | `onPressed` / `showDropdownIcon`                            |
| `NetflixAppBar.goBack()`                             | `controller.back()` or system back                          |
| `NetflixAppBar.getInstance()` / `getContext()`       | `NetflixAppBar.of(context)`, or `onPressed`'s `context`     |
| `onScreenChange`                                     | `onSelectionChanged`                                        |
| `dumping`, `pinned`                                  | `hideTitleOnScroll`                                         |
| `appBarColor`, `maxOpacity`, `initialOpacity`        | `NetflixAppBarStyle.barColor`, `homeTint`, `NetflixTab.tint` |
| `page_transition`, `after_layout` dependencies       | none                                                        |

Navigation no longer replaces the route on every tap. The whole bar is one widget, so state above it survives tab changes.

## Example

The `example/` app recreates the Netflix home: a tinted hero card, a Top 10 rail, a genre picker and a bottom navigation bar. Its artwork is generated, so it needs no network.

```bash
cd example && flutter run
```

## License

MIT, see [LICENSE](LICENSE). Not affiliated with Netflix, Inc.
