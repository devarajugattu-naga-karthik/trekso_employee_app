import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../utils/logout_helper.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    this.user,
  });

  /// User received from the successful login response.
  final User? user;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final AuthService _authService;

  User? _user;
  bool _isLoading = true;
  bool _isLoggingOut = false;
  bool _usingLoginData = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _authService = AuthService();
    _user = widget.user;

    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final restored = await _authService.restoreSession();

      if (!restored) {
        throw const ApiException('Authentication session not found.');
      }

      final profile = await _authService.fetchProfile();

      if (!mounted) return;

      setState(() {
        _user = profile;
        _usingLoginData = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _usingLoginData = _user != null;
        _errorMessage = _user == null
            ? error.toString()
            : 'Unable to refresh profile. Showing login-response data.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    if (_isLoggingOut) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text(
          'Are you sure you want to logout?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('CANCEL'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('LOGOUT'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isLoggingOut = true;
    });

    await logoutAndReturnToLogin(
      context,
      authService: _authService,
    );
  }

  @override
  void dispose() {
    _authService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = _user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
      ),

      body: SafeArea(
        child: _isLoading && user == null
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : user == null
                ? _buildErrorScreen()
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 15),

                        // Profile header
                        Center(
                          child: CircleAvatar(
                            radius: 48,
                            backgroundColor:
                                theme.colorScheme.primaryContainer,
                            child: Icon(
                              Icons.person,
                              size: 55,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        Text(
                          user.name,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          user.email,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium,
                        ),

                        const SizedBox(height: 12),

                        Center(
                          child: Chip(
                            avatar: const Icon(
                              Icons.badge_outlined,
                              size: 18,
                            ),
                            label: Text(
                              user.role.name.toUpperCase(),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        if (_usingLoginData)
                          Card(
                            child: ListTile(
                              leading: const Icon(Icons.info_outline),
                              title: const Text('Temporary profile data'),
                              subtitle: Text(
                                _errorMessage ??
                                    'Showing information from login response.',
                              ),
                            ),
                          ),

                        const SizedBox(height: 12),

                        // Account information
                        Text(
                          'Account Information',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Card(
                          child: Column(
                            children: [
                              _ProfileInfoTile(
                                icon: Icons.person_outline,
                                label: 'Name',
                                value: user.name,
                              ),

                              const Divider(height: 1),

                              _ProfileInfoTile(
                                icon: Icons.email_outlined,
                                label: 'Email',
                                value: user.email,
                              ),

                              const Divider(height: 1),

                              _ProfileInfoTile(
                                icon: Icons.badge_outlined,
                                label: 'Role',
                                value: user.role.name.toUpperCase(),
                              ),

                              if (user.phone != null &&
                                  user.phone!.isNotEmpty) ...[
                                const Divider(height: 1),
                                _ProfileInfoTile(
                                  icon: Icons.phone_outlined,
                                  label: 'Phone',
                                  value: user.phone!,
                                ),
                              ],

                              if (user.status != null &&
                                  user.status!.isNotEmpty) ...[
                                const Divider(height: 1),
                                _ProfileInfoTile(
                                  icon: Icons.verified_user_outlined,
                                  label: 'Account Status',
                                  value: user.status!,
                                ),
                              ],
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        FilledButton.icon(
                          onPressed: _isLoggingOut ? null : _logout,
                          icon: _isLoggingOut
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.logout),
                          label: Text(
                            _isLoggingOut ? 'LOGGING OUT...' : 'LOGOUT',
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: theme.colorScheme.error,
                            foregroundColor: theme.colorScheme.onError,
                            padding: const EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        Text(
                          'TREKSO PRIVATE LIMITED',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildErrorScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.account_circle_outlined,
              size: 60,
            ),
            const SizedBox(height: 16),
            const Text(
              'Unable to load profile information.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Please login again.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _loadProfile,
              child: const Text('RETRY'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Reusable account information widget.
class _ProfileInfoTile extends StatelessWidget {
  const _ProfileInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      subtitle: Text(
        value,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
