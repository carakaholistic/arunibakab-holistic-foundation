import 'package:flutter/material.dart';
import 'screens/dashboard_shell.dart';
import 'screens/login_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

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
      home: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          if (_appState.initializing) {
            return const Scaffold(
              backgroundColor: AppColors.backgroundCream,
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppColors.primaryTeal),
                    SizedBox(height: 14),
                    Text(
                      AppBrand.fullName,
                      style: TextStyle(
                        color: AppColors.primaryTeal,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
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
