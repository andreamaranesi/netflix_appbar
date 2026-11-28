## 2.0.0

A full rewrite for modern Flutter (3.32+, Dart 3.8+).

* **Breaking:** new declarative API: `NetflixTab` replaces `DrTextTransitionTitleObject`, and `homeBuilder`/`tabs`/`subTabs` replace `titles`/`newTitles`. See the migration table in the README.
* **Breaking:** removed the static singleton (`getInstance`, `getContext`, `notify`, `goBack`, `platformVersion`). Use `NetflixAppBarController` and `NetflixAppBar.of(context)` instead.
* **Breaking:** now a pure Dart package. The platform channels and the Android/iOS/Windows/web plugin code are gone, along with the `page_transition` and `after_layout` dependencies.
* Netflix-style chip row that morphs into `✕  Tab  Sub-tab ▾`.
* The title row collapses on scroll and snaps; the chip row stays pinned.
* Tint gradient that turns into a frosted bar while scrolling, with a tint per tab.
* Staggered fade/slide page transitions, without replacing the route.
* `PopScope` back handling (supports Android predictive back).
* Respects "reduce motion", adds semantics, haptics and RTL-aware layout.
* `NetflixAppBarStyle` for theming.
* New example app and widget tests.

## 1.0.0
Added Null Safety and Windows/Linux/Macos Support

## 0.0.5
Added mainAxisAlignment attribute to NetflixAppBar class.

## 0.0.4
Added getContext() static function. New example in which i use the overrideAction attribute.

## 0.0.3
Changes to increase pub points

## 0.0.2
Changes in the readme file

## 0.0.1
First release
