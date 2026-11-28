import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netflix_appbar/netflix_appbar.dart';

Widget _page(String name) => ListView(
  key: PageStorageKey(name),
  children: [
    Text('$name page'),
    for (var i = 0; i < 60; i++) SizedBox(height: 40, child: Text('$name $i')),
  ],
);

Widget _app({
  NetflixAppBarController? controller,
  NetflixSelectionChanged? onSelectionChanged,
  NetflixTabCallback? onCategories,
}) {
  return MaterialApp(
    home: NetflixAppBar(
      controller: controller,
      onSelectionChanged: onSelectionChanged,
      titleBuilder: (context, tab) => Text('Title: ${tab?.label ?? 'Home'}'),
      homeBuilder: (_) => _page('home'),
      tabs: [
        NetflixTab(
          id: 'tv',
          label: 'TV Shows',
          builder: (_) => _page('tv'),
          subTabs: [
            NetflixTab(
              id: 'tv-drama',
              label: 'Dramas',
              builder: (_) => _page('drama'),
            ),
          ],
        ),
        NetflixTab(
          id: 'movies',
          label: 'Movies',
          builder: (_) => _page('movies'),
        ),
        NetflixTab(
          id: 'categories',
          label: 'Categories',
          showDropdownIcon: true,
          onPressed: onCategories ?? (_) {},
        ),
      ],
    ),
  );
}

/// Whether [text] is laid out with a non-zero width (i.e. not collapsed).
bool _isRevealed(WidgetTester tester, String text) =>
    tester
        .getSize(
          find
              .ancestor(of: find.text(text), matching: find.byType(ClipRect))
              .first,
        )
        .width >
    1;

void main() {
  testWidgets('shows the home page and every top-level chip', (tester) async {
    await tester.pumpWidget(_app());

    expect(find.text('home page'), findsOneWidget);
    expect(find.text('Title: Home'), findsOneWidget);
    for (final label in ['TV Shows', 'Movies', 'Categories']) {
      expect(_isRevealed(tester, label), isTrue, reason: label);
    }
    expect(_isRevealed(tester, 'Dramas'), isFalse);
    expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsOneWidget);
  });

  testWidgets('tapping a chip opens its page and morphs the row', (
    tester,
  ) async {
    NetflixTab? changedTo;
    await tester.pumpWidget(
      _app(onSelectionChanged: (tab, _) => changedTo = tab),
    );

    await tester.tap(find.text('TV Shows'));
    await tester.pumpAndSettle();

    expect(changedTo?.id, 'tv');
    expect(find.text('tv page'), findsOneWidget);
    expect(find.text('home page'), findsNothing);
    expect(find.text('Title: TV Shows'), findsOneWidget);
    expect(_isRevealed(tester, 'Movies'), isFalse);
    expect(_isRevealed(tester, 'Dramas'), isTrue);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
  });

  testWidgets('sub-tabs switch the page and back walks up', (tester) async {
    final controller = NetflixAppBarController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(controller: controller));

    await tester.tap(find.text('TV Shows'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dramas'));
    await tester.pumpAndSettle();

    expect(controller.subTabId, 'tv-drama');
    expect(find.text('drama page'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('tv page'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(controller.isHome, isTrue);
    expect(find.text('home page'), findsOneWidget);
  });

  testWidgets('the close chip goes back home', (tester) async {
    await tester.pumpWidget(_app());

    await tester.tap(find.text('Movies'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(find.text('home page'), findsOneWidget);
    expect(_isRevealed(tester, 'TV Shows'), isTrue);
  });

  testWidgets('action chips run onPressed without changing page', (
    tester,
  ) async {
    BuildContext? pressedContext;
    await tester.pumpWidget(
      _app(onCategories: (context) => pressedContext = context),
    );

    await tester.tap(find.text('Categories'));
    await tester.pumpAndSettle();

    expect(pressedContext, isNotNull);
    expect(NetflixAppBar.of(pressedContext!).isHome, isTrue);
    expect(find.text('home page'), findsOneWidget);
  });

  testWidgets('an external controller drives the bar', (tester) async {
    final controller = NetflixAppBarController(initialTabId: 'movies');
    addTearDown(controller.dispose);
    await tester.pumpWidget(_app(controller: controller));
    expect(find.text('movies page'), findsOneWidget);

    controller.goHome();
    await tester.pumpAndSettle();
    expect(find.text('home page'), findsOneWidget);
  });

  testWidgets('the title row hides on scroll down and returns on scroll up', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    final title = find.text('Title: Home');
    final restingTop = tester.getTopLeft(title).dy;

    await tester.drag(find.text('home 5'), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(title).dy, lessThan(restingTop));

    await tester.drag(find.text('home 15'), const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(title).dy, restingTop);
  });

  test('controller.back walks sub-tab → tab → home', () {
    final controller = NetflixAppBarController(
      initialTabId: 'tv',
      initialSubTabId: 'x',
    );
    addTearDown(controller.dispose);
    expect(controller.back(), isTrue);
    expect(controller.subTabId, isNull);
    expect(controller.back(), isTrue);
    expect(controller.isHome, isTrue);
    expect(controller.back(), isFalse);
  });
}
