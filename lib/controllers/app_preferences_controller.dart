import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/study_models.dart';

String formatYer(double amount) {
  final rounded = amount.round();
  final str = rounded.toString();
  final buf = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buf.write(',');
    }
    buf.write(str[i]);
  }
  return '${buf.toString()} ر.ي';
}

class AppPreferencesController extends ChangeNotifier {
  static const _kDarkMode = 'sam_dark_mode';
  static const _kInstallRate = 'sam_install_rate_pct';
  static const _kGroundingUsd = 'sam_grounding_usd';
  static const _kExchangeRateYer = 'sam_exchange_rate_yer';
  static const _kOwnerInfo = 'sam_owner_info';
  static const _kStudiesJson = 'sam_saved_studies_v1';

  bool isDarkMode = false;
  double installRatePct = 12.0;
  double groundingUsd = 140.0;
  double exchangeRateYer = 530.0;
  String ownerInfo = '';
  final List<SavedStudyRecord> savedStudies = [];

  Future<void> loadSavedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getBool(_kDarkMode) ?? false;
    installRatePct = (prefs.getDouble(_kInstallRate) ?? 12.0).clamp(0.0, 50.0);
    groundingUsd = (prefs.getDouble(_kGroundingUsd) ?? 140.0).clamp(0.0, 2000.0);
    exchangeRateYer = (prefs.getDouble(_kExchangeRateYer) ?? 530.0).clamp(1.0, 100000.0);
    ownerInfo = prefs.getString(_kOwnerInfo) ?? '';

    final rawStudies = prefs.getString(_kStudiesJson);
    savedStudies.clear();
    if (rawStudies != null && rawStudies.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawStudies);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map<String, dynamic>) {
              savedStudies.add(SavedStudyRecord.fromJson(item));
            }
          }
        }
      } catch (_) {}
    }
  }

  Future<void> _persistStudies() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(savedStudies.map((e) => e.toJson()).toList());
    await prefs.setString(_kStudiesJson, encoded);
  }

  Future<void> addStudyRecord(SavedStudyRecord record) async {
    savedStudies.insert(0, record);
    notifyListeners();
    await _persistStudies();
  }

  Future<void> deleteStudyAt(int index) async {
    if (index < 0 || index >= savedStudies.length) return;
    savedStudies.removeAt(index);
    notifyListeners();
    await _persistStudies();
  }

  Future<void> clearAllStudies() async {
    savedStudies.clear();
    notifyListeners();
    await _persistStudies();
  }

  Future<void> toggleDarkMode(bool value) async {
    isDarkMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkMode, isDarkMode);
  }

  Future<void> saveAll({
    required bool darkMode,
    required double exchangeRate,
    required String ownerDetails,
  }) async {
    isDarkMode = darkMode;
    exchangeRateYer = exchangeRate.clamp(1.0, 100000.0);
    ownerInfo = ownerDetails.trim();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkMode, isDarkMode);
    await prefs.setDouble(_kExchangeRateYer, exchangeRateYer);
    await prefs.setString(_kOwnerInfo, ownerInfo);
  }
}

final AppPreferencesController samPrefs = AppPreferencesController();

final AppPreferencesController samPrefs = AppPreferencesController();

double calcStandardCableMm2({
  required double amps,
  required double distanceMeters,
  required double voltage,
  required bool isCopper,
  required double allowedDropPct,
  required bool isThreePhase,
}) {
  const stdSizes = [2.5, 4.0, 6.0, 10.0, 16.0, 25.0, 35.0, 50.0, 70.0, 95.0, 120.0, 150.0, 185.0, 240.0];
  final rho = isCopper ? 0.0175 : 0.0283;
  final factor = isThreePhase ? 1.732 : 2.0;
  final maxDropV = max(voltage * (allowedDropPct / 100.0), 0.1);
  final exactMm2 = (factor * max(distanceMeters, 0.1) * max(amps, 0.1) * rho) / maxDropV;
  for (final size in stdSizes) {
    if (size >= exactMm2) return size;
  }
  return 240.0;
}
