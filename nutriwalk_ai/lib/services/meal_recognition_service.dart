import 'dart:convert';
import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;

import '../models/meal_log.dart';
import '../utils/config.dart';
import '../utils/ids.dart';

class MealRecognitionService {
  Future<MealLog> analyzeMealPhoto(File imageFile) async {
    final compressed = await _compress(imageFile);

    final uri = Uri.parse('${AppConfig.backendBaseUrl}/v1/meals/analyze-upload');
    final req = http.MultipartRequest('POST', uri);

    req.files.add(
      await http.MultipartFile.fromPath('image', compressed.path, filename: 'meal.jpg'),
    );

    final res = await req.send().timeout(const Duration(seconds: 8));
    final body = await res.stream.bytesToString();

    if (res.statusCode != 200) {
      throw Exception('Backend error ${res.statusCode}: $body');
    }

    final json = jsonDecode(body) as Map<String, dynamic>;
    final itemsJson = (json['items'] as List?) ?? [];

    final items = itemsJson.map((e) {
      final m = e as Map<String, dynamic>;
      return MealItem(
        name: (m['name'] ?? 'Unknown').toString(),
        calories: (m['calories'] ?? 0) * 1.0,
        protein: (m['protein'] ?? 0) * 1.0,
        carbs: (m['carbs'] ?? 0) * 1.0,
        fat: (m['fat'] ?? 0) * 1.0,
        confidence: (m['confidence'] ?? 0.0) * 1.0,
      );
    }).toList();

    final total = items.fold<double>(0, (a, b) => a + b.calories);

    return MealLog(
      id: Ids.ulid(),
      dateTime: DateTime.now(),
      items: items,
      totalCalories: total,
    );
  }

  Future<File> _compress(File f) async {
    final outPath = '${f.path}.cmp.jpg';
    final result = await FlutterImageCompress.compressAndGetFile(
      f.absolute.path,
      outPath,
      quality: 75,
      minWidth: 1080,
      minHeight: 1080,
    );

    if (result == null) return f;
    final out = (result as dynamic).path as String;
    return File(out);
  }
}
