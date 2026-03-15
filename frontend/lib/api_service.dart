import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

String get apiBase {
  if (kIsWeb) {
    final host = Uri.base.host.isEmpty ? 'localhost' : Uri.base.host;
    return 'http://$host:8000';
  }
  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8000';
  }
  return 'http://localhost:8000';
}

class TributeInput {
  final String name;
  final String gender;
  final int district;

  TributeInput({
    required this.name,
    required this.gender,
    required this.district,
  });

  Map<String, dynamic> toJson() =>
      {'name': name, 'gender': gender, 'district': district};
}

class TributeModel {
  final int? id;
  final String name;
  final String gender;
  final int district;
  final bool isAlive;
  final int kills;
  final List<String> items;
  final List<String> stateNotes;

  const TributeModel({
    required this.id,
    required this.name,
    required this.gender,
    required this.district,
    required this.isAlive,
    required this.kills,
    required this.items,
    required this.stateNotes,
  });

  factory TributeModel.fromJson(Map<String, dynamic> j) => TributeModel(
        id: j['id'],
        name: j['name'],
        gender: j['gender'],
        district: j['district'],
        isAlive: j['is_alive'],
        kills: j['kills'],
        items: List<String>.from(j['items'] ?? []),
        stateNotes: List<String>.from(j['state_notes'] ?? []),
      );
}

class EventModel {
  final String eventType;
  final int periodNumber;
  final String narrative;
  final List<String> relatedTributes;
  final List<String>? killedTributeId;
  final List<String>? killerTributeId;

  const EventModel({
    required this.eventType,
    required this.periodNumber,
    required this.narrative,
    required this.relatedTributes,
    this.killedTributeId,
    this.killerTributeId,
  });

  factory EventModel.fromJson(Map<String, dynamic> j) => EventModel(
        eventType: j['event_type'],
        periodNumber: j['period_number'],
        narrative: j['narrative'],
        relatedTributes: List<String>.from(j['related_tributes'] ?? []),
        killedTributeId: j['killed_tribute_id'] != null
            ? List<String>.from(j['killed_tribute_id'])
            : null,
        killerTributeId: j['killer_tribute_id'] != null
            ? List<String>.from(j['killer_tribute_id'])
            : null,
      );
}

class PeriodResult {
  final List<EventModel> events;
  final TributeModel? winner;
  final int aliveCount;

  const PeriodResult({
    required this.events,
    this.winner,
    required this.aliveCount,
  });

  factory PeriodResult.fromJson(Map<String, dynamic> j) => PeriodResult(
        events:
            (j['events'] as List).map((e) => EventModel.fromJson(e)).toList(),
        winner: j['winner'] != null ? TributeModel.fromJson(j['winner']) : null,
        aliveCount: j['alive_count'],
      );
}

class ApiService {
  Future<List<TributeModel>> createSimulation({
    required List<TributeInput> tributes,
    required String language,
  }) async {
    final res = await http.post(
      Uri.parse('$apiBase/simulation'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'tributes': tributes.map((t) => t.toJson()).toList(),
        'language': language,
      }),
    );
    _check(res);
    return (jsonDecode(res.body) as List)
        .map((e) => TributeModel.fromJson(e))
        .toList();
  }

  Future<PeriodResult> advancePeriod() async {
    final res = await http.post(Uri.parse('$apiBase/simulation/period'));
    _check(res);
    return PeriodResult.fromJson(jsonDecode(res.body));
  }

  Future<TributeModel?> runFull() async {
    final res = await http.post(Uri.parse('$apiBase/simulation/run'));
    _check(res);
    final data = jsonDecode(res.body);
    return data['winner'] != null
        ? TributeModel.fromJson(data['winner'])
        : null;
  }

  Future<TributeModel?> getWinner() async {
    final res = await http.get(Uri.parse('$apiBase/simulation/winner'));
    _check(res);
    final data = jsonDecode(res.body);
    return data['winner'] != null
        ? TributeModel.fromJson(data['winner'])
        : null;
  }

  Future<List<TributeModel>> getTributes({bool onlyAlive = false}) async {
    final res = await http.get(
      Uri.parse('$apiBase/simulation/tributes?only_alive=$onlyAlive'),
    );
    _check(res);
    return (jsonDecode(res.body) as List)
        .map((e) => TributeModel.fromJson(e))
        .toList();
  }

  void _check(http.Response res) {
    if (res.statusCode >= 400) {
      String detail = 'Error ${res.statusCode}';
      try {
        final body = jsonDecode(res.body);
        if (body is Map<String, dynamic> && body['detail'] != null) {
          detail = body['detail'].toString();
        }
      } catch (_) {}
      throw ApiException(res.statusCode, detail);
    }
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;

  const ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}
