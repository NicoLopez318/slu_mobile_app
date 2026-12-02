import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'auth.dart';
import 'model.dart';
import 'style.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.state});
  final AppState state;
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  SharedPreferences? _prefs;
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadRememberMe();
  }

  Future<void> _loadRememberMe() async {
    _prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _rememberMe = _prefs?.getBool('remember_me') ?? false;
    });
  }

  Future<void> _toggleRememberMe(bool value) async {
    if (_prefs == null) return;
    await _prefs?.setBool('remember_me', value);
    if (!value) await _prefs?.remove('remembered_email');
    if (!mounted) return;
    setState(() => _rememberMe = value);
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
    children: [
      AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const _Header(
              Icons.notifications_none,
              'Notifications',
              'Choose the updates you receive.',
            ),
            const SizedBox(height: 24),
            if (widget.state.notifications.isEmpty) ...[
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text('No notification settings available.'),
                ),
              ),
            ] else ...[
              for (var i = 0; i < widget.state.notifications.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      _SettingIcon(
                        [
                          Icons.calendar_month_outlined,
                          Icons.star_border,
                          Icons.groups_outlined,
                          Icons.menu,
                        ][i % 4],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              [
                                'Event Reminders',
                                'Achievement Alerts',
                                'Organization Updates',
                                'Leaderboard Changes',
                              ][i % 4],
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.3,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              [
                                'Reminders for upcoming events.',
                                'Updates when you earn badges.',
                                'News from your organization.',
                                'Updates to rankings and progress.',
                              ][i % 4],
                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Transform.scale(
                        scale: .85,
                        child: Switch(
                          value: widget.state.notifications[i],
                          activeTrackColor: orange,
                          activeThumbColor: Colors.white,
                          inactiveTrackColor: const Color(0xFF253043),
                          onChanged: (value) {
                            widget.state.notifications[i] = value;
                            widget.state.update();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < widget.state.notifications.length - 1)
                  const Divider(height: 18, color: Color(0xFF181C2D)),
              ],
            ],
          ],
        ),
      ),
      const SizedBox(height: 18),
      AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const _Header(
              Icons.lock_outline,
              'Security Settings',
              'Manage your account security',
            ),
            const SizedBox(height: 24),
            for (var i = 0; i < 3; i++) ...[
              InkWell(
                onTap: () => _security(
                  context,
                  [
                    'Change Password',
                    'Two-Factor Authentication',
                    'Login Devices',
                  ][i],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      _SettingIcon(
                        [
                          Icons.key_outlined,
                          Icons.fingerprint,
                          Icons.desktop_windows_outlined,
                        ][i],
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              [
                                'Change Password',
                                'Two-Factor Authentication',
                                'Login Devices',
                              ][i],
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.25,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              [
                                'Update your password',
                                'Add an extra layer of security',
                                'Manage your connected devices.',
                              ][i],
                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                            if (i > 0) ...[
                              const SizedBox(height: 8),
                              Text(
                                i == 1 ? 'Enabled' : '3 devices',
                                style: TextStyle(
                                  color: i == 1 ? green : muted,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right, size: 23),
                    ],
                  ),
                ),
              ),
              if (i < 2) const Divider(height: 24, color: Color(0xFF181C2D)),
            ],
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  const _SettingIcon(Icons.save_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Remember me on this device',
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Keep your email saved on the login screen.',
                          style: const TextStyle(
                            color: muted,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Transform.scale(
                    scale: .85,
                    child: Switch(
                      value: _rememberMe,
                      activeTrackColor: orange,
                      activeThumbColor: Colors.white,
                      inactiveTrackColor: const Color(0xFF253043),
                      onChanged: _toggleRememberMe,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const _Header(
              Icons.logout,
              'Session',
              'Manage your sign-in session.',
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  const _SettingIcon(Icons.logout),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Sign out',
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Clear your session and return to the login screen.',
                          style: const TextStyle(
                            color: muted,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () async {
                      final navigator = Navigator.of(context);
                      await api.clearSession();
                      if (!mounted) return;
                      widget.state.loadError = null;
                      navigator.pushAndRemoveUntil(
                        MaterialPageRoute<void>(builder: (_) => const AuthScreen()),
                        (route) => false,
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF4A1A1A),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Sign Out'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

void _security(BuildContext context, String title) => showDialog<void>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title),
      content: const Text(
        'This feature will be available when the app is connected to your account service. No security settings have been changed.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog),
          child: const Text('Close'),
        ),
      ],
    ),
  );

class _Header extends StatelessWidget {
  const _Header(this.icon, this.title, this.subtitle);
  final IconData icon;
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: orange, size: 32),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 3),
            Text(subtitle, style: const TextStyle(color: muted, fontSize: 12)),
          ],
        ),
      ),
    ],
  );
}

class _SettingIcon extends StatelessWidget {
  const _SettingIcon(this.icon);
  final IconData icon;
  @override
  Widget build(BuildContext context) => Icon(icon, color: orange, size: 26);
}
