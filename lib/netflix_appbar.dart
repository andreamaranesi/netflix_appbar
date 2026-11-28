/// A Netflix-style app bar for Flutter.
///
/// The entry point is [NetflixAppBar], a full-screen scaffold with:
///
/// * a title row that slides away while scrolling down and comes back on
///   scroll up,
/// * a pinned row of category chips ([NetflixTab]) that morphs into
///   `✕  Selected  Sub-category ▾` when a category is opened,
/// * a background that goes from a tint gradient to a frosted dark bar
///   as the content scrolls under it,
/// * system back handling that walks back through the opened categories.
library;

export 'src/netflix_app_bar.dart';
export 'src/netflix_app_bar_controller.dart';
export 'src/netflix_app_bar_style.dart';
export 'src/netflix_tab.dart';
