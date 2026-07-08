import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme.dart';
import 'core/router.dart';
import 'providers/auth_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialisation des préférences
  final prefs = await SharedPreferences.getInstance();

  final isFirstLaunch = prefs.getBool('is_first_launch') ?? true;
  final authToken = prefs.getString('auth_token');
  final userRole = prefs.getString('user_role');

  runApp(
    MultiProvider(
      providers: [
        // Transmission de prefs au constructeur du AuthProvider
        ChangeNotifierProvider(create: (_) => AuthProvider(prefs)),
      ],
      child: PointageApp(
        isFirstLaunch: isFirstLaunch,
        authToken: authToken,
        userRole: userRole,
      ),
    ),
  );
}

class PointageApp extends StatelessWidget {
  final bool isFirstLaunch;
  final String? authToken;
  final String? userRole;

  const PointageApp({
    super.key,
    required this.isFirstLaunch,
    this.authToken,
    this.userRole,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Pointage',
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router(
        isFirstLaunch: isFirstLaunch,
        authToken: authToken,
        userRole: userRole,
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}