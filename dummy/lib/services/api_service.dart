import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8000';
  final Dio _dio = Dio();

  Future<Map<String, dynamic>> processAudio({
    required String audioPath,
    required String expectedWord,
  }) async {
    try {
      final file = File(audioPath);
      final fileName = file.path.split('/').last;
      
      FormData formData = FormData.fromMap({
        'audio': await MultipartFile.fromFile(
          audioPath,
          filename: fileName,
        ),
        'expected_word': expectedWord,
      });

      final response = await _dio.post(
        '$baseUrl/process_audio',
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
        ),
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to process audio: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error processing audio: $e');
    }
  }

  Future<String> downloadAudio(String url) async {
    try {
      // Handle relative URLs
      final fullUrl = url.startsWith('http') ? url : '$baseUrl$url';
      
      final response = await _dio.get(
        fullUrl,
        options: Options(responseType: ResponseType.bytes),
      );

      final appDir = await getApplicationDocumentsDirectory();
      final file = File('${appDir.path}/feedback_audio.wav');
      await file.writeAsBytes(response.data);
      
      return file.path;
    } catch (e) {
      throw Exception('Error downloading audio: $e');
    }
  }

  Future<String> getWordAudio({
    required String word,
    double speed = 1.0,
    String voice = 'happy',
  }) async {
    try {
      final response = await _dio.get(
        '$baseUrl/tts/$word',
        queryParameters: {
          'speed': speed,
          'voice': voice,
        },
        options: Options(responseType: ResponseType.bytes),
      );

      final appDir = await getApplicationDocumentsDirectory();
      final file = File('${appDir.path}/word_${word}_${DateTime.now().millisecondsSinceEpoch}.wav');
      await file.writeAsBytes(response.data);
      
      return file.path;
    } catch (e) {
      throw Exception('Error getting word audio: $e');
    }
  }
}

