import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_logo.dart';

class LoginScreen extends StatefulWidget {
  final AppState appState;

  const LoginScreen({super.key, required this.appState});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  bool _otpStage = false;
  bool _loading = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _showUnregisteredPopup(String message) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lock_outline_rounded, color: AppColors.mutedGold),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Access Restricted',
                style: TextStyle(
                  color: AppColors.primaryTeal,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        content: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceSage,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.mutedGold),
          ),
          child: Text(
            message,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 15,
              height: 1.45,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSendOtp() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        _isError = true;
        _statusMessage = 'Please enter a valid Email Id.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _statusMessage = null;
      _isError = false;
    });

    final res = await widget.appState.requestOtp(email);
    if (!mounted) return;

    setState(() => _loading = false);

    if (res.isUnregistered) {
      await _showUnregisteredPopup(
        res.error ?? AppBrand.unregisteredMessage,
      );
      return;
    }

    if (res.ok) {
      setState(() {
        _otpStage = true;
        _otpController.clear();
        _isError = false;
        _statusMessage =
            'A 6-digit OTP has been sent to $email. Please check your inbox.';
      });
    } else {
      setState(() {
        _isError = true;
        _statusMessage = res.error ?? 'Could not send OTP. Please try again.';
      });
    }
  }

  Future<void> _handleVerifyOtp() async {
    final email = _emailController.text.trim();
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      setState(() {
        _isError = true;
        _statusMessage = 'Please enter the 6-digit OTP sent to your email.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _statusMessage = null;
      _isError = false;
    });

    final res = await widget.appState.verifyOtpAndLogin(email, otp);
    if (!mounted) return;

    setState(() => _loading = false);

    if (res.isUnregistered) {
      await _showUnregisteredPopup(
        res.error ?? AppBrand.unregisteredMessage,
      );
      return;
    }

    if (!res.ok) {
      setState(() {
        _isError = true;
        _statusMessage = res.error ?? 'Invalid OTP. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundCream,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.backgroundCream,
              AppColors.surfaceSage.withValues(alpha: 0.75),
              AppColors.backgroundCream,
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.backgroundCream,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.mutedGold, width: 1.8),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepTeal.withValues(alpha: 0.12),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Banner (BrandLogoSlot stays hidden until enabled in AppBrand)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 22,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.primaryTeal,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.mutedGold,
                            width: 2.5,
                          ),
                        ),
                      ),
                      child: const Column(
                        children: [
                          BrandLogoSlot(
                            size: 56,
                            padding: EdgeInsets.only(bottom: 12),
                          ),
                          Text(
                            AppBrand.fullName,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.backgroundCream,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Clinic Inventory, Billing & Prescription Suite',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.softGold,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Form Body
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _otpStage
                                ? 'Verify Email OTP'
                                : 'Sign In with Email OTP',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _otpStage
                                ? 'Enter the 6-digit verification code sent to ${_emailController.text.trim()}.'
                                : 'Enter your registered Email Id. to receive an automatic one-time password.',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 20),

                          if (!_otpStage) ...[
                            TextField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              autofocus: true,
                              enabled: !_loading,
                              onSubmitted: (_) => _handleSendOtp(),
                              decoration: const InputDecoration(
                                labelText: 'Email Id.',
                                hintText: 'name@example.com',
                                prefixIcon: Icon(
                                  Icons.email_outlined,
                                  color: AppColors.primaryTeal,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            ElevatedButton.icon(
                              onPressed: _loading ? null : _handleSendOtp,
                              icon: _loading
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: AppColors.backgroundCream,
                                      ),
                                    )
                                  : const Icon(Icons.send_rounded, size: 18),
                              label: Text(
                                _loading
                                    ? 'Sending OTP...'
                                    : 'Generate Email OTP',
                              ),
                            ),
                          ] else ...[
                            TextField(
                              controller: _otpController,
                              keyboardType: TextInputType.number,
                              maxLength: 6,
                              autofocus: true,
                              enabled: !_loading,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 8,
                                color: AppColors.textDark,
                              ),
                              onSubmitted: (_) => _handleVerifyOtp(),
                              decoration: const InputDecoration(
                                labelText: '6-Digit Email OTP',
                                hintText: '000000',
                                counterText: '',
                              ),
                            ),
                            const SizedBox(height: 18),
                            ElevatedButton.icon(
                              onPressed: _loading ? null : _handleVerifyOtp,
                              icon: _loading
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: AppColors.backgroundCream,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.verified_user_outlined,
                                      size: 18,
                                    ),
                              label: Text(
                                _loading
                                    ? 'Verifying...'
                                    : 'Verify OTP & Open Dashboard',
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextButton.icon(
                                  onPressed: _loading
                                      ? null
                                      : () {
                                          setState(() {
                                            _otpStage = false;
                                            _statusMessage = null;
                                          });
                                        },
                                  icon: const Icon(
                                    Icons.arrow_back_rounded,
                                    size: 16,
                                    color: AppColors.primaryTeal,
                                  ),
                                  label: const Text(
                                    'Change Email',
                                    style: TextStyle(
                                      color: AppColors.primaryTeal,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _loading ? null : _handleSendOtp,
                                  child: const Text(
                                    'Resend OTP',
                                    style: TextStyle(
                                      color: AppColors.mutedGold,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],

                          if (_statusMessage != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _isError
                                    ? AppColors.danger.withValues(alpha: 0.08)
                                    : AppColors.surfaceSage,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _isError
                                      ? AppColors.danger
                                      : AppColors.primaryTeal,
                                ),
                              ),
                              child: Text(
                                _statusMessage!,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: _isError
                                      ? AppColors.danger
                                      : AppColors.textDark,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 18),
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.cloud_done_outlined,
                                size: 15,
                                color: AppColors.minorBrightBlue,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Protected by 7-Layer Shield & Google Drive Sync',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
