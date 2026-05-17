import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/movie_repository.dart';
import '../models/movie_model.dart';

final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  return const MovieRepository();
});

final movieCatalogControllerProvider = StateNotifierProvider<MovieCatalogController, MovieCatalogState>((ref) {
  final controller = MovieCatalogController(ref.watch(movieRepositoryProvider));
  return controller;
});

enum MovieSortOption {
  newest,
  rating,
  title,
}

class MovieCatalogState {
  final List<Movie> allMovies;
  final String query;
  final String selectedCategory;
  final MovieSortOption sortOption;
  final int visibleCount;
  final bool isLoading;
  final bool isRefreshing;
  final String? errorMessage;

  const MovieCatalogState({
    required this.allMovies,
    required this.query,
    required this.selectedCategory,
    required this.sortOption,
    required this.visibleCount,
    required this.isLoading,
    required this.isRefreshing,
    required this.errorMessage,
  });

  const MovieCatalogState.initial()
      : allMovies = const [],
        query = '',
        selectedCategory = 'Semua',
        sortOption = MovieSortOption.newest,
        visibleCount = 12,
        isLoading = true,
        isRefreshing = false,
        errorMessage = null;

  MovieCatalogState copyWith({
    List<Movie>? allMovies,
    String? query,
    String? selectedCategory,
    MovieSortOption? sortOption,
    int? visibleCount,
    bool? isLoading,
    bool? isRefreshing,
    String? errorMessage,
  }) {
    return MovieCatalogState(
      allMovies: allMovies ?? this.allMovies,
      query: query ?? this.query,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      sortOption: sortOption ?? this.sortOption,
      visibleCount: visibleCount ?? this.visibleCount,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: errorMessage,
    );
  }

  List<String> get availableCategories {
    final categories = allMovies
        .expand((movie) => movie.kategori)
        .map((category) => category.trim())
        .where((category) => category.isNotEmpty)
        .toSet()
        .toList();
    categories.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return ['Semua', ...categories];
  }

  List<Movie> get filteredMovies {
    final normalizedQuery = query.trim().toLowerCase();

    final filtered = allMovies.where((movie) {
      final matchesSearch = normalizedQuery.isEmpty ||
          movie.judul.toLowerCase().contains(normalizedQuery) ||
          movie.ringkasan.toLowerCase().contains(normalizedQuery) ||
          movie.kategori.any((item) => item.toLowerCase().contains(normalizedQuery));

      final matchesCategory = selectedCategory == 'Semua' ||
          movie.kategori.any((item) => item.toLowerCase() == selectedCategory.toLowerCase());

      return matchesSearch && matchesCategory;
    }).toList(growable: false);

    filtered.sort(_compareMovies);
    return filtered;
  }

  List<Movie> get visibleMovies => filteredMovies.take(visibleCount).toList(growable: false);

  bool get canLoadMore => visibleCount < filteredMovies.length;

  bool get hasData => allMovies.isNotEmpty;

  bool get showsInitialLoading => isLoading && allMovies.isEmpty && errorMessage == null;

  bool get showsInitialError => errorMessage != null && allMovies.isEmpty;

  int _compareMovies(Movie first, Movie second) {
    switch (sortOption) {
      case MovieSortOption.rating:
        final ratingComparison = second.skorRating.compareTo(first.skorRating);
        if (ratingComparison != 0) return ratingComparison;
        return second.tanggalRilisEpoch.compareTo(first.tanggalRilisEpoch);
      case MovieSortOption.title:
        return first.judul.toLowerCase().compareTo(second.judul.toLowerCase());
      case MovieSortOption.newest:
        final dateComparison = second.tanggalRilisEpoch.compareTo(first.tanggalRilisEpoch);
        if (dateComparison != 0) return dateComparison;
        return second.skorRating.compareTo(first.skorRating);
    }
  }
}

class MovieCatalogController extends StateNotifier<MovieCatalogState> {
  MovieCatalogController(this._repository) : super(const MovieCatalogState.initial()) {
    loadMovies();
  }

  static const int _pageSize = 12;

  final MovieRepository _repository;

  Future<void> loadMovies({bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(
        isRefreshing: true,
        errorMessage: null,
        visibleCount: _pageSize,
      );
    } else {
      state = state.copyWith(
        isLoading: true,
        errorMessage: null,
      );
    }

    try {
      final movies = await _repository.fetchMovies();
      state = state.copyWith(
        allMovies: movies,
        isLoading: false,
        isRefreshing: false,
        errorMessage: null,
        visibleCount: math.min(_pageSize, movies.length),
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        errorMessage: 'Gagal memuat data film: $error',
      );
    }
  }

  void setQuery(String query) {
    state = state.copyWith(
      query: query,
      visibleCount: _pageSize,
      errorMessage: null,
    );
  }

  void setCategory(String category) {
    state = state.copyWith(
      selectedCategory: category,
      visibleCount: _pageSize,
      errorMessage: null,
    );
  }

  void setSort(MovieSortOption sortOption) {
    state = state.copyWith(
      sortOption: sortOption,
      visibleCount: _pageSize,
      errorMessage: null,
    );
  }

  void clearFilters() {
    state = state.copyWith(
      query: '',
      selectedCategory: 'Semua',
      sortOption: MovieSortOption.newest,
      visibleCount: _pageSize,
      errorMessage: null,
    );
  }

  void loadMore() {
    if (!state.canLoadMore) return;

    state = state.copyWith(
      visibleCount: math.min(state.visibleCount + _pageSize, state.filteredMovies.length),
    );
  }
}