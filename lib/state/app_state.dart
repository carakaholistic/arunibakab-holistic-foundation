import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class AppState extends ChangeNotifier {
  static const _kTokenKey = 'arunibakab_session_token';
  static const _kEmailKey = 'arunibakab_user_email';
  static const _kActiveCompanyKey = 'arunibakab_active_company_id';

  final ApiService _api = ApiService();

  bool _initializing = true;
  bool _syncing = false;
  String? _token;
  String? _userEmail;
  bool _isMasterAdmin = false;
  List<CompanyModel> _companies = [];
  String? _activeCompanyId;
  DateTime? _lastSyncedAt;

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
    _activeCompanyId = prefs.getString(_kActiveCompanyKey);

    if (savedToken != null && savedToken.isNotEmpty) {
      _token = savedToken;
      _userEmail = savedEmail;
      final res = await _api.getSessionData(savedToken);
      if (res.ok) {
        _applyAuthData(res.data, tokenOverride: savedToken);
      } else if (res.isSessionExpired || res.isUnregistered) {
        await _clearLocalSession();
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
    _syncing = true;
    notifyListeners();

    final res = await _api.getSessionData(_token!);
    _syncing = false;

    if (res.ok) {
      _applyAuthData(res.data, tokenOverride: _token!);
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
    _syncing = true;
    notifyListeners();

    final res = await _api.deleteCompany(
      token: _token!,
      companyId: companyId,
    );

    _syncing = false;
    if (res.ok) {
      _applyAuthData(res.data, tokenOverride: _token!);
    } else if (res.isSessionExpired || res.isUnregistered) {
      await _clearLocalSession();
    }
    notifyListeners();
    return res;
  }

  Future<void> selectCompany(String companyId) async {
    _activeCompanyId = companyId;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kActiveCompanyKey, companyId);
    notifyListeners();
  }

  void navigateTo(AppRouteId route) {
    if (currentRoute == route) return;
    if (_historyIndex < _history.length - 1) {
      _history.removeRange(_historyIndex + 1, _history.length);
    }
    _history.add(route);
    _historyIndex = _history.length - 1;
    notifyListeners();
  }

  void goBack() {
    if (!canGoBack) return;
    _historyIndex--;
    notifyListeners();
  }

  void goForward() {
    if (!canGoForward) return;
    _historyIndex++;
    notifyListeners();
  }

  Future<void> logout() async {
    final oldToken = _token;
    await _clearLocalSession();
    notifyListeners();
    if (oldToken != null && oldToken.isNotEmpty) {
      await _api.logout(oldToken);
    }
  }

  void _applyAuthData(Map<String, dynamic> data, {required String tokenOverride}) {
    _token = tokenOverride;
    if (data['email'] != null) {
      _userEmail = data['email'].toString();
    }
    _isMasterAdmin = data['isMasterAdmin'] == true;

    final rawList = (data['companies'] is List) ? (data['companies'] as List) : const [];
    _companies = rawList
        .whereType<Map<String, dynamic>>()
        .map(CompanyModel.fromJson)
        .toList();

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
    _token = null;
    _userEmail = null;
    _isMasterAdmin = false;
    _companies = [];
    _activeCompanyId = null;
    _lastSyncedAt = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kTokenKey);
    await prefs.remove(_kEmailKey);
    await prefs.remove(_kActiveCompanyKey);
  }
}
