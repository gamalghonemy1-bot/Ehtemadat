import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'models.dart';
import 'strings.dart';

enum Role { engineer, contractor }

class AppState extends ChangeNotifier {
  String lang = 'ar';
  Role role = Role.engineer;
  List<Approval> items = [];
  final Set<int> favorites = {};

  Future<void> load() async {
    final raw = await rootBundle.loadString('assets/data/approvals.json');
    items = (json.decode(raw) as List).map((e) => Approval.fromJson(e)).toList();
    notifyListeners();
  }

  String t(String k) => tr(lang, k);
  void toggleLang() { lang = lang == 'ar' ? 'en' : 'ar'; notifyListeners(); }
  void setRole(Role r) { role = r; notifyListeners(); }
  void toggleFav(int id) {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    notifyListeners();
  }
}
