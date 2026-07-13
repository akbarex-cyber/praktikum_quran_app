class Ayah {
  final int nomorAyat;
  final String teksArab;
  final String teksLatin;
  final String teksIndonesia;
  final Map<String, String> audio;

  Ayah({
    required this.nomorAyat,
    required this.teksArab,
    required this.teksLatin,
    required this.teksIndonesia,
    required this.audio,
  });

  factory Ayah.fromJson(Map<String, dynamic> json) {
    // Support both equran.id dan alquran.cloud format
    return Ayah(
      // Try nomorAyat first (equran.id), then numberInSurah (alquran.cloud)
      nomorAyat: (json['nomorAyat'] ?? json['numberInSurah']) as int? ?? 0,
      // Try teksArab first, then text (alquran.cloud)
      teksArab: (json['teksArab'] ?? json['text'] ?? '') as String,
      // Try teksLatin first
      teksLatin: (json['teksLatin'] ?? '') as String,
      // Try teksIndonesia first, then translations[id]
      teksIndonesia: _getTeksIndonesia(json),
      // Handle audio field
      audio: _getAudio(json),
    );
  }

  static String _getTeksIndonesia(Map<String, dynamic> json) {
    // Try direct field first
    if (json['teksIndonesia'] != null) {
      return json['teksIndonesia'] as String;
    }

    // Try translations array (alquran.cloud format)
    if (json['translationId'] != null) {
      return json['translationId'] as String;
    }

    // Try translations object
    if (json['translations'] != null && json['translations'] is List) {
      final translations = json['translations'] as List;
      if (translations.isNotEmpty && translations[0] is Map) {
        final transMap = translations[0] as Map<String, dynamic>;
        return transMap['text'] as String? ?? '';
      }
    }

    return '';
  }

  static Map<String, String> _getAudio(Map<String, dynamic> json) {
    // Try audio field (equran.id format)
    if (json['audio'] != null && json['audio'] is Map) {
      return (json['audio'] as Map<String, dynamic>)
          .map((key, value) => MapEntry(key, value.toString()))
          .cast<String, String>();
    }

    // Try audioUrl field (alquran.cloud format)
    if (json['audioUrl'] != null) {
      return {'01': json['audioUrl'] as String};
    }

    return {};
  }

  Map<String, dynamic> toJson() {
    return {
      'nomorAyat': nomorAyat,
      'teksArab': teksArab,
      'teksLatin': teksLatin,
      'teksIndonesia': teksIndonesia,
      'audio': audio,
    };
  }
}
