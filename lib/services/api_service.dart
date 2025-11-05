import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article.dart';
import '../models/buyer.dart';
import 'auth_service.dart';

class ApiService {
  // Use the provided production API endpoint for fetching news
  static const String _newsUrl = 'https://southeastasiaagriculture.com/api/v1/get_news.php';

  /// Fetch list of articles from the server.
  /// The API may return either a top-level JSON array or an object with a `data` field.
  static Future<List<Article>> fetchArticles({int page = 1}) async {
    final uri = Uri.parse(_newsUrl).replace(queryParameters: {'page': page.toString()});
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Failed to fetch articles: ${res.statusCode}');
    }

    final body = res.body;
    final dynamic decoded = json.decode(body);

    List<dynamic> list;
    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map && decoded['data'] is List) {
      list = decoded['data'] as List<dynamic>;
    } else if (decoded is Map && decoded['news'] is List) {
      list = decoded['news'] as List<dynamic>;
    } else {
      // try to find the first list value
      final firstList = (decoded is Map)
          ? decoded.values.firstWhere((v) => v is List, orElse: () => null)
          : null;
      if (firstList is List) {
        list = firstList;
      } else {
        throw Exception('Unexpected API response format');
      }
    }

    return list.map((e) {
      if (e is Map<String, dynamic>) return Article.fromJson(e);
      if (e is Map) return Article.fromJson(Map<String, dynamic>.from(e));
      throw Exception('Invalid article item');
    }).toList();
  }

  /// Search articles on the server by query string. If q is empty returns an empty list.
  static Future<List<Article>> searchArticles(String q, {int page = 1}) async {
    final qtrim = q.trim();
    if (qtrim.isEmpty) return [];
    final uri = Uri.parse(_newsUrl).replace(queryParameters: {'q': qtrim, 'page': page.toString()});
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Failed to search articles: ${res.statusCode}');
    }

    final body = res.body;
    final dynamic decoded = json.decode(body);

    List<dynamic> list;
    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map && decoded['data'] is List) {
      list = decoded['data'] as List<dynamic>;
    } else if (decoded is Map && decoded['news'] is List) {
      list = decoded['news'] as List<dynamic>;
    } else {
      final firstList = (decoded is Map)
          ? decoded.values.firstWhere((v) => v is List, orElse: () => null)
          : null;
      if (firstList is List) {
        list = firstList;
      } else {
        throw Exception('Unexpected API response format');
      }
    }

    return list.map((e) {
      if (e is Map<String, dynamic>) return Article.fromJson(e);
      if (e is Map) return Article.fromJson(Map<String, dynamic>.from(e));
      throw Exception('Invalid article item');
    }).toList();
  }

  /// Resolve image path returned by API into a full URL.
  /// If the API returns an absolute URL it is returned as-is.
  /// If it's a relative path, it is resolved against the site base.
  static String resolveImageUrl(String? imagePath) {
    const siteBase = 'https://southeastasiaagriculture.com';
    final img = (imagePath ?? '').trim();
    if (img.isEmpty) return '$siteBase/assets/default_news.png';
    if (img.startsWith('http://') || img.startsWith('https://')) return img;
    if (img.startsWith('/')) return siteBase + img;
    return '$siteBase/$img';
  }

  /// Fetch buyers guide entries. If [q] is provided it will be sent as `q` query param.
  static Future<List<Buyer>> getBuyersGuide({String q = '', int page = 1}) async {
    const _buyersUrl = 'https://southeastasiaagriculture.com/api/v1/buyers_guide.php';
    final params = <String, String>{'page': page.toString()};
    if (q.trim().isNotEmpty) params['q'] = q.trim();
    final uri = Uri.parse(_buyersUrl).replace(queryParameters: params);
    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('Failed to fetch buyers guide: ${res.statusCode}');

    final dynamic decoded = json.decode(res.body);
    List<dynamic> list;
    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map && decoded['data'] is List) {
      list = decoded['data'] as List<dynamic>;
    } else if (decoded is Map && decoded['buyers'] is List) {
      list = decoded['buyers'] as List<dynamic>;
    } else {
      final firstList = (decoded is Map)
          ? decoded.values.firstWhere((v) => v is List, orElse: () => null)
          : null;
      if (firstList is List) {
        list = firstList;
      } else {
        throw Exception('Unexpected buyers guide API format');
      }
    }

    return list.map((e) {
      if (e is Map<String, dynamic>) return Buyer.fromJson(e);
      if (e is Map) return Buyer.fromJson(Map<String, dynamic>.from(e));
      throw Exception('Invalid buyers guide item');
    }).toList();
  }

  /// Fetch all distinct filter options for buyers guide (categories, subcategories, countries).
  /// Expected response format:
  /// { "status":"success", "categories": [...], "subcategories": [...], "countries": [...] }
  static Future<Map<String, List<String>>> getBuyersGuideOptions() async {
    const _optsUrl = 'https://southeastasiaagriculture.com/api/v1/buyers_guide_options.php';
    final uri = Uri.parse(_optsUrl);
    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('Failed to fetch buyers guide options: ${res.statusCode}');
    final dynamic decoded = json.decode(res.body);
    if (decoded is Map) {
      List<String> parseList(dynamic v) {
        if (v is List) return v.map((e) => e?.toString() ?? '').where((s) => s.isNotEmpty).toList();
        return [];
      }

      return {
        'categories': parseList(decoded['categories']),
        'subcategories': parseList(decoded['subcategories']),
        'countries': parseList(decoded['countries']),
      };
    }

    throw Exception('Unexpected options API format');
  }

  /// Fetch notifications for the current authenticated user.
  /// Returns a map containing:
  ///  - notifications: List<Map<String, dynamic>>
  ///  - page, per_page, total, total_pages
  static Future<Map<String, dynamic>> fetchNotifications({int page = 1, int perPage = 20, bool unreadOnly = false, String q = ''}) async {
    // Endpoint: singular `notification.php` (server uses this path)
    const _url = 'https://southeastasiaagriculture.com/api/v1/notification.php';
    final params = <String, String>{'page': page.toString(), 'per_page': perPage.toString()};
    if (unreadOnly) params['unread'] = '1';
    if (q.trim().isNotEmpty) params['q'] = q.trim();

    final uri = Uri.parse(_url).replace(queryParameters: params);
    final token = await AuthService.getToken();
    final headers = token != null ? {'Authorization': 'Bearer $token'} : <String, String>{};

    final res = await http.get(uri, headers: headers);
    if (res.statusCode != 200) throw Exception('Failed to fetch notifications: ${res.statusCode}');

    final dynamic decoded = json.decode(res.body);

    // Normalize response to a list and metadata
    List<dynamic> list = [];
    int respPage = page;
    int respPerPage = perPage;
    int respTotal = 0;

    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map) {
      if (decoded['notifications'] is List) list = decoded['notifications'] as List<dynamic>;
      else if (decoded['data'] is List) list = decoded['data'] as List<dynamic>;
      else if (decoded['items'] is List) list = decoded['items'] as List<dynamic>;
      else {
        final firstList = decoded.values.firstWhere((v) => v is List, orElse: () => null);
        if (firstList is List) list = firstList;
      }

      respPage = (decoded['page'] is int) ? decoded['page'] as int : (int.tryParse('${decoded['page']}') ?? page);
      respPerPage = (decoded['per_page'] is int) ? decoded['per_page'] as int : (int.tryParse('${decoded['per_page']}') ?? perPage);
      respTotal = (decoded['total'] is int) ? decoded['total'] as int : (int.tryParse('${decoded['total']}') ?? 0);
    }

    final items = list.map((e) {
      if (e is Map<String, dynamic>) return Map<String, dynamic>.from(e);
      if (e is Map) return Map<String, dynamic>.from(Map<String, dynamic>.from(e));
      return <String, dynamic>{};
    }).toList();

    for (var item in items) {
      if (item.containsKey('data') && item['data'] != null && item['data'] is String) {
        try {
          final decodedData = json.decode(item['data']);
          item['data'] = decodedData;
        } catch (_) {
          // leave as-is
        }
      }
    }

    return {
      'notifications': items,
      'page': respPage,
      'per_page': respPerPage,
      'total': respTotal == 0 ? items.length : respTotal,
      'total_pages': (respPerPage > 0) ? (respTotal > 0 ? (respTotal / respPerPage).ceil() : 1) : 1,
    };
  }

  /// Mark notifications as read. Provide either a list of ids or set markAll=true to mark all unread.
  static Future<int> markNotificationsRead({List<int>? ids, bool markAll = false}) async {
    const _url = 'https://southeastasiaagriculture.com/api/v1/notification_mark_read.php';
    final token = await AuthService.getToken();
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token != null) headers['Authorization'] = 'Bearer $token';

    final body = <String, dynamic>{};
    if (markAll) body['mark_all'] = true;
    if (ids != null && ids.isNotEmpty) body['ids'] = ids;

    final res = await http.post(Uri.parse(_url), headers: headers, body: json.encode(body));
    if (res.statusCode != 200) throw Exception('Failed to mark notifications read: ${res.statusCode}');

    final dynamic decoded = json.decode(res.body);
    if (decoded is Map && decoded['success'] == true) {
      return (decoded['updated'] is int) ? decoded['updated'] as int : 0;
    }

    throw Exception('Unexpected mark-read API response');
  }

  /// Fetch the latest market row (single object) used on the home screen.
  /// Returns the decoded `data` object from the API.
  static Future<Map<String, dynamic>> fetchLatestMarket() async {
    const _url = 'https://southeastasiaagriculture.com/api/v1/latest_market.php';
    final uri = Uri.parse(_url);
    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('Failed to fetch latest market: ${res.statusCode}');
    final dynamic decoded = json.decode(res.body);
    if (decoded is Map && decoded['status'] == 'success' && decoded['data'] is Map) {
      return Map<String, dynamic>.from(decoded['data'] as Map);
    }
    throw Exception('Unexpected latest market API format');
  }

  /// Save FCM token to server. If user is authenticated, the token will be associated with the user.
  static Future<bool> saveFcmToken({required String fcmToken, String? platform}) async {
    const _url = 'https://southeastasiaagriculture.com/api/v1/save_fcm_token.php';
    final uri = Uri.parse(_url);
    final token = await AuthService.getToken();
    final body = <String, String>{'fcm_token': fcmToken};
    if (platform != null) body['platform'] = platform;
    if (token != null) body['token'] = token;

    try {
      // Protect against slow or hanging network requests by using a short timeout.
      final res = await http.post(uri, body: body).timeout(const Duration(seconds: 5));
      if (res.statusCode != 200) return false;
      final j = json.decode(res.body);
      if (j is Map && j['status'] == 'success') return true;
      return false;
    } catch (_) {
      // On timeout or any other error, return false rather than throwing so callers can continue.
      return false;
    }
  }
}
