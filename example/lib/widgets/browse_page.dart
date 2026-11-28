import 'package:flutter/material.dart';

import '../catalog.dart';
import 'poster.dart';

/// A browse page: a hero card followed by horizontal rails.
class BrowsePage extends StatelessWidget {
  const BrowsePage({super.key, required this.seed, this.series = false});

  /// Changes which fake titles are shown.
  final String seed;
  final bool series;

  @override
  Widget build(BuildContext context) {
    final shows = showsFor(seed, series: series);
    final topPadding = MediaQuery.paddingOf(context).top;

    return CustomScrollView(
      // Restores the scroll offset when coming back to this page.
      key: PageStorageKey(seed),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, topPadding + 8, 16, 8),
          sliver: SliverToBoxAdapter(child: HeroCard(show: shows.first)),
        ),
        SliverList.list(
          children: [
            _Rail(
              title: series ? 'Binge-worthy Series' : 'Trending Now',
              shows: shows.skip(1).toList(),
            ),
            _TopTenRail(
              shows: showsFor('$seed-top', count: 10, series: series),
            ),
            _Rail(
              title: 'New Releases',
              shows: showsFor('$seed-new', series: series),
            ),
            _Rail(
              title: 'Because You Watched ${shows[2].title}',
              shows: showsFor('$seed-byw', series: series),
            ),
            _Rail(
              title: 'Critically Acclaimed',
              shows: showsFor('$seed-cri', series: series),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ],
    );
  }
}

/// The big featured card, tinted like the current Netflix home.
class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.show});

  final Show show;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: AspectRatio(
          aspectRatio: 0.72,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: show.colors.last.withValues(alpha: 0.35),
                  blurRadius: 40,
                  offset: const Offset(0, 12),
                ),
              ],
              border: Border.all(color: Colors.white12),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Poster(show: show, radius: 10, showTitle: false),
                // Bottom shade so the buttons read on any artwork.
                const DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black87],
                      stops: [0.4, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Column(
                    children: [
                      Text(
                        show.title.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 46,
                          height: 0.9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.5,
                          shadows: [Shadow(blurRadius: 24)],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        show.tags.join('  •  '),
                        style: textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () {},
                              icon: const Icon(
                                Icons.play_arrow_rounded,
                                size: 30,
                              ),
                              label: const Text('Play'),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.add_rounded, size: 26),
                              label: const Text('My List'),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0x66FFFFFF),
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RailHeader extends StatelessWidget {
  const _RailHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.title, required this.shows});

  final String title;
  final List<Show> shows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _RailHeader(title),
        SizedBox(
          height: 165,
          child: ListView.separated(
            key: PageStorageKey(title),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: shows.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) => AspectRatio(
              aspectRatio: 2 / 3,
              child: _Pressable(child: Poster(show: shows[i])),
            ),
          ),
        ),
      ],
    );
  }
}

class _TopTenRail extends StatelessWidget {
  const _TopTenRail({required this.shows});

  final List<Show> shows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _RailHeader('Top 10 Today'),
        SizedBox(
          height: 165,
          child: ListView.builder(
            key: const PageStorageKey('top10'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            itemCount: shows.length,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.only(right: 4),
              child: _Pressable(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Outlined rank numeral overlapping the poster.
                    SizedBox(
                      width: i == 9 ? 96 : 62,
                      child: Text(
                        '${i + 1}',
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.visible,
                        style: TextStyle(
                          fontSize: 140,
                          height: 0.95,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -14,
                          foreground: Paint()
                            ..style = PaintingStyle.stroke
                            ..strokeWidth = 3
                            ..color = Colors.white70,
                        ),
                      ),
                    ),
                    AspectRatio(
                      aspectRatio: 2 / 3,
                      child: Poster(show: shows[i]),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Subtle press-down feedback for posters.
class _Pressable extends StatefulWidget {
  const _Pressable({required this.child});

  final Widget child;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _pressed = false;

  void _set(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
