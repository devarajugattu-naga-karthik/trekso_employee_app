import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/app_routes.dart';

class AuthenticatedRoute extends StatefulWidget {
  const AuthenticatedRoute({
    super.key,
    required this.builder,
    this.requiredRole,
  });

  final Widget Function(BuildContext context, User user) builder;
  final UserRole? requiredRole;

  @override
  State<AuthenticatedRoute> createState() => _AuthenticatedRouteState();
}

class _AuthenticatedRouteState extends State<AuthenticatedRoute> {
  late final AuthService _authService;

  User? _user;
  String? _errorMessage;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _authService = AuthService();
    _verifyAccess();
  }

  Future<void> _verifyAccess() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await _authService.restoreVerifiedSession();

      if (!mounted) return;

      if (user == null) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.login,
          (route) => false,
        );
        return;
      }

      if (widget.requiredRole != null &&
          user.role != widget.requiredRole) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.dashboardForRole(user.role),
          (route) => false,
          arguments: user,
        );
        return;
      }

      setState(() {
        _user = user;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage =
            'Unable to verify your access. Check your connection and retry.';
      });
    }
  }

  @override
  void dispose() {
    _authService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;

    if (!_isLoading && user != null) {
      return widget.builder(context, user);
    }

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _isLoading
              ? const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Verifying access...'),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 16),
                    const Text(
                      'Unable to Verify Access',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _errorMessage ?? 'Please try again.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _verifyAccess,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
