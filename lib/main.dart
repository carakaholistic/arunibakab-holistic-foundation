import 'package:flutter/material.dart';
import 'screens/dashboard_shell.dart';
import 'screens/login_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/clinic_loading_overlay.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ArunibakabApp());
}

class ArunibakabApp extends StatefulWidget {
  const ArunibakabApp({super.key});

  @override
  State<ArunibakabApp> createState() => _ArunibakabAppState();
}

class _ArunibakabAppState extends State<ArunibakabApp> {
  final AppState _appState = AppState();
  bool _startupSequenceDone = false;

  @override
  void initState() {
    super.initState();
    _appState.initialize();
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppBrand.fullName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      builder: (context, child) {
        return ClinicLoadingOverlayHost(
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          if (_appState.initializing || !_startupSequenceDone) {
            return ClinicStartupLoader(
              isAppReady: !_appState.initializing,
              onComplete: () {
                if (mounted && !_startupSequenceDone) {
                  setState(() => _startupSequenceDone = true);
                }
              },
            );
          }

          if (!_appState.isLoggedIn) {
            return LoginScreen(appState: _appState);
          }

          return DashboardShell(appState: _appState);
        },
      ),
    );
  }
}
