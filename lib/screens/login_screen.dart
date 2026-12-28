import 'package:material_ui/material_ui.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../utils/app_routes.dart';
import '../utils/role_navigation.dart';
import '../utils/validators.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/section_heading.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.authService});

  /// Optional injection for tests; defaults to the app's [AuthService].
  final AuthService? authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _passwordController =
      TextEditingController();

  late final AuthService _authService;
  late final bool _ownsAuthService;

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _ownsAuthService = widget.authService == null;
    _authService = widget.authService ?? AuthService();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    if (_ownsAuthService) {
      _authService.dispose();
    }
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _clearError(String _) {
    if (_errorMessage == null) return;
    setState(() {
      _errorMessage = null;
    });
  }

  void _openRegister() {
    Navigator.pushNamed(context, AppRoutes.register);
  }

  Future<void> _login() async {
    if (_isLoading) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _errorMessage = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _authService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      // The role comes from the backend user payload (result.user.role).
      navigateByRole(context, result.user.role.name, user: result.user);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _friendlyErrorMessage(error);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Something went wrong. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Converts API failures into safe messages suitable for display.
  String _friendlyErrorMessage(ApiException error) {
    final statusCode = error.statusCode;

    if (statusCode == 401) {
      return 'Invalid email or password.';
    }

    if (statusCode == 422) {
      return 'Please check your login details and try again.';
    }

    if (statusCode == 403) {
      return 'You are not authorized to access this account.';
    }

    if (statusCode != null && statusCode >= 500) {
      return 'Server error. Please try again later.';
    }

    if (statusCode != null) {
      return 'Unable to log in. Please check your details and try again.';
    }

    // ApiService provides safe timeout and connection messages here.
    return error.message;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color primary = theme.colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),

              child: AutofillGroup(
                child: Form(
                  key: _formKey,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. Application logo
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: primary.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.directions_bus,
                            size: 48,
                            color: primary,
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      Text(
                        'TREKSO',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: primary,
                          letterSpacing: 3,
                        ),
                      ),

                      Text(
                        'EMPLOYEE BUS APP',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 26),

                      // 2. Welcome message
                      const SectionHeading(
                        title: 'Welcome Back!',
                        subtitle: 'Enter your login credentials',
                      ),

                      const SizedBox(height: 22),

                      // 8. Error message area
                      if (_errorMessage != null) ...[
                        _ErrorBanner(message: _errorMessage!),
                        const SizedBox(height: 16),
                      ],

                      // 3. Email input field
                      CustomTextField(
                        label: 'Email Address',
                        hint: 'Enter your email',
                        prefixIcon: Icons.email_outlined,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        enabled: !_isLoading,
                        onChanged: _clearError,
                        validator: Validators.validateEmail,
                      ),

                      const SizedBox(height: 18),

                      // 4 & 5. Password field with show/hide toggle
                      CustomTextField(
                        label: 'Password',
                        hint: 'Enter your password',
                        prefixIcon: Icons.lock_outline,
                        controller: _passwordController,
                        isPassword: _obscurePassword,
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Show password'
                              : 'Hide password',
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: _isLoading
                              ? null
                              : _togglePasswordVisibility,
                        ),
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        enabled: !_isLoading,
                        onChanged: _clearError,
                        onFieldSubmitted: (_) => _login(),
                        validator: Validators.validatePassword,
                      ),

                      const SizedBox(height: 24),

                      // 6 & 9. Login button with loading indicator
                      CustomButton(
                        text: 'LOGIN',
                        onPressed: _login,
                        isLoading: _isLoading,
                      ),

                      const SizedBox(height: 14),

                      // 7. Registration navigation link
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: theme.textTheme.bodyMedium,
                          ),
                          TextButton(
                            onPressed: _isLoading ? null : _openRegister,
                            child: const Text('Register'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'TREKSO PRIVATE LIMITED',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Inline error message shown above the form when login fails.
class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFEF9A9A)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.error_outline,
              color: Color(0xFFB71C1C),
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Color(0xFFB71C1C),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}



