import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';

import '../models/movie_model.dart';

class MovieRepository {
  const MovieRepository();

  static const String _apiUrl = 'https://68ff8dfbe02b16d1753e765d.mockapi.io/film';

  Future<List<Movie>> fetchMovies() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl)).timeout(
            const Duration(seconds: 10),
          );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);

        if (decoded is List) {
          return decoded
              .whereType<Map<String, dynamic>>()
              .map(Movie.fromJson)
              .toList(growable: false);
        }
      }
    } catch (_) {
      // Fallback to bundled demo data when the API is unavailable or invalid.
    }

    try {
      final jsonString = await rootBundle.loadString('assets/movies.json');
      final decoded = jsonDecode(jsonString);

      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(Movie.fromJson)
            .toList(growable: false);
      }
    } catch (_) {
      // Final fallback below.
    }

    await Future<void>.delayed(const Duration(milliseconds: 250));
    return _fallbackMovies.map(Movie.fromJson).toList(growable: false);
  }

  static const List<Map<String, dynamic>> _fallbackMovies = [
    {
      'id': '1',
      'judul': 'Dune: Part Two',
      'ringkasan':
          'Paul Atreides bersatu dengan Chani dan Fremen dalam perjalanan balas dendam melawan pihak yang menghancurkan keluarganya.',
      'gambar_poster': 'https://image.tmdb.org/t/p/w500/8b8R8l88Qje9dn9OE8PY05Nxl1X.jpg',
      'gambar_sampul': 'https://image.tmdb.org/t/p/original/8b8R8l88Qje9dn9OE8PY05Nxl1X.jpg',
      'tanggal_rilis': 2024,
      'skor_rating': '8',
      'kategori': ['Science Fiction', 'Adventure'],
      'url_trailer': 'https://www.youtube.com/watch?v=Way9Dexny3w',
    },
    {
      'id': '2',
      'judul': 'The Batman',
      'ringkasan':
          'Batman menyelidiki serangkaian pembunuhan yang mengungkap korupsi mendalam di Gotham City.',
      'gambar_poster': 'https://image.tmdb.org/t/p/w500/74xTEgt7R36Fpooo50r9T25onhq.jpg',
      'gambar_sampul': 'https://image.tmdb.org/t/p/original/74xTEgt7R36Fpooo50r9T25onhq.jpg',
      'tanggal_rilis': '2022',
      'skor_rating': 8.2,
      'kategori': 'Action, Crime, Drama',
      'url_trailer': 'https://www.youtube.com/watch?v=mqqft2x_Aa4',
    },
    {
      'id': '3',
      'judul': 'Inside Out 2',
      'ringkasan':
          'Riley menghadapi emosi baru saat memasuki masa remaja, memicu kekacauan yang akrab namun menyentuh.',
      'gambar_poster': 'ybwbc',
      'gambar_sampul': 'ybwbc',
      'tanggal_rilis': '2024-06-14',
      'skor_rating': 'invalid',
      'kategori': ['Animation', 'Family', 'Comedy'],
      'url_trailer': 'ybwbc',
    },
    {
      'id': '4',
      'judul': 'Oppenheimer',
      'ringkasan':
          'Kisah J. Robert Oppenheimer dan perannya dalam pengembangan bom atom dalam ketegangan moral yang intens.',
      'gambar_poster': 'https://image.tmdb.org/t/p/w500/8Gxv8gSFCU0XGDykEGv7zR1n2c5.jpg',
      'gambar_sampul': 'https://image.tmdb.org/t/p/original/8Gxv8gSFCU0XGDykEGv7zR1n2c5.jpg',
      'tanggal_rilis': 2023,
      'skor_rating': '8.7',
      'kategori': ['Drama', 'History'],
      'url_trailer': 'https://www.youtube.com/watch?v=uYPbbksJxIg',
    },
  ];
}
