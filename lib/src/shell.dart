import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'auth.dart';
import 'dashboard.dart';
import 'events.dart';
import 'model.dart';
import 'organization.dart';
import 'profile.dart';
import 'proposals.dart';
import 'settings.dart';
import 'style.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.authenticated = false});
  final bool authenticated;
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final state = AppState();
  int page = 0;
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    if (!widget.authenticated) return;
    await state.load();
  }

  @override
  void dispose() {
    state.dispose();
    super.dispose();
  }

  void go(int index) => setState(() => page = index);
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final pages = <Widget>[
          Dashboard(state: state, go: go),
          EventsPage(state: state),
          OrganizationPage(state: state),
          LeaderboardsPage(state: state),
          ProposalsPage(state: state),
          ProfilePage(state: state),
          SettingsPage(state: state),
        ];
        const labels = [
          'Dashboard',
          'Events & Activities',
          'Organization',
          'Leaderboards',
          'Organization Activity Proposal',
          'Profile',
          'Settings',
        ];
        const icons = [
          Icons.dashboard_outlined,
          Icons.event_outlined,
          Icons.groups_outlined,
          Icons.leaderboard_outlined,
          Icons.edit_note_rounded,
          Icons.account_circle_outlined,
          Icons.settings_outlined,
        ];
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 61,
            titleSpacing: 12,
            backgroundColor: const Color(0xFF070D19),
            surfaceTintColor: Colors.transparent,
            automaticallyImplyLeading: false,
            title: const Row(
              children: [
                UiArt('school-logo', width: 40, height: 53),
                SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Student Leadership',
                    maxLines: 2,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1),
            ),
            actions: [
              Builder(
                builder: (context) => IconButton(
                  tooltip: 'Open navigation',
                  icon: const Icon(Icons.menu, size: 23),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
            ],
          ),
          drawer: Drawer(
            width: 323,
            shape: const RoundedRectangleBorder(),
            backgroundColor: const Color(0xFF0A1225),
            child: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      children: [
                        for (var i = 0; i < labels.length; i++)
                          ListTile(
                            minVerticalPadding: 14,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                            ),
                            minLeadingWidth: 32,
                            horizontalTitleGap: 14,
                            leading: Icon(icons[i], size: 26),
                            title: Text(
                              labels[i],
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                fontWeight: page == i
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                            selected: page == i,
                            selectedColor: orange,
                            selectedTileColor: orange.withValues(alpha: .12),
                            onTap: () {
                              Navigator.pop(context);
                              go(i);
                            },
                          ),
                      ],
                    ),
                  ),
                  ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
                    leading: const Tooltip(
                      message: 'Log out',
                      child: Icon(Icons.logout_rounded, size: 26, color: muted),
                    ),
                    onTap: () async {
                      Navigator.pop(context);
                      final leave = await showDialog<bool>(
                        context: context,
                        builder: (dialog) => AlertDialog(
                          title: const Text('Log out?'),
                          content: const Text(
                            'You can sign back in at any time.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialog, false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(dialog, true),
                              child: const Text('Log out'),
                            ),
                          ],
                        ),
                      );
                      if (leave == true && context.mounted) {
                        await api.logout();
                        if (!context.mounted) return;
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute<void>(
                            builder: (_) => const AuthScreen(),
                          ),
                          (_) => false,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: pages[page],
              ),
            ),
          ),
        );
      },
    );
  }
}
