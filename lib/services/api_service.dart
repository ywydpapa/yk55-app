import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/greeting.dart';
import '../models/period.dart';
import '../models/cabinet_member.dart';
import '../models/club.dart';
import '../models/honor.dart';
import '../models/charter.dart';
import '../models/encyclopedia.dart';
import '../models/news.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  static const String _defaultUrl = 'https://yk55.lc355a.kr';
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

  Future<List<CabinetMember>> fetchDistrictOfficers(int periodNo) async {
    final url = Uri.parse('$_baseUrl/api/yk55/district-officers/$periodNo');
    final response = await http.get(url).timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(utf8.decode(response.bodyBytes));
      return list.map((json) => CabinetMember.fromJson(json)).toList();
    } else {
      throw Exception('역대 지구임원 정보를 불러오지 못했습니다. (${response.statusCode})');
    }
  }

  Future<List<Club>> fetchClubs() async {
    final url = Uri.parse('$_baseUrl/api/yk55/clubs');
    final response = await http.get(url).timeout(const Duration(seconds: 8));

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(utf8.decode(response.bodyBytes));
      return list
          .map((json) => Club.fromJson(json))
          .where((club) => club.clubNo > 0)
          .toList();
    } else {
      throw Exception('지구 클럽 현황을 불러오지 못했습니다. (${response.statusCode})');
    }
  }

  Future<ClubDetailBundle> fetchClubDetail(int clubNo) async {
    final url = Uri.parse('$_baseUrl/api/yk55/clubs/$clubNo');
    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final Map<String, dynamic> json =
          jsonDecode(utf8.decode(response.bodyBytes));
      return ClubDetailBundle.fromJson(json);
    } else {
      throw Exception('클럽 상세 정보를 불러오지 못했습니다. (${response.statusCode})');
    }
  }

  Future<HonorDonorResponse> fetchHonorDonors(String donorType) async {
    final url = Uri.parse('$_baseUrl/api/yk55/honors/$donorType');
    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final Map<String, dynamic> json =
          jsonDecode(utf8.decode(response.bodyBytes));
      return HonorDonorResponse.fromJson(json);
    } else {
      throw Exception('명단 정보를 불러오지 못했습니다. (${response.statusCode})');
    }
  }

  Future<List<ConventionSummary>> fetchConventions(String convType) async {
    final url = Uri.parse('$_baseUrl/api/yk55/conventions/$convType');
    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(utf8.decode(response.bodyBytes));
      return list
          .map((json) => ConventionSummary.fromJson(json))
          .toList();
    } else {
      throw Exception('대회 목록을 불러오지 못했습니다. (${response.statusCode})');
    }
  }

  Future<ConventionDetail> fetchConventionDetail(int convNo) async {
    final url = Uri.parse('$_baseUrl/api/yk55/conventions/detail/$convNo');
    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final Map<String, dynamic> json =
          jsonDecode(utf8.decode(response.bodyBytes));
      return ConventionDetail.fromJson(json);
    } else {
      throw Exception('대회 상세 정보를 불러오지 못했습니다. (${response.statusCode})');
    }
  }

  Future<List<CharterDocSummary>> fetchCharters() async {
    final url = Uri.parse('$_baseUrl/api/yk55/charters');
    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(utf8.decode(response.bodyBytes));
      return list
          .map((json) => CharterDocSummary.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('헌장 및 제규정 목록을 불러오지 못했습니다. (${response.statusCode})');
    }
  }

  Future<CharterDocDetail> fetchCharterDetail(
    int docNo, {
    int? versionNo,
  }) async {
    final query = versionNo != null ? '?version_no=$versionNo' : '';
    final url = Uri.parse('$_baseUrl/api/yk55/charters/$docNo$query');
    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final Map<String, dynamic> json =
          jsonDecode(utf8.decode(response.bodyBytes));
      return CharterDocDetail.fromJson(json);
    } else {
      throw Exception('헌장/규정 상세 내용을 불러오지 못했습니다. (${response.statusCode})');
    }
  }

  Future<List<EncyclopediaDocSummary>> fetchEncyclopediaDocs() async {
    final url = Uri.parse('$_baseUrl/api/yk55/encyclopedia');
    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(utf8.decode(response.bodyBytes));
      return list
          .map((json) =>
              EncyclopediaDocSummary.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('라이온스 백과 목록을 불러오지 못했습니다. (${response.statusCode})');
    }
  }

  Future<EncyclopediaDocDetail> fetchEncyclopediaDetail(
    int docNo, {
    int? versionNo,
  }) async {
    final query = versionNo != null ? '?version_no=$versionNo' : '';
    final url = Uri.parse('$_baseUrl/api/yk55/encyclopedia/$docNo$query');
    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final Map<String, dynamic> json =
          jsonDecode(utf8.decode(response.bodyBytes));
      return EncyclopediaDocDetail.fromJson(json);
    } else {
      throw Exception('라이온스 백과 상세 내용을 불러오지 못했습니다. (${response.statusCode})');
    }
  }

  Future<List<NewsItem>> fetchNews({String? category, String? query}) async {
    final params = <String, String>{};
    if (category != null &&
        category.trim().isNotEmpty &&
        category.trim() != '전체') {
      params['category'] = category.trim();
    }
    if (query != null && query.trim().isNotEmpty) {
      params['q'] = query.trim();
    }
    final uri = Uri.parse('$_baseUrl/api/yk55/news').replace(
      queryParameters: params.isEmpty ? null : params,
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final List<dynamic> list = jsonDecode(utf8.decode(response.bodyBytes));
      return list
          .map((json) => NewsItem.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('최신뉴스 목록을 불러오지 못했습니다. (${response.statusCode})');
    }
  }

  Future<NewsItem> fetchNewsDetail(int newsNo) async {
    final url = Uri.parse('$_baseUrl/api/yk55/news/$newsNo');
    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final Map<String, dynamic> json =
          jsonDecode(utf8.decode(response.bodyBytes));
      return NewsItem.fromJson(json);
    } else {
      throw Exception('최신뉴스 상세 내용을 불러오지 못했습니다. (${response.statusCode})');
    }
  }
}
