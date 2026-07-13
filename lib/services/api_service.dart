import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:quran_ku/models/models.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String equranBaseUrl = 'https://equran.id/api/v2';
  static const int timeoutSeconds = 30;

  static final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Future<ApiResponse<SurahListResponse>> getSurahList() async {
    try {
      if (kDebugMode) print('📡 Fetching surah list from equran.id');

      final response = await http
          .get(Uri.parse('$equranBaseUrl/surat'), headers: _headers)
          .timeout(const Duration(seconds: timeoutSeconds));

      if (kDebugMode) print('📊 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        try {
          final jsonData = json.decode(response.body);
          if (kDebugMode) print('✅ JSON decoded successfully');

          final apiResponse = ApiResponse.fromJson(
            jsonData,
            (data) => SurahListResponse.fromJson(data as List<dynamic>),
          );
          if (kDebugMode)
            print(
              '✅ Surah list loaded: ${apiResponse.data?.surahList.length ?? 0} items',
            );

          return apiResponse;
        } catch (e) {
          if (kDebugMode) print('❌ JSON parsing error: $e');
          return ApiResponse(
            code: 500,
            message: 'Error parsing surah list: ${e.toString()}',
            data: null,
          );
        }
      } else {
        return ApiResponse(
          code: response.statusCode,
          message:
              'Server error: Status ${response.statusCode}. Coba lagi nanti.',
          data: null,
        );
      }
    } on TimeoutException {
      if (kDebugMode) print('⏱️ Request timeout');
      return ApiResponse(
        code: 408,
        message: 'Koneksi timeout. Periksa koneksi internet Anda.',
        data: null,
      );
    } catch (e) {
      if (kDebugMode) print('❌ Network error: $e');
      return ApiResponse(
        code: 500,
        message: 'Error jaringan: ${e.toString()}',
        data: null,
      );
    }
  }

  Future<ApiResponse<DetailedSurah>> getSurahDetail(int surahNumber) async {
    try {
      if (kDebugMode) print('📡 Fetching detail surah: $surahNumber');

      final url = '$equranBaseUrl/surat/$surahNumber';
      if (kDebugMode) print('📍 URL: $url');

      final response = await http
          .get(Uri.parse(url), headers: _headers)
          .timeout(const Duration(seconds: timeoutSeconds));

      if (kDebugMode) print('📊 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        try {
          final jsonData = json.decode(response.body);
          if (kDebugMode) print('✅ JSON decoded successfully');

          if (jsonData is Map && jsonData['data'] is Map) {
            final data = (jsonData['data'] as Map).cast<String, dynamic>();
            final detailedSurah = _parseEquranDetail(data);
            if (detailedSurah != null) {
              if (kDebugMode)
                print('✅ Surah detail loaded: ${detailedSurah.nama}');
              return ApiResponse(
                code: 200,
                message: 'Success',
                data: detailedSurah,
              );
            }
          }

          return ApiResponse(
            code: 500,
            message: 'Invalid response format',
            data: null,
          );
        } catch (e) {
          if (kDebugMode) print('❌ JSON parsing error: $e');
          return ApiResponse(
            code: 500,
            message: 'Error parsing data: ${e.toString()}',
            data: null,
          );
        }
      } else {
        return ApiResponse(
          code: response.statusCode,
          message:
              'Server error: Status ${response.statusCode}. Coba lagi nanti.',
          data: null,
        );
      }
    } on TimeoutException {
      if (kDebugMode) print('⏱️ Request timeout');
      return ApiResponse(
        code: 408,
        message: 'Koneksi timeout. Periksa koneksi internet Anda.',
        data: null,
      );
    } catch (e) {
      if (kDebugMode) print('❌ Network error: $e');
      return ApiResponse(
        code: 500,
        message: 'Error jaringan: ${e.toString()}',
        data: null,
      );
    }
  }

  static DetailedSurah? _parseEquranDetail(Map<String, dynamic> data) {
    try {
      return DetailedSurah.fromJson(data);
    } catch (e) {
      if (kDebugMode) print('❌ Error parsing equran detail: $e');
      return null;
    }
  }

}
