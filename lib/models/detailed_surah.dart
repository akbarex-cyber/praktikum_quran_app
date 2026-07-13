import 'package:quran_ku/models/surah.dart';
import 'package:quran_ku/models/ayah.dart';

class DetailedSurah extends Surah {
  final List<Ayah> ayat;

  DetailedSurah({
    required super.nomor,
    required super.nama,
    required super.namaLatin,
    required super.jumlahAyat,
    required super.tempatTurun,
    required super.arti,
    required super.deskripsi,
    required super.audioFull,
    required this.ayat,
  });

  factory DetailedSurah.fromJson(Map<String, dynamic> json) {
    // Safe casting for all fields
    final nomor = _toInt(json['nomor']);
    final nama = _toString(json['nama']);
    final namaLatin = _toString(json['namaLatin']);
    final jumlahAyat = _toInt(json['jumlahAyat']);
    final tempatTurun = _toString(json['tempatTurun']);
    final arti = _toString(json['arti']);
    final deskripsi = _toString(json['deskripsi']);
    final audioFull = _toAudioMap(json['audioFull']);
    final ayat = _toAyatList(json['ayat']);

    return DetailedSurah(
      nomor: nomor,
      nama: nama,
      namaLatin: namaLatin,
      jumlahAyat: jumlahAyat,
      tempatTurun: tempatTurun,
      arti: arti,
      deskripsi: deskripsi,
      audioFull: audioFull,
      ayat: ayat,
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static String _toString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }

  static Map<String, String> _toAudioMap(dynamic value) {
    if (value == null) return {};
    if (value is Map<String, dynamic>) {
      return value.map((key, v) => MapEntry(key, v.toString()));
    }
    return {};
  }

  static List<Ayah> _toAyatList(dynamic value) {
    if (value == null) return [];
    if (value is! List) return [];

    try {
      return value
          .whereType<Map<String, dynamic>>()
          .map((ayat) => Ayah.fromJson(ayat))
          .toList();
    } catch (e) {
      print('Error parsing ayat list: $e');
      return [];
    }
  }
}
