import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'constants/app_colors.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/local_auth_service.dart';

/// Entry point of the application.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const VisualKelApp());
}

/// VisualKelApp is the root widget of the application.
/// It configures the overall theme and the home screen.
class VisualKelApp extends StatelessWidget {
  const VisualKelApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Visual Kel',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'SF Pro Display',
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.accent),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        backgroundColor: AppColors.surface,
      ),
    ),
    home: const AuthWrapper(),
  );
}

/// AuthWrapper decides whether to show the LoginScreen or the HomeScreen
/// based on the user's current authentication status via Firebase.
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final LocalAuthService _auth = LocalAuthService();
  bool? _isLoggedIn;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final loggedIn = await _auth.isLoggedIn();
    if (mounted) {
      setState(() {
        _isLoggedIn = loggedIn;
      });
    }
  }

  void _handleLogout() {
    _auth.logout().then((_) {
      _checkLoginStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoggedIn == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.accent)),
      );
    }

    if (_isLoggedIn == true) {
      return _AnimatedHomeScreen(onLogout: _handleLogout);
    } else {
      return LoginScreen(onLogin: _checkLoginStatus);
    }
  }
}

/// _AnimatedHomeScreen wraps the HomeScreen with fade and slide transitions
/// for a smoother entrance after login.
class _AnimatedHomeScreen extends StatefulWidget {
  final VoidCallback onLogout;

  const _AnimatedHomeScreen({required this.onLogout});

  @override
  State<_AnimatedHomeScreen> createState() => _AnimatedHomeScreenState();
}

class _AnimatedHomeScreenState extends State<_AnimatedHomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    child: SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.1),
        end: Offset.zero,
      ).animate(CurvedAnimation(
          parent: _controller, curve: Curves.easeOutQuint)),
      child: HomeScreen(onLogout: widget.onLogout),
    ),
  );
}