import 'package:flutter/material.dart';
import 'package:netflix_appbar/netflix_appbar.dart';

import 'catalog.dart';
import 'widgets/browse_page.dart';
import 'widgets/genre_picker.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Netflix AppBar',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE50914),
          brightness: Brightness.dark,
          surface: Colors.black,
        ),
        scaffoldBackgroundColor: Colors.black,
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(42),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = NetflixAppBarController();

  /// The genre picked inside each tab, `null` for "All Categories".
  final _genres = <String, String?>{};
  int _navIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickGenre(BuildContext context, String tabId) async {
    final picked = await showGenrePicker(context, selected: _genres[tabId]);
    if (picked == null || !mounted) return;
    if (picked.isEmpty) {
      // "Home" closes the category, like in the real app.
      _controller.goHome();
      return;
    }
    setState(() => _genres[tabId] = picked);
    _controller.select(tabId);
  }

  /// Tints the bar with the hero artwork of each page.
  static Color _tintFor(String seed) =>
      Color.lerp(showsFor(seed).first.colors.last, Colors.black, 0.35)!;

  Widget _page(String tabId, {bool series = false}) {
    final seed = '$tabId-${_genres[tabId] ?? 'all'}';
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: BrowsePage(key: ValueKey(seed), seed: seed, series: series),
    );
  }

  NetflixTab _genreChip(String tabId) => NetflixTab(
    id: '$tabId-genre',
    label: _genres[tabId] ?? 'All Categories',
    showDropdownIcon: true,
    onPressed: (context) => _pickGenre(context, tabId),
  );

  @override
  Widget build(BuildContext context) {
    return NetflixAppBar(
      controller: _controller,
      homeTint: _tintFor('home-all'),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.asset('assets/images/logo.png', width: 30, height: 30),
      ),
      titleBuilder: (context, tab) => Text(tab?.label ?? 'For You'),
      actions: [
        IconButton(
          tooltip: 'Cast',
          icon: const Icon(Icons.cast_rounded),
          onPressed: () {},
        ),
        IconButton(
          tooltip: 'Downloads',
          icon: const Icon(Icons.file_download_outlined),
          onPressed: () {},
        ),
        IconButton(
          tooltip: 'Search',
          icon: const Icon(Icons.search_rounded),
          onPressed: () {},
        ),
      ],
      homeBuilder: (_) => _page('home'),
      tabs: [
        NetflixTab(
          id: 'tv',
          label: 'TV Shows',
          tint: _tintFor('tv-${_genres['tv'] ?? 'all'}'),
          builder: (_) => _page('tv', series: true),
          subTabs: [_genreChip('tv')],
        ),
        NetflixTab(
          id: 'movies',
          label: 'Movies',
          tint: _tintFor('movies-${_genres['movies'] ?? 'all'}'),
          builder: (_) => _page('movies'),
          subTabs: [_genreChip('movies')],
        ),
        NetflixTab(
          id: 'categories',
          label: 'Categories',
          showDropdownIcon: true,
          onPressed: (context) => _pickGenre(context, 'movies'),
        ),
      ],
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: const Color(0xF2121212),
          indicatorColor: Colors.transparent,
          height: 64,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: states.contains(WidgetState.selected)
                  ? Colors.white
                  : Colors.white54,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? Colors.white
                  : Colors.white54,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _navIndex,
          onDestinationSelected: (i) => setState(() => _navIndex = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.video_library_outlined),
              selectedIcon: Icon(Icons.video_library_rounded),
              label: 'New & Hot',
            ),
            NavigationDestination(
              icon: Icon(Icons.account_circle_outlined),
              selectedIcon: Icon(Icons.account_circle),
              label: 'My List',
            ),
          ],
        ),
      ),
    );
  }
}
