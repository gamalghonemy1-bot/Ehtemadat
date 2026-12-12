import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import 'api.dart';
import 'config.dart';
import 'models.dart';
import 'strings.dart';

enum Role { engineer, contractor }

class AppState extends ChangeNotifier {
  String lang = 'ar';
  Role role = Role.engineer;
  List<Approval> items = [];
  final Set<int> favorites = {};
  final Set<int> compare = {};
  bool fromServer = false;
  String? error;
  bool _favsLoaded = false;

  Future<void> _loadFavs() async {
    if (_favsLoaded) return;
    _favsLoaded = true;
    try {
      final p = await SharedPreferences.getInstance();
      favorites.addAll((p.getStringList('fav') ?? []).map(int.parse));
    } catch (_) {}
  }

  Future<void> _saveFavs() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setStringList('fav', favorites.map((e) => e.toString()).toList());
    } catch (_) {}
  }

  Future<void> load() async {
    await _loadFavs();
    if (Config.enabled) {
      try {
        items = await Api.fetchApprovals();
        fromServer = true;
        error = null;
        notifyListeners();
        return;
      } catch (e) {
        // fall back to the bundled data when offline or not configured
        error = e.toString();
      }
    } else {
      error = 'projectId is empty in config.dart';
    }
    final raw = await rootBundle.loadString('assets/data/approvals.json');
    items = (json.decode(raw) as List).map((e) => Approval.fromJson(e)).toList();
    fromServer = false;
    notifyListeners();
  }

  String t(String k) => tr(lang, k);
  void toggleLang() { lang = lang == 'ar' ? 'en' : 'ar'; notifyListeners(); }
  void setRole(Role r) { role = r; notifyListeners(); }

  void toggleFav(int id) {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    _saveFavs();
    notifyListeners();
  }

  void toggleCompare(int id) {
    if (compare.contains(id)) {
      compare.remove(id);
    } else if (compare.length < 3) {
      compare.add(id);
    }
    notifyListeners();
  }

  void clearCompare() { compare.clear(); notifyListeners(); }
}
