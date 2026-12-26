import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

class _ArunibakabAppState extends State<ArunibakabApp>
    with WidgetsBindingObserver {
  final AppState _appState = AppState();
  bool _startupSequenceDone = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    _appState.initialize();
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    WidgetsBinding.instance.removeObserver(this);
    _appState.dispose();
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      _appState.recordUserActivity();
    }
    return false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _appState.handleAppResumed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppBrand.fullName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      builder: (context, child) {
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _appState.recordUserActivity(),
          onPointerSignal: (_) => _appState.recordUserActivity(),
          child: ClinicLoadingOverlayHost(
            child: child ?? const SizedBox.shrink(),
          ),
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
