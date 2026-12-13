import 'dart:convert';
import 'package:http/http.dart' as http;
import 'ad.dart';
import 'config.dart';
import 'distributor.dart';
import 'models.dart';
import 'price.dart';

class Api {
  static Map<String, String> get _headers => {
        'X-Appwrite-Project': Config.projectId,
        'Content-Type': 'application/json',
        // identifies the Android app to Appwrite (register this package as a platform)
        'Origin': 'appwrite-android://com.malath.ehtemadat',
      };

  static String _base(String table) =>
      '${Config.endpoint}/tablesdb/${Config.databaseId}/tables/$table/rows';

  /// Appwrite 1.8+ expects queries as JSON strings; older servers accept "limit(100)".
  /// Try the modern format first, then the legacy one, and surface the server message.
  static Future<http.Response> _get(String table, int offset, {String? eqAttr, String? eqValue}) async {
    final modern = <String, String>{
      'queries[0]': jsonEncode({'method': 'limit', 'values': [100]}),
      'queries[1]': jsonEncode({'method': 'offset', 'values': [offset]}),
    };
    final legacy = <String, String>{'queries[0]': 'limit(100)', 'queries[1]': 'offset($offset)'};
    if (eqAttr != null) {
      modern['queries[2]'] = jsonEncode({'method': 'equal', 'attribute': eqAttr, 'values': [eqValue]});
      legacy['queries[2]'] = 'equal("$eqAttr", ["$eqValue"])';
    }
    final formats = <Map<String, String>>[modern, legacy];
    http.Response? last;
    for (final q in formats) {
      last = await http
          .get(Uri.parse(_base(table)).replace(queryParameters: q), headers: _headers)
          .timeout(const Duration(seconds: 15));
      if (last.statusCode == 200) return last;
      if (last.statusCode != 400) break;
    }
    return last!;
  }

  static Future<List<Map<String, dynamic>>> _fetchRows(String table, {String? eqAttr, String? eqValue}) async {
    final out = <Map<String, dynamic>>[];
    var offset = 0;
    while (true) {
      final res = await _get(table, offset, eqAttr: eqAttr, eqValue: eqValue);
      final body = utf8.decode(res.bodyBytes);
      if (res.statusCode != 200) {
        var msg = body;
        try { msg = json.decode(body)['message'] ?? body; } catch (_) {}
        throw Exception('Appwrite ${res.statusCode}: $msg');
      }
      final rows = (json.decode(body)['rows'] as List).cast<Map<String, dynamic>>();
      out.addAll(rows);
      if (rows.length < 100) break;
      offset += 100;
    }
    return out;
  }

  static Future<List<Approval>> fetchApprovals() async {
    final out = (await _fetchRows('approvals')).map(Approval.fromJson).toList();
    out.sort((a, b) => a.id.compareTo(b.id));
    return out;
  }

  static Future<List<Distributor>> fetchDistributors() async =>
      (await _fetchRows('distributors_public')).map(Distributor.fromJson).toList();

  static Future<List<PriceLine>> fetchPrices(String approvalId) async =>
      (await _fetchRows('prices', eqAttr: 'approval_id', eqValue: approvalId)).map(PriceLine.fromJson).toList();

  static Future<List<Ad>> fetchAds() async =>
      (await _fetchRows('ads')).map(Ad.fromJson).where((e) => e.isLive).toList();
}
