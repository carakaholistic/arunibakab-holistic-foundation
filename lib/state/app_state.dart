import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class AppState extends ChangeNotifier {
  static const _kTokenKey = 'arunibakab_session_token';
  static const _kEmailKey = 'arunibakab_user_email';
  static const _kActiveCompanyKey = 'arunibakab_active_company_id';
  static const _kLastActiveAtKey = 'arunibakab_last_active_at_ms';

  static const Duration sessionTimeout = Duration(hours: 24);
  static const Duration _serverTouchInterval = Duration(minutes: 15);
  static const Duration _localPersistThrottle = Duration(seconds: 30);

  final ApiService _api = ApiService();

  bool _initializing = true;
  bool _syncing = false;
  String? _token;
  String? _userEmail;
  bool _isMasterAdmin = false;
  List<CompanyModel> _companies = [];
  String? _activeCompanyId;
  DateTime? _lastSyncedAt;

  // Rolling 24-hour device session tracking
  DateTime? _lastActiveAt;
  DateTime? _lastPersistedActiveAt;
  DateTime? _lastServerTouchAt;
  bool _touchInFlight = false;
  Timer? _idleWatchdogTimer;

  // Browser-like Back & Forward menu history stack
  final List<AppRouteId> _history = [AppRouteId.dashboard];
  int _historyIndex = 0;

  bool get initializing => _initializing;
  bool get syncing => _syncing;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;
  String get userEmail => _userEmail ?? '';
  bool get isMasterAdmin => _isMasterAdmin;
  List<CompanyModel> get companies => List.unmodifiable(_companies);
  DateTime? get lastSyncedAt => _lastSyncedAt;

  AppRouteId get currentRoute => _history[_historyIndex];
  bool get canGoBack => _historyIndex > 0;
  bool get canGoForward => _historyIndex < _history.length - 1;

  CompanyModel? get activeCompany {
    if (_companies.isEmpty) return null;
    if (_activeCompanyId != null) {
      for (final c in _companies) {
        if (c.id == _activeCompanyId) return c;
      }
    }
    return _companies.first;
  }

  Future<void> initialize() async {
    _initializing = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(_kTokenKey);
    final savedEmail = prefs.getString(_kEmailKey);
    final savedLastActiveMs = prefs.getInt(_kLastActiveAtKey);
    _activeCompanyId = prefs.getString(_kActiveCompanyKey);

    if (savedToken != null && savedToken.isNotEmpty) {
      final now = DateTime.now();
      final lastActive = savedLastActiveMs != null
          ? DateTime.fromMillisecondsSinceEpoch(savedLastActiveMs)
          : null;

      if (lastActive != null && now.difference(lastActive) >= sessionTimeout) {
        await _clearLocalSession();
        unawaited(_api.logout(savedToken, showOverlay: false));
      } else {
        _token = savedToken;
        _userEmail = savedEmail;
        _lastActiveAt = lastActive ?? now;

        final res = await _api.getSessionData(savedToken);
        if (res.ok) {
          _applyAuthData(res.data, tokenOverride: savedToken);
          await _markServerConfirmedActivity();
          _startIdleWatchdog();
        } else if (res.isSessionExpired || res.isUnregistered) {
          await _clearLocalSession();
        } else {
          // Offline / temporary network issue while still within local 24h window
          await _persistLastActive(now);
          _startIdleWatchdog();
        }
      }
    }

    _initializing = false;
    notifyListeners();
  }

  Future<ApiResponse> requestOtp(String email) {
    return _api.sendOtp(email);
  }

  Future<ApiResponse> verifyOtpAndLogin(String email, String otp) async {
    final res = await _api.verifyOtp(email, otp);
    if (res.ok) {
      final newToken = (res.data['token'] ?? '').toString();
      _applyAuthData(res.data, tokenOverride: newToken);
      await _persistSession();
      await _markServerConfirmedActivity();
      _startIdleWatchdog();
      _history
        ..clear()
        ..add(AppRouteId.dashboard);
      _historyIndex = 0;
      notifyListeners();
    }
    return res;
  }

  Future<ApiResponse> syncNow() async {
    if (!isLoggedIn) {
      return const ApiResponse(ok: false, error: 'Not logged in.');
    }
    if (await checkSessionTimeout()) {
      return const ApiResponse(
        ok: false,
        code: 'SESSION_EXPIRED',
        error: 'Session expired after 24 hours of inactivity.',
      );
    }

    _syncing = true;
    notifyListeners();

    final res = await _api.getSessionData(_token!);
    _syncing = false;

    if (res.ok) {
      _applyAuthData(res.data, tokenOverride: _token!);
      await _markServerConfirmedActivity();
    } else if (res.isSessionExpired || res.isUnregistered) {
      await _clearLocalSession();
    }
    notifyListeners();
    return res;
  }

  Future<ApiResponse> saveCompany({
    String? id,
    required String businessName,
    required String contactNumber,
    required String gstNumber,
    required String address,
    required String pinCode,
    required String country,
    String? logoBase64,
  }) async {
    if (!isLoggedIn) {
      return const ApiResponse(ok: false, error: 'Not logged in.');
    }
    if (await checkSessionTimeout()) {
      return const ApiResponse(
        ok: false,
        code: 'SESSION_EXPIRED',
        error: 'Session expired after 24 hours of inactivity.',
      );
    }

    _syncing = true;
    notifyListeners();

    final res = await _api.saveCompany(
      token: _token!,
      id: id,
      businessName: businessName,
      contactNumber: contactNumber,
      gstNumber: gstNumber,
      address: address,
      pinCode: pinCode,
      country: country,
      logoBase64: logoBase64,
    );

    _syncing = false;
    if (res.ok) {
      _applyAuthData(res.data, tokenOverride: _token!);
      await _markServerConfirmedActivity();
      final savedId = res.data['companyId']?.toString();
      if (savedId != null && savedId.isNotEmpty) {
        await selectCompany(savedId);
      }
    } else if (res.isSessionExpired || res.isUnregistered) {
      await _clearLocalSession();
    }
    notifyListeners();
    return res;
  }

  Future<ApiResponse> assignRoles({
    required String companyId,
    required List<StaffRoleEntry> roles,
  }) async {
    if (!isLoggedIn) {
      return const ApiResponse(ok: false, error: 'Not logged in.');
    }
    if (await checkSessionTimeout()) {
      return const ApiResponse(
        ok: false,
        code: 'SESSION_EXPIRED',
        error: 'Session expired after 24 hours of inactivity.',
      );
    }

    _syncing = true;
    notifyListeners();

    final res = await _api.assignRoles(
      token: _token!,
      companyId: companyId,
      roles: roles.map((r) => r.toJson()).toList(),
    );

    _syncing = false;
    if (res.ok) {
      _applyAuthData(res.data, tokenOverride: _token!);
      await _markServerConfirmedActivity();
    } else if (res.isSessionExpired || res.isUnregistered) {
      await _clearLocalSession();
    }
    notifyListeners();
    return res;
  }

  Future<ApiResponse> deleteCompany(String companyId) async {
    if (!isLoggedIn) {
      return const ApiResponse(ok: false, error: 'Not logged in.');
    }
    if (await checkSessionTimeout()) {
      return const ApiResponse(
        ok: false,
        code: 'SESSION_EXPIRED',
        error: 'Session expired after 24 hours of inactivity.',
      );
    }

    _syncing = true;
    notifyListeners();

    final res = await _api.deleteCompany(
      token: _token!,
      companyId: companyId,
    );

    _syncing = false;
    if (res.ok) {
      _applyAuthData(res.data, tokenOverride: _token!);
      await _markServerConfirmedActivity();
    } else if (res.isSessionExpired || res.isUnregistered) {
      await _clearLocalSession();
    }
    notifyListeners();
    return res;
  }

  Future<void> selectCompany(String companyId) async {
    recordUserActivity();
    _activeCompanyId = companyId;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kActiveCompanyKey, companyId);
    notifyListeners();
  }

  void navigateTo(AppRouteId route) {
    recordUserActivity();
    if (currentRoute == route) return;
    if (_historyIndex < _history.length - 1) {
      _history.removeRange(_historyIndex + 1, _history.length);
    }
    _history.add(route);
    _historyIndex = _history.length - 1;
    notifyListeners();
  }

  void goBack() {
    recordUserActivity();
    if (!canGoBack) return;
    _historyIndex--;
    notifyListeners();
  }

  void goForward() {
    recordUserActivity();
    if (!canGoForward) return;
    _historyIndex++;
    notifyListeners();
  }

  /// Called on user interaction (tap, click, scroll, keypress, navigation).
  /// Immediately logs out if 24 hours of inactivity already elapsed; otherwise
  /// refreshes the local timer and silently extends the server timer (throttled).
  void recordUserActivity() {
    if (!isLoggedIn || _initializing) return;

    final now = DateTime.now();
    if (_lastActiveAt != null &&
        now.difference(_lastActiveAt!) >= sessionTimeout) {
      unawaited(_expireIdleSession());
      return;
    }

    _lastActiveAt = now;

    if (_lastPersistedActiveAt == null ||
        now.difference(_lastPersistedActiveAt!) >= _localPersistThrottle) {
      _lastPersistedActiveAt = now;
      unawaited(_persistLastActive(now));
    }

    if (!_touchInFlight &&
        (_lastServerTouchAt == null ||
            now.difference(_lastServerTouchAt!) >= _serverTouchInterval)) {
      unawaited(_silentTouchServerSession());
    }
  }

  /// Called when the app returns from background or device wakes from sleep.
  Future<void> handleAppResumed() async {
    if (!isLoggedIn || _initializing) return;
    final expired = await checkSessionTimeout();
    if (!expired) {
      recordUserActivity();
    }
  }

  /// Checks whether 24 hours of inactivity have elapsed on this device.
  Future<bool> checkSessionTimeout() async {
    if (!isLoggedIn) return false;
    final last = _lastActiveAt;
    if (last != null && DateTime.now().difference(last) >= sessionTimeout) {
      await _expireIdleSession();
      return true;
    }
    return false;
  }

  Future<void> _expireIdleSession() async {
    final oldToken = _token;
    await _clearLocalSession();
    notifyListeners();
    if (oldToken != null && oldToken.isNotEmpty) {
      unawaited(_api.logout(oldToken, showOverlay: false));
    }
  }

  Future<void> _silentTouchServerSession() async {
    final activeToken = _token;
    if (activeToken == null || activeToken.isEmpty || _touchInFlight) return;
    _touchInFlight = true;
    try {
      final res = await _api.touchSession(activeToken);
      if (_token != activeToken) return;

      if (res.ok) {
        _lastServerTouchAt = DateTime.now();
      } else if (res.isSessionExpired || res.isUnregistered) {
        await _clearLocalSession();
        notifyListeners();
      }
    } finally {
      _touchInFlight = false;
    }
  }

  Future<void> _markServerConfirmedActivity() async {
    final now = DateTime.now();
    _lastActiveAt = now;
    _lastServerTouchAt = now;
    _lastPersistedActiveAt = now;
    await _persistLastActive(now);
  }

  Future<void> _persistLastActive(DateTime timestamp) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kLastActiveAtKey, timestamp.millisecondsSinceEpoch);
  }

  void _startIdleWatchdog() {
    _idleWatchdogTimer?.cancel();
    _idleWatchdogTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => unawaited(checkSessionTimeout()),
    );
  }

  void _stopIdleWatchdog() {
    _idleWatchdogTimer?.cancel();
    _idleWatchdogTimer = null;
  }

  Future<void> logout() async {
    final oldToken = _token;
    await _clearLocalSession();
    notifyListeners();
    if (oldToken != null && oldToken.isNotEmpty) {
      await _api.logout(oldToken);
    }
  }

  void _applyAuthData(
    Map<String, dynamic> data, {
    required String tokenOverride,
  }) {
    _token = tokenOverride;
    if (data['email'] != null) {
      _userEmail = data['email'].toString();
    }
    _isMasterAdmin = data['isMasterAdmin'] == true;

    final rawList =
        (data['companies'] is List) ? (data['companies'] as List) : const [];
    final List<CompanyModel> parsedCompanies = [];
    for (final item in rawList) {
      if (item is Map<String, dynamic>) {
        parsedCompanies.add(CompanyModel.fromJson(item));
      }
    }
    _companies = parsedCompanies;

    if (_companies.isEmpty) {
      _activeCompanyId = null;
    } else if (_activeCompanyId == null ||
        !_companies.any((c) => c.id == _activeCompanyId)) {
      _activeCompanyId = _companies.first.id;
    }
    _lastSyncedAt = DateTime.now();
  }

  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (_token != null) await prefs.setString(_kTokenKey, _token!);
    if (_userEmail != null) await prefs.setString(_kEmailKey, _userEmail!);
    if (_activeCompanyId != null) {
      await prefs.setString(_kActiveCompanyKey, _activeCompanyId!);
    }
  }

  Future<void> _clearLocalSession() async {
    _stopIdleWatchdog();
    _token = null;
    _userEmail = null;
    _isMasterAdmin = false;
    _companies = [];
    _activeCompanyId = null;
    _lastSyncedAt = null;
    _lastActiveAt = null;
    _lastPersistedActiveAt = null;
    _lastServerTouchAt = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kTokenKey);
    await prefs.remove(_kEmailKey);
    await prefs.remove(_kActiveCompanyKey);
    await prefs.remove(_kLastActiveAtKey);
  }

  @override
  void dispose() {
    _stopIdleWatchdog();
    super.dispose();
  }
}
