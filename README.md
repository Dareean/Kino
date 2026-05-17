# Movie Mobile

A clean Flutter movie catalog app with a minimal, professional UI.

## Features

- Movie grid with poster cards and title text
- Detail page with Hero animation and SliverAppBar
- Search, category filter, sorting, and client-side infinite scroll
- Pull-to-refresh and polished loading/error states
- Trailer button powered by `url_launcher`
- Safe JSON parsing for inconsistent API data

## Architecture

This project follows an MVC-style layout:

- `lib/models/` - data models and JSON parsing
- `lib/controllers/` - Riverpod state and business logic
- `lib/views/` - UI screens
- `lib/data/` - repository and API access

## Data Source

Primary data source:

- `https://68ff8dfbe02b16d1753e765d.mockapi.io/film`

Fallback order:

1. MockAPI endpoint
2. `assets/movies.json`
3. Built-in demo data in the repository

## Packages Used

- `cached_network_image` - image caching and error fallback
- `google_fonts` - clean typography
- `http` - API requests
- `url_launcher` - open trailer links
- `flutter_riverpod` - state management
- `equatable` - value comparison support

## Run the App

```bash
flutter pub get
flutter run
```

## Notes

- `Movie.fromJson` is defensive against invalid URLs and inconsistent types.
- `tanggal_rilis` may arrive as `int` or `String`, and is normalized by the model.
- The movie list state is managed in `MovieCatalogController`.
