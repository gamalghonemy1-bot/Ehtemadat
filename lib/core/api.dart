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

  static Future<List<Approval>> fetchApprovals() async {
    final out = <Approval>[];
    var offset = 0;
    while (true) {
      final uri = Uri.parse(
              '${Config.endpoint}/tablesdb/${Config.databaseId}/tables/approvals/rows')
          .replace(queryParameters: {
        'queries[0]': 'limit(100)',
        'queries[1]': 'offset($offset)',
      });
      final res = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) throw Exception('Appwrite ${res.statusCode}');
      final docs = (json.decode(utf8.decode(res.bodyBytes))['rows'] as List);
      out.addAll(docs.map((e) => Approval.fromJson(e as Map<String, dynamic>)));
      if (docs.length < 100) break;
      offset += 100;
    }
    out.sort((a, b) => a.id.compareTo(b.id));
    return out;
  }
}
