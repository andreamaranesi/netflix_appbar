import 'package:flutter/material.dart';

/// A fake title. Artwork is generated from [colors], so the demo needs no
/// network and ships no third-party images.
@immutable
class Show {
  const Show(
    this.title,
    this.colors, {
    this.tags = const [],
    this.isSeries = false,
  });

  final String title;
  final List<Color> colors;
  final List<String> tags;
  final bool isSeries;
}

const genres = [
  'Action',
  'Anime',
  'Comedies',
  'Documentaries',
  'Dramas',
  'Fantasy',
  'Horror',
  'Romance',
  'Sci-Fi',
  'Thrillers',
];

const _palettes = [
  [Color(0xFF1B2A49), Color(0xFFE94560)],
  [Color(0xFF0F3D3E), Color(0xFFE2DCC8)],
  [Color(0xFF2D0B00), Color(0xFFFF7B00)],
  [Color(0xFF14213D), Color(0xFFFCA311)],
  [Color(0xFF240046), Color(0xFFC77DFF)],
  [Color(0xFF03045E), Color(0xFF00B4D8)],
  [Color(0xFF3D0C11), Color(0xFFD80032)],
  [Color(0xFF1A1A1D), Color(0xFF6F2232)],
  [Color(0xFF002626), Color(0xFF0E7C7B)],
  [Color(0xFF231942), Color(0xFF9F86C0)],
  [Color(0xFF2B2D42), Color(0xFFEDF2F4)],
  [Color(0xFF3A0CA3), Color(0xFFF72585)],
];

const _titles = [
  'Low Tide',
  'The Glass Orchard',
  'Northbound',
  'Ember & Ash',
  'Quiet Hours',
  'Paper Kings',
  'Saltwater',
  'The Ninth Door',
  'Static',
  'Wild Meridian',
  'Afterglow',
  'Iron Lullaby',
  'Hollow Creek',
  'Second Sun',
  'Velvet Line',
  'Cold Open',
];

const _tags = [
  ['Gritty', 'Dark', 'Thriller'],
  ['Heartfelt', 'Drama', 'Family'],
  ['Exciting', 'Sci-Fi', 'Adventure'],
  ['Witty', 'Comedy', 'Ensemble'],
  ['Suspenseful', 'Mystery', 'Crime'],
];

/// A deterministic list of shows, different for every [seed].
List<Show> showsFor(String seed, {int count = 12, bool series = false}) {
  final offset = seed.codeUnits.fold(0, (a, b) => a + b);
  return [
    for (var i = 0; i < count; i++)
      Show(
        _titles[(offset + i * 5) % _titles.length],
        _palettes[(offset + i * 7) % _palettes.length],
        tags: _tags[(offset + i) % _tags.length],
        isSeries: series,
      ),
  ];
}
