import 'dart:convert';
import 'package:http/http.dart' as http;
import 'config.dart';
import 'models.dart';

class Api {
  static Map<String, String> get _headers => {
        'X-Appwrite-Project': Config.projectId,
        'Content-Type': 'application/json',
        // identifies the Android app to Appwrite (register this package as a platform)
        'Origin': 'appwrite-android://com.malath.ehtemadat',
      };

  static String get _base =>
      '${Config.endpoint}/tablesdb/${Config.databaseId}/tables/approvals/rows';

  /// Appwrite 1.8+ expects queries as JSON strings; older servers accept "limit(100)".
  /// Try the modern format first, then the legacy one, and surface the server message.
  static Future<http.Response> _get(int offset) async {
    final formats = <Map<String, String>>[
      {
        'queries[0]': jsonEncode({'method': 'limit', 'values': [100]}),
        'queries[1]': jsonEncode({'method': 'offset', 'values': [offset]}),
      },
      {'queries[0]': 'limit(100)', 'queries[1]': 'offset($offset)'},
    ];
    http.Response? last;
    for (final q in formats) {
      last = await http
          .get(Uri.parse(_base).replace(queryParameters: q), headers: _headers)
          .timeout(const Duration(seconds: 15));
      if (last.statusCode == 200) return last;
      if (last.statusCode != 400) break;
    }
    return last!;
  }

  static Future<List<Approval>> fetchApprovals() async {
    final out = <Approval>[];
    var offset = 0;
    while (true) {
      final res = await _get(offset);
      final body = utf8.decode(res.bodyBytes);
      if (res.statusCode != 200) {
        var msg = body;
        try { msg = json.decode(body)['message'] ?? body; } catch (_) {}
        throw Exception('Appwrite ${res.statusCode}: $msg');
      }
      final rows = (json.decode(body)['rows'] as List);
      out.addAll(rows.map((e) => Approval.fromJson(e as Map<String, dynamic>)));
      if (rows.length < 100) break;
      offset += 100;
    }
    out.sort((a, b) => a.id.compareTo(b.id));
    return out;
  }
}
