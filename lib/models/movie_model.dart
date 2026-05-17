class Movie {
  final String id;
  final String judul;
  final String ringkasan;
  final String gambarPoster;
  final String gambarSampul;
  final String tanggalRilis;
  final int tanggalRilisEpoch;
  final int skorRating;
  final List<String> kategori;
  final String urlTrailer;

  const Movie({
    required this.id,
    required this.judul,
    required this.ringkasan,
    required this.gambarPoster,
    required this.gambarSampul,
    required this.tanggalRilis,
    required this.tanggalRilisEpoch,
    required this.skorRating,
    required this.kategori,
    required this.urlTrailer,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: _readString(json['id'], fallback: 'unknown-id'),
      judul: _readString(json['judul'], fallback: 'Tanpa Judul'),
      ringkasan: _readString(json['ringkasan'], fallback: 'Ringkasan tidak tersedia.'),
      gambarPoster: _sanitizeImageUrl(_readString(json['gambar_poster'])),
      gambarSampul: _sanitizeImageUrl(_readString(json['gambar_sampul'])),
      tanggalRilis: _readDate(json['tanggal_rilis']),
      tanggalRilisEpoch: _readDateEpoch(json['tanggal_rilis']),
      skorRating: _readInt(json['skor_rating'], fallback: 0),
      kategori: _readKategori(json['kategori']),
      urlTrailer: _sanitizeUrl(_readString(json['url_trailer'])),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'judul': judul,
      'ringkasan': ringkasan,
      'gambar_poster': gambarPoster,
      'gambar_sampul': gambarSampul,
      'tanggal_rilis': tanggalRilis,
      'tanggal_rilis_epoch': tanggalRilisEpoch,
      'skor_rating': skorRating,
      'kategori': kategori,
      'url_trailer': urlTrailer,
    };
  }

  static String _readString(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;
    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? fallback : trimmed;
    }
    return value.toString().trim().isEmpty ? fallback : value.toString().trim();
  }

  static int _readInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      final normalized = value.trim();
      if (normalized.isEmpty) return fallback;
      return int.tryParse(normalized) ?? double.tryParse(normalized)?.toInt() ?? fallback;
    }
    return fallback;
  }

  static String _readDate(dynamic value, {String fallback = 'Unknown'}) {
    if (value == null) return fallback;
    if (value is int) return _formatDateValue(value);
    if (value is double) return _formatDateValue(value.toInt());
    if (value is String) {
      final normalized = value.trim();
      if (normalized.isEmpty) return fallback;

      final numericValue = int.tryParse(normalized);
      if (numericValue != null) {
        return _formatDateValue(numericValue);
      }

      return normalized;
    }
    return value.toString().trim().isEmpty ? fallback : value.toString().trim();
  }

  static int _readDateEpoch(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      final normalized = value.trim();
      if (normalized.isEmpty) return 0;

      final numericValue = int.tryParse(normalized);
      if (numericValue != null) return numericValue;

      final parsedDate = DateTime.tryParse(normalized);
      if (parsedDate != null) {
        return parsedDate.millisecondsSinceEpoch ~/ 1000;
      }
    }

    return 0;
  }

  static String _formatDateValue(int value) {
    if (value >= 1000000000) {
      final date = DateTime.fromMillisecondsSinceEpoch(value * 1000, isUtc: false);
      const monthNames = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      return '${date.day} ${monthNames[date.month - 1]} ${date.year}';
    }

    return value.toString();
  }

  static List<String> _readKategori(dynamic value) {
    if (value == null) return const <String>[];
    if (value is List) {
      return value
          .map((item) => _readString(item))
          .where((item) => item.isNotEmpty)
          .toList();
    }
    if (value is String) {
      final normalized = value.trim();
      if (normalized.isEmpty) return const <String>[];
      return normalized
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }
    final fallback = _readString(value);
    return fallback.isEmpty ? const <String>[] : <String>[fallback];
  }

  static String _sanitizeUrl(String value) {
    if (value.isEmpty) return '';
    final uri = Uri.tryParse(value);
    if (uri == null) return '';
    if (!(uri.isScheme('http') || uri.isScheme('https'))) return '';
    return value;
  }

  static String _sanitizeImageUrl(String value) {
    if (value.isEmpty) return '';
    final uri = Uri.tryParse(value);
    if (uri == null) return '';
    if (!(uri.isScheme('http') || uri.isScheme('https'))) return '';

    if (_looksLikeImagePath(uri.path)) {
      return value;
    }

    return '';
  }

  static bool _looksLikeImagePath(String path) {
    return RegExp(r'\.(png|jpe?g|webp|gif|bmp|avif|svg)$', caseSensitive: false).hasMatch(path);
  }
}
