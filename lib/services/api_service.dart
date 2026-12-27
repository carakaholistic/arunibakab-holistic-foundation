import 'dart:convert';
import 'package:http/http.dart' as http;
import '../widgets/clinic_loading_overlay.dart';

typedef JsonMap = Map<String, dynamic>;

class ApiResponse {
  final bool ok;
  final String? code;
  final String? error;
  final JsonMap data;

  const ApiResponse({
    required this.ok,
    this.code,
    this.error,
    this.data = const {},
  });

  bool get isUnregistered => code == 'UNREGISTERED_USER';
  bool get isSessionExpired => code == 'SESSION_EXPIRED';
}

class ApiService {
  // Injected securely at build time via GitHub Actions Secret (BACKEND_API_URL)
  static const String baseUrl = String.fromEnvironment(
    'BACKEND_API_URL',
    defaultValue: '',
  );

  static bool get isConfigured => baseUrl.trim().isNotEmpty;

  final DateTime _initializedAt = DateTime.now();
  bool _hasCheckedStartup = false;

  Future<ApiResponse> _post(
    JsonMap body, {
    bool showOverlay = true,
  }) async {
    if (!isConfigured) {
      return const ApiResponse(
        ok: false,
        error:
            'Backend Shield URL is not configured. Check the BACKEND_API_URL GitHub Secret.',
      );
    }

    Future<ApiResponse> execute() async {
      try {
        final uri = Uri.parse(baseUrl.trim());
        final response = await http
            .post(
              uri,
              headers: const {'Content-Type': 'text/plain;charset=utf-8'},
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: 30));

        final decoded = jsonDecode(response.body);
        if (decoded is! JsonMap) {
          return const ApiResponse(
            ok: false,
            error: 'Unexpected response format from clinic backend.',
          );
        }

        return ApiResponse(
          ok: decoded['ok'] == true,
          code: decoded['code']?.toString(),
          error: decoded['error']?.toString(),
          data: decoded,
        );
      } catch (_) {
        return const ApiResponse(
          ok: false,
          error:
              'Unable to connect to the clinic cloud server. Please check your internet connection and Cloudflare Shield ALLOWED_ORIGINS.',
        );
      }
    }

    if (!showOverlay) {
      return execute();
    }

    return ClinicLoadingController.instance.run(execute);
  }

  Future<ApiResponse> sendOtp(String email) {
    return _post({
      'action': 'sendOtp',
      'email': email.trim().toLowerCase(),
    });
  }

  Future<ApiResponse> verifyOtp(String email, String otp) {
    return _post({
      'action': 'verifyOtp',
      'email': email.trim().toLowerCase(),
      'otp': otp.trim(),
    });
  }

  Future<ApiResponse> getSessionData(String token, {bool? showOverlay}) {
    final isStartupCall = !_hasCheckedStartup &&
        DateTime.now().difference(_initializedAt) < const Duration(seconds: 3);
    _hasCheckedStartup = true;

    return _post(
      {
        'action': 'getSessionData',
        'token': token,
      },
      showOverlay: showOverlay ?? !isStartupCall,
    );
  }

  Future<ApiResponse> touchSession(String token) {
    return _post(
      {
        'action': 'touchSession',
        'token': token,
      },
      showOverlay: false,
    );
  }

  Future<ApiResponse> saveCompany({
    required String token,
    String? id,
    required String businessName,
    required String contactNumber,
    required String gstNumber,
    String emailAddress = '',
    required String address,
    required String pinCode,
    required String country,
    String? logoBase64,
  }) {
    final companyPayload = <String, dynamic>{
      if (id != null && id.isNotEmpty) 'id': id,
      'businessName': businessName.trim(),
      'contactNumber': contactNumber.trim(),
      'gstNumber': gstNumber.trim().toUpperCase(),
      'emailAddress': emailAddress.trim().toLowerCase(),
      'address': address.trim(),
      'pinCode': pinCode.trim(),
      'country': country.trim(),
      if (logoBase64 != null) 'logoBase64': logoBase64,
    };

    return _post({
      'action': 'saveCompany',
      'token': token,
      'company': companyPayload,
    });
  }

  Future<ApiResponse> assignRoles({
    required String token,
    required String companyId,
    required List<JsonMap> roles,
  }) {
    return _post({
      'action': 'assignRoles',
      'token': token,
      'companyId': companyId,
      'roles': roles,
    });
  }

  Future<ApiResponse> deleteCompany({
    required String token,
    required String companyId,
  }) {
    return _post({
      'action': 'deleteCompany',
      'token': token,
      'companyId': companyId,
    });
  }

  Future<ApiResponse> logout(String token, {bool showOverlay = true}) {
    return _post(
      {
        'action': 'logout',
        'token': token,
      },
      showOverlay: showOverlay,
    );
  }
}
