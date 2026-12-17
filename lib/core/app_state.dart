import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'ad.dart';
import 'api.dart';
import 'config.dart';
import 'distributor.dart';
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
  bool loaded = false;
  bool bootDone = false;
  bool welcomed = false;
  String? error;
  bool _favsLoaded = false;

  List<Ad> ads = [];

  // distributors network
  List<Distributor> distributors = [];
  double? userLat, userLng;
  String? locError, distError;
  bool locating = false;

  Future<void> loadDistributors() async {
    if (!Config.enabled) {
      distError = 'projectId is empty in config.dart';
      notifyListeners();
      return;
    }
    try {
      distributors = await Api.fetchDistributors();
      distError = null;
    } catch (e) {
      distError = e.toString();
    }
    notifyListeners();
  }

  Future<void> locate() async {
    locating = true;
    locError = null;
    notifyListeners();
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        locError = 'locOff';
      } else {
        var perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied) {
          perm = await Geolocator.requestPermission();
        }
        if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
          locError = 'locDenied';
        } else {
          final p = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
          );
          userLat = p.latitude;
          userLng = p.longitude;
        }
      }
    } catch (e) {
      locError = e.toString();
    }
    locating = false;
    notifyListeners();
  }

  Future<void> _loadFavs() async {
    if (_favsLoaded) return;
    _favsLoaded = true;
    try {
      final p = await SharedPreferences.getInstance();
      favorites.addAll((p.getStringList('fav') ?? []).map(int.parse));
      welcomed = p.getBool('welcomed') ?? false;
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
    if (!bootDone) {
      bootDone = true;
      notifyListeners();
    }
    if (Config.enabled) {
      try {
        items = await Api.fetchApprovals();
        try {
          ads = await Api.fetchAds();
        } catch (_) {
          ads = [];
        }
        fromServer = true;
        loaded = true;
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
    loaded = true;
    notifyListeners();
  }

  Future<void> setWelcomed() async {
    welcomed = true;
    notifyListeners();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool('welcomed', true);
    } catch (_) {}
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
