import 'package:flutter/material.dart';

import 'model.dart';
import 'style.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.state});
  final AppState state;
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
            for (var i = 0; i < 4; i++) ...[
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
                      ][i],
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
                            ][i],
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
                            ][i],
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
                        value: state.notifications[i],
                        activeTrackColor: orange,
                        activeThumbColor: Colors.white,
                        inactiveTrackColor: const Color(0xFF253043),
                        onChanged: (value) {
                          state.notifications[i] = value;
                          state.update();
                        },
                      ),
                    ),
                  ],
                ),
              ),
              if (i < 3) const Divider(height: 18, color: Color(0xFF181C2D)),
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
          ],
        ),
      ),
    ],
  );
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
}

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
