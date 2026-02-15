import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

import '../models/activity_log.dart';
import '../models/behavior_profile.dart';
import '../models/meal_log.dart';
import '../models/nudge_log.dart';
import '../models/user_profile.dart';
import '../models/weight_log.dart';

class EncryptedLocalStore {
  static const _keyName = 'nutriwalk_aes_key_b64';
  static const _storage = FlutterSecureStorage();

  late final Directory _dir;
  late final enc.Key _key;

  Future<void> init() async {
    _dir = await getApplicationDocumentsDirectory();
    final existing = await _storage.read(key: _keyName);
    if (existing == null) {
      final bytes = List<int>.generate(32, (_) => Random.secure().nextInt(256));
      final b64 = base64UrlEncode(bytes);
      await _storage.write(key: _keyName, value: b64);
      _key = enc.Key(base64Url.decode(b64));
    } else {
      _key = enc.Key(base64Url.decode(existing));
    }
  }

  Future<void> wipeAll() async {
    final files = [
      _file('meals.enc'),
      _file('weights.enc'),
      _file('activity.enc'),
      _file('behavior.enc'),
      _file('nudges.enc'),
      _file('profile.enc'),
    ];
    for (final f in files) {
      if (await f.exists()) {
        await f.delete();
      }
    }
  }

  // ---------- Meals ----------
  Future<List<MealLog>> readMeals() async {
    final json = await _readJson('meals.enc');
    if (json == null) return [];
    return (json as List)
        .map((e) => MealLog.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> writeMeals(List<MealLog> meals) async {
    await _writeJson('meals.enc', meals.map((e) => e.toJson()).toList());
  }

  // ---------- Weights ----------
  Future<List<WeightLog>> readWeights() async {
    final json = await _readJson('weights.enc');
    if (json == null) return [];
    return (json as List)
        .map((e) => WeightLog.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> writeWeights(List<WeightLog> weights) async {
    await _writeJson('weights.enc', weights.map((e) => e.toJson()).toList());
  }

  // ---------- Activity ----------
  Future<List<ActivityLog>> readActivity() async {
    final json = await _readJson('activity.enc');
    if (json == null) return [];
    return (json as List)
        .map((e) => ActivityLog.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> writeActivity(List<ActivityLog> logs) async {
    await _writeJson('activity.enc', logs.map((e) => e.toJson()).toList());
  }

  // ---------- Behavior ----------
  Future<BehaviorProfile> readBehavior() async {
    final json = await _readJson('behavior.enc');
    if (json == null) return BehaviorProfile.initial();
    return BehaviorProfile.fromJson(json as Map<String, dynamic>);
  }

  Future<void> writeBehavior(BehaviorProfile profile) async {
    await _writeJson('behavior.enc', profile.toJson());
  }

  // ---------- Nudges ----------
  Future<List<NudgeLog>> readNudges() async {
    final json = await _readJson('nudges.enc');
    if (json == null) return [];
    return (json as List)
        .map((e) => NudgeLog.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> writeNudges(List<NudgeLog> logs) async {
    await _writeJson('nudges.enc', logs.map((e) => e.toJson()).toList());
  }

  // ---------- User profile ----------
  Future<UserProfile> readProfile() async {
    final json = await _readJson('profile.enc');
    if (json == null) return UserProfile.initial();
    return UserProfile.fromJson(json as Map<String, dynamic>);
  }

  Future<void> writeProfile(UserProfile profile) async {
    await _writeJson('profile.enc', profile.toJson());
  }

  // ---------- Core crypto ----------
  File _file(String name) => File('${_dir.path}/$name');

  Future<dynamic> _readJson(String name) async {
    final f = _file(name);
    if (!await f.exists()) return null;

    final raw = await f.readAsString();
    if (raw.trim().isEmpty) return null;

    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final ivB64 = decoded['iv'] as String;
    final dataB64 = decoded['data'] as String;

    final iv = enc.IV(base64Url.decode(ivB64));
    final encrypter = enc.Encrypter(enc.AES(_key, mode: enc.AESMode.cbc));
    final clear = encrypter.decrypt(enc.Encrypted(base64Url.decode(dataB64)), iv: iv);
    return jsonDecode(clear);
  }

  Future<void> _writeJson(String name, dynamic json) async {
    final f = _file(name);
    final ivBytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    final iv = enc.IV(Uint8List.fromList(ivBytes));
    final encrypter = enc.Encrypter(enc.AES(_key, mode: enc.AESMode.cbc));
    final clear = jsonEncode(json);
    final encrypted = encrypter.encrypt(clear, iv: iv);

    final payload = {
      'iv': base64UrlEncode(ivBytes),
      'data': base64UrlEncode(encrypted.bytes),
    };

    await f.writeAsString(jsonEncode(payload));
  }
}