import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../widgets/glass_morphism.dart';
import '../services/local_auth_service.dart';
import 'register_screen.dart';

/// LoginScreen handles user authentication by providing fields for 
/// username and password, and navigating to the registration screen.
class LoginScreen extends StatefulWidget {
  // Callback function triggered when the user successfully logs in.
  final VoidCallback onLogin; 

  const LoginScreen({super.key, required this.onLogin});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  // Controllers to manage input values for the login fields.
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  
  // Animation controller for the logo's subtle scaling effect.
  late final AnimationController _animationController;
  
  // State variables for managing UI state.
  bool _isLoading = false;
  bool _obscurePassword = true; 

  // Local authentication service instance.
  final LocalAuthService _auth = LocalAuthService();

  @override
  void initState() {
    super.initState();
    // Initialize the logo animation to pulse continuously.
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    // Dispose resources to prevent memory leaks.
    _usernameController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  /// Executes the login process using the provided credentials.
  Future<void> _login() async {
    setState(() => _isLoading = true);
    try {
      // Call the authentication service to verify credentials.
      final success = await _auth.login(
        _usernameController.text.trim(),
        _passwordController.text,
      );

      if (success) {
        // Notify the parent widget (AuthWrapper) of a successful login.
        widget.onLogin(); 
      } else {
        // Show an error message if the login attempt fails.
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invalid username or password'), backgroundColor: Colors.redAccent),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Navigates the user to the registration screen.
  Future<void> _goToRegister() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated logo with a pulse effect and gradient text.
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (_, __) => Transform.scale(
                    scale: 1.0 + Tween(begin: 0.0, end: 0.05).animate(_animationController).value,
                    child: ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [AppColors.primary, AppColors.accent],
                      ).createShader(bounds),
                      child: const Text(
                        'VISUAL KEL',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 48),

                // Glassmorphism container for the login form.
                GlassMorphism(
                  blur: 34,
                  opacity: 0.15,
                  borderRadius: BorderRadius.circular(28),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Welcome Back',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      // Username input field.
                      TextField(
                        controller: _usernameController,
                        decoration: InputDecoration(
                          labelText: 'Username',
                          prefixIcon: const Icon(Icons.person_outline, color: AppColors.iconDefault),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: AppColors.surfaceVariant,
                        ),
                        enabled: !_isLoading,
                      ),
                      const SizedBox(height: 16),

                      // Password input field with a visibility toggle.
                      TextField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline, color: AppColors.iconDefault),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off : Icons.visibility,
                              color: AppColors.iconDefault,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: AppColors.surfaceVariant,
                        ),
                        obscureText: _obscurePassword,
                        enabled: !_isLoading,
                      ),
                      const SizedBox(height: 28),

                      // Login button or loading indicator.
                      _isLoading
                          ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
                          : ElevatedButton(
                        onPressed: _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'Log In',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Link to navigate to the registration screen.
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    GestureDetector(
                      onTap: _isLoading ? null : _goToRegister,
                      child: Text(
                        'Sign Up',
                        style: TextStyle(
                          color: _isLoading ? AppColors.textHint : AppColors.accent,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
