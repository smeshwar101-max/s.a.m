import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/study_models.dart';
import '../repositories/sam_calculator_api_repository.dart';

String formatYer(double amount, {String lang = 'ar'}) {
  final rounded = amount.round();
  final str = rounded.toString();
  final buf = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buf.write(',');
    }
    buf.write(str[i]);
  }
  return lang == 'en' ? '${buf.toString()} YER' : '${buf.toString()} ر.ي';
}

class AppPreferencesController extends ChangeNotifier {
  static const _kDarkMode = 'sam_dark_mode';
  static const _kLang = 'sam_lang';
  static const _kInstallRate = 'sam_install_rate_pct';
  static const _kGroundingUsd = 'sam_grounding_usd';
  static const _kExchangeRateYer = 'sam_exchange_rate_yer';
  static const _kSessionName = 'sam_session_name';
  static const _kSessionEmail = 'sam_session_email';
  static const _kIsGuest = 'sam_is_guest';
  static const _kAuthToken = 'sam_auth_token';
  static const _kLegacyStudiesJson = 'sam_saved_studies_v1';
  static const _kStudiesPrefix = 'sam_saved_studies_user_v2_';

  static const String defaultOwnerInfo = 'صادق مشوار — SAM Calc';

  final SamCalculatorApiRepository samApiRepository = SamCalculatorApiRepository(
    baseUrl: 'https://admin-sam.onrender.com',
  );

  bool isDarkMode = false;
  String lang = 'ar';
  double installRatePct = 12.0;
  double groundingUsd = 140.0;
  double exchangeRateYer = 530.0;
  String ownerInfo = defaultOwnerInfo;
  String sessionName = '';
  String sessionEmail = '';
  bool isGuest = true;
  String? _authToken;
  int sessionRevision = 0;
  final List<SavedStudyRecord> savedStudies = [];

  bool get isEnglish => lang == 'en';
  String? get authToken => _authToken;

  String get currentAccountKey {
    if (isGuest) return 'guest';
    final email = sessionEmail.trim().toLowerCase();
    if (email.isNotEmpty) return 'email_$email';
    final name = sessionName.trim().toLowerCase();
    if (name.isNotEmpty) return 'name_$name';
    return 'guest';
  }

  String _studiesKeyFor(String accountKey) => '$_kStudiesPrefix$accountKey';

  String get greetingName {
    final raw = sessionName.trim();
    if (isGuest) return 'زائر';
    if (raw.isEmpty || raw.toLowerCase() == 'sadekmushwar') return 'صادق مشوار';
    return raw;
  }

  String get greetingText {
    return isEnglish ? 'Welcome, $greetingName' : 'مرحبا $greetingName';
  }

  List<SavedStudyRecord> _decodeStudies(String? rawJson) {
    final result = <SavedStudyRecord>[];
    if (rawJson == null || rawJson.isEmpty) return result;
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            result.add(SavedStudyRecord.fromJson(item));
          } else if (item is Map) {
            result.add(SavedStudyRecord.fromJson(Map<String, dynamic>.from(item)));
          }
        }
      }
    } catch (_) {}
    return result;
  }

  Future<void> _loadStudiesForCurrentAccount(SharedPreferences prefs) async {
    final key = _studiesKeyFor(currentAccountKey);
    var raw = prefs.getString(key);

    // ترحيل لمرة واحدة للدراسات القديمة إن وُجدت ولم يُنشأ سجل خاص بالحساب بعد
    if ((raw == null || raw.isEmpty) && !isGuest) {
      final legacy = prefs.getString(_kLegacyStudiesJson);
      if (legacy != null && legacy.isNotEmpty) {
        raw = legacy;
        await prefs.setString(key, legacy);
        await prefs.remove(_kLegacyStudiesJson);
      }
    }

    savedStudies
      ..clear()
      ..addAll(_decodeStudies(raw));
  }

  Future<void> loadSavedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getBool(_kDarkMode) ?? false;
    final savedLang = prefs.getString(_kLang) ?? 'ar';
    lang = savedLang == 'en' ? 'en' : 'ar';
    installRatePct = (prefs.getDouble(_kInstallRate) ?? 12.0).clamp(0.0, 50.0);
    groundingUsd = (prefs.getDouble(_kGroundingUsd) ?? 140.0).clamp(0.0, 2000.0);
    exchangeRateYer =
        (prefs.getDouble(_kExchangeRateYer) ?? 530.0).clamp(1.0, 100000.0);
    ownerInfo = defaultOwnerInfo;
    sessionName = prefs.getString(_kSessionName) ?? '';
    sessionEmail = prefs.getString(_kSessionEmail) ?? '';
    isGuest = prefs.getBool(_kIsGuest) ?? true;

    final savedToken = prefs.getString(_kAuthToken)?.trim();
    _authToken = (savedToken != null && savedToken.isNotEmpty) ? savedToken : null;
    samApiRepository.authToken = _authToken;

    await _loadStudiesForCurrentAccount(prefs);
    notifyListeners();
  }

  Future<void> setAuthToken(String? token) async {
    final cleaned = token?.trim();
    _authToken = (cleaned != null && cleaned.isNotEmpty) ? cleaned : null;
    samApiRepository.authToken = _authToken;
    final prefs = await SharedPreferences.getInstance();
    if (_authToken == null) {
      await prefs.remove(_kAuthToken);
    } else {
      await prefs.setString(_kAuthToken, _authToken!);
    }
  }

  Future<void> setLoggedInSession({
    required String name,
    required String email,
    required bool isGuest,
  }) async {
    final previousKey = currentAccountKey;
    sessionName = name.trim().isEmpty ? (isGuest ? 'زائر' : 'مستخدم') : name.trim();
    sessionEmail = email.trim();
    this.isGuest = isGuest;
    ownerInfo = defaultOwnerInfo;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSessionName, sessionName);
    await prefs.setString(_kSessionEmail, sessionEmail);
    await prefs.setBool(_kIsGuest, this.isGuest);

    if (previousKey != currentAccountKey) {
      sessionRevision++;
      await _loadStudiesForCurrentAccount(prefs);
    }
    notifyListeners();
  }

  Future<void> clearSession() async {
    await setAuthToken(null);
    sessionName = 'زائر';
    sessionEmail = '';
    isGuest = true;
    sessionRevision++;
    savedStudies.clear();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kSessionName, sessionName);
    await prefs.setString(_kSessionEmail, sessionEmail);
    await prefs.setBool(_kIsGuest, isGuest);
    notifyListeners();
  }

  Future<void> setLanguage(String newLang) async {
    lang = newLang == 'en' ? 'en' : 'ar';
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLang, lang);
  }

  Future<void> _persistStudies() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(savedStudies.map((e) => e.toJson()).toList());
    await prefs.setString(_studiesKeyFor(currentAccountKey), encoded);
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
    required String language,
  }) async {
    isDarkMode = darkMode;
    exchangeRateYer = exchangeRate.clamp(1.0, 100000.0);
    lang = language == 'en' ? 'en' : 'ar';
    ownerInfo = defaultOwnerInfo;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkMode, isDarkMode);
    await prefs.setDouble(_kExchangeRateYer, exchangeRateYer);
    await prefs.setString(_kLang, lang);
  }
}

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

