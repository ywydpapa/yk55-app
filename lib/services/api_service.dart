import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/greeting.dart';
import '../models/period.dart';
import '../models/cabinet_member.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const String _defaultUrl = 'http://yk55.lc355a.kr';
  String _baseUrl = _defaultUrl;

  String get baseUrl => _baseUrl;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString('fastapi_server_url') ?? _defaultUrl;
  }

  Future<void> setBaseUrl(String url) async {
    String cleanUrl = url.trim();
    if (cleanUrl.endsWith('/')) {
      cleanUrl = cleanUrl.substring(0, cleanUrl.length - 1);
    }
    _baseUrl = cleanUrl;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fastapi_server_url', cleanUrl);
  }

  String getFullUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return '$_baseUrl$cleanPath';
  }

  Future<bool> testConnection() async {
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/api/yk55/periods'))
          .timeout(const Duration(seconds: 4));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<List<Greeting>> fetchGreetings() async {
    final url = Uri.parse('$_baseUrl/api/yk55/greetings');
    final response = await http.get(url).timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(utf8.decode(response.bodyBytes));
      return list.map((json) => Greeting.fromJson(json)).toList();
    } else {
      throw Exception('축사/회고사 목록을 불러오지 못했습니다. (${response.statusCode})');
    }
  }

  Future<Greeting> fetchGreetingDetail(int docNo) async {
    final url = Uri.parse('$_baseUrl/api/yk55/greetings/$docNo');
    final response = await http.get(url).timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(utf8.decode(response.bodyBytes));
      return Greeting.fromJson(json);
    } else {
      throw Exception('문서 상세 정보를 불러오지 못했습니다. (${response.statusCode})');
    }
  }

  Future<List<Period>> fetchPeriods() async {
    final url = Uri.parse('$_baseUrl/api/yk55/periods');
    final response = await http.get(url).timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(utf8.decode(response.bodyBytes));
      final periods = list.map((json) => Period.fromJson(json)).toList();
      periods.sort((a, b) => a.periodNo.compareTo(b.periodNo));
      return periods;
    } else {
      throw Exception('역대 회기 목록을 불러오지 못했습니다. (${response.statusCode})');
    }
  }

  Future<List<CabinetMember>> fetchCabinetMembers(int periodNo) async {
    final url = Uri.parse('$_baseUrl/api/yk55/cabinet/$periodNo');
    final response = await http.get(url).timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(utf8.decode(response.bodyBytes));
      return list.map((json) => CabinetMember.fromJson(json)).toList();
    } else {
      throw Exception('지구 캐비넷 정보를 불러오지 못했습니다. (${response.statusCode})');
    }
  }
}
