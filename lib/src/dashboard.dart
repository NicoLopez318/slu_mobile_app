import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'model.dart';
import 'style.dart';

int _levelFromXp(int xp) {
  if (xp >= 4000) return 4;
  if (xp >= 2500) return 3;
  if (xp >= 1000) return 2;
  return 1;
}

double _progressFromXp(int xp) {
  if (xp >= 4000) return 1.0;
  if (xp >= 2500) return (xp - 2500) / 1500;
  if (xp >= 1000) return (xp - 1000) / 1500;
  return xp / 1000;
}

String _levelNameFromXp(int xp) {
  if (xp >= 4000) return 'Elite Leader';
  if (xp >= 2500) return 'Inspiring Leader';
  if (xp >= 1000) return 'Active Leader';
  return 'Leader';
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key, required this.state, required this.go});
  final AppState state;
  final ValueChanged<int> go;
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  String filter = 'All';

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 18),
    children: [
      if (widget.state.loadError != null)
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF4A1A1A),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.error_outline,
                color: Color(0xFFFF8A8A),
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.state.loadError!,
                  style: const TextStyle(
                    color: Color(0xFFFF8A8A),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      Padding(
        padding: const EdgeInsets.only(bottom: 11),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${widget.state.name}!',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if ((widget.state.profile?.organization ?? '').isEmpty)
                    TextButton(
                      onPressed: () => widget.go(2),
                      child: const Text('Join'),
                    )
                  else
                    Text(
                      widget.state.profile?.organization ?? '',
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 12),
                    ),
                  Text(
                    widget.state.previewRole,
                    style: TextStyle(color: muted, fontSize: 10),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 18),
            Avatar(
              name: widget.state.profile?.organization ?? 'FunTime',
              organization: true,
              size: 35,
            ),
          ],
        ),
      ),
      if ((widget.state.profile?.organization ?? '').isNotEmpty) ...[
        AppCard(
          padding: const EdgeInsets.all(12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: width,
                    child: _Metric(
                      'star',
                      '${widget.state.profile?.xp ?? 0}',
                      'Total EXP',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _Metric(
                      'level-three',
                      'Level ${_levelFromXp(widget.state.profile?.xp ?? 0)}',
                      'Inspiring Leader',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _Metric('earned-badge', '0', 'Badges Earned'),
                  ),
                  SizedBox(
                    width: width,
                    child: _Metric(
                      'organization-badge',
                      '${widget.state.profile?.xp ?? 0} pts',
                      'Organization pts',
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 16),
          child: Column(
            children: [
              const Row(
                children: [
                  Expanded(
                    child: Text(
                      'Org Participation',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'This month',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFFCBCBD2),
                        ),
                      ),
                      Icon(Icons.arrow_drop_down, size: 14),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  for (final stat in [
                    ('${widget.state.remoteEvents.length}', 'Events Joined'),
                    ('${widget.state.profile?.xp ?? 0}', 'EXP Earned'),
                  ])
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        decoration: BoxDecoration(
                          color: const Color(0xFF121722),
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: Column(
                          children: [
                            Text(
                              stat.$1,
                              style: const TextStyle(
                                fontSize: 25,
                                height: 1.1,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              stat.$2,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFFB2B2BE),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        CalendarCard(state: widget.state, onView: () => widget.go(1)),
        const SizedBox(height: 8),
      ],
      if ((widget.state.profile?.organization ?? '').isEmpty) ...[
        const SizedBox(height: 40),
        Center(
          child: Column(
            children: [
              const Text(
                "You haven't joined any organization yet.",
                style: TextStyle(fontSize: 14, color: muted),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => widget.go(2),
                child: const Text('Join'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
      ] else ...[
        AppCard(
          padding: const EdgeInsets.fromLTRB(3, 17, 3, 12),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 14,
                    children: [
                      const Text(
                        'Top Leaders',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Wrap(
                        children: [
                          for (final label in [
                            'All',
                            'Participation',
                            'Achievements',
                          ])
                            InkWell(
                              onTap: () => setState(() => filter = label),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: filter == label
                                          ? orange
                                          : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  label,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: muted,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 12, color: Color(0xFF151A2A)),
              const SizedBox(height: 5),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final entry in widget.state.remoteLeaderboard.take(3))
                    _Podium(
                      entry.name,
                      '${entry.xp} EXP',
                      entry.rank == 1
                          ? 'podium-first'
                          : entry.rank == 2
                          ? 'podium-second'
                          : 'podium-third',
                      entry.rank == 1
                          ? 96
                          : entry.rank == 2
                          ? 81
                          : 60,
                      entry.rank == 1
                          ? 129
                          : entry.rank == 2
                          ? 100
                          : 84,
                      entry.avatar,
                    ),
                ],
              ),
              const SizedBox(height: 9),
              TextButton(
                onPressed: () => widget.go(3),
                child: const Text(
                  'View All',
                  style: TextStyle(
                    color: orange,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        AppCard(
          padding: const EdgeInsets.fromLTRB(16, 13, 16, 16),
          child: Column(
            children: [
              const Row(
                children: [
                  Icon(Icons.groups_outlined, size: 22),
                  SizedBox(width: 20),
                  Expanded(
                    child: Text(
                      'Top Organizations',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final org in widget.state.remoteOrganizations.take(5))
                      SizedBox(
                        width: 112,
                        child: Column(
                          children: [
                            UiArt(
                              org.name.toLowerCase().contains('funtime')
                                  ? 'org-one'
                                  : org.name.toLowerCase().contains('community')
                                  ? 'org-two'
                                  : org.name.toLowerCase().contains('scholar')
                                  ? 'org-three'
                                  : org.name.toLowerCase().contains('outreach')
                                  ? 'org-four'
                                  : 'org-five',
                              width: 39,
                              height: 40,
                            ),
                            const SizedBox(height: 9),
                            Text(
                              org.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12),
                            ),
                            Text(
                              '${org.memberCount} pts',
                              style: const TextStyle(
                                fontSize: 12,
                                color: muted,
                              ),
                            ),
                            Text(
                              'Level ${_levelFromXp(org.memberCount)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
      ],
      const AppCard(
        padding: EdgeInsets.fromLTRB(14, 14, 12, 0),
        child: Row(
          children: [
            UiArt('encouragement', width: 60, height: 65),
            SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Keep growing, keep leading!',
                    style: TextStyle(fontSize: 12),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Your actions today shape the leaders of tomorrow.',
                    style: TextStyle(fontSize: 11, color: Color(0xFFB2B2BE)),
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

class _Metric extends StatelessWidget {
  const _Metric(this.icon, this.value, this.label);
  final String icon;
  final String value, label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
    decoration: BoxDecoration(
      color: const Color(0xFF111A2B),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: [
        UiArt(icon, width: 40, height: 40),
        const SizedBox(height: 8),
        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            height: 1.3,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, height: 1.4, color: muted),
        ),
      ],
    ),
  );
}

class _Podium extends StatelessWidget {
  const _Podium(
    this.name,
    this.points,
    this.artwork,
    this.width,
    this.height,
    this.avatar,
  );
  final String name, points, artwork;
  final String? avatar;
  final double width, height;
  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          SizedBox(
            width: width,
            height: height,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Avatar(name: name, imageUrl: avatar, size: width),
                Positioned(
                  bottom: 0,
                  child: UiArt(
                    artwork == 'podium-first'
                        ? 'rank-one'
                        : artwork == 'podium-second'
                        ? 'rank-two'
                        : 'rank-three',
                    width: width * .62,
                    height: height * .49,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            points,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, height: 1.4, color: muted),
          ),
        ],
      ),
    ),
  );
}

class CalendarCard extends StatefulWidget {
  const CalendarCard({super.key, required this.state, this.onView});
  final AppState state;
  final VoidCallback? onView;
  @override
  State<CalendarCard> createState() => _CalendarCardState();
}

class _CalendarCardState extends State<CalendarCard> {
  DateTime month = DateTime(2026, 11);
  @override
  Widget build(BuildContext context) {
    final referenceMonth = month.year == 2026 && month.month == 5;
    final start = referenceMonth
        ? 0
        : DateTime(month.year, month.month).weekday - 1;
    final count = DateTime(month.year, month.month + 1, 0).day;
    final cells = ((start + count) / 7).ceil() * 7;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(23, 15, 23, 20),
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 40),
              const Expanded(
                child: Text(
                  'Upcoming Events',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12),
                ),
              ),
              TextButton(
                onPressed: widget.onView,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(40, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'View All',
                  style: TextStyle(color: orange, fontSize: 9),
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                tooltip: 'Previous month',
                constraints: const BoxConstraints.tightFor(
                  width: 32,
                  height: 32,
                ),
                padding: EdgeInsets.zero,
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => setState(
                  () => month = DateTime(month.year, month.month - 1),
                ),
                icon: const Icon(Icons.arrow_back, color: orange, size: 19),
              ),
              Flexible(
                child: Text(
                  '${const ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'][month.month - 1]} ${month.year}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11),
                ),
              ),
              IconButton(
                tooltip: 'Next month',
                constraints: const BoxConstraints.tightFor(
                  width: 32,
                  height: 32,
                ),
                padding: EdgeInsets.zero,
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => setState(
                  () => month = DateTime(month.year, month.month + 1),
                ),
                icon: const Icon(Icons.arrow_forward, color: orange, size: 19),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 21),
            child: Column(
              children: [
                Row(
                  children: [
                    for (final day in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                      Expanded(
                        child: Center(
                          child: Text(
                            day,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF807C89),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 9),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: cells,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisExtent:
                        33 * MediaQuery.textScalerOf(context).scale(1),
                    mainAxisSpacing: 0,
                    crossAxisSpacing: 1,
                  ),
                  itemBuilder: (context, index) {
                    final day = index - start + 1;
                    if (day < 1 || day > count) return const SizedBox.shrink();
                    final events = widget.state.events
                        .where(
                          (event) =>
                              event.date.year == month.year &&
                              event.date.month == month.month &&
                              event.date.day == day,
                        )
                        .toList();
                    final eventName = events.isNotEmpty
                        ? events.first.title
                        : null;
                    final monthEvents = widget.state.events
                        .where(
                          (e) =>
                              e.date.year == month.year &&
                              e.date.month == month.month,
                        )
                        .toList();
                    final selectedDay = referenceMonth && monthEvents.isNotEmpty
                        ? monthEvents.first.date.day
                        : null;
                    return InkWell(
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (dialog) => AlertDialog(
                          title: Text(
                            dateLabel(DateTime(month.year, month.month, day)),
                          ),
                          content: Text(
                            events.isEmpty
                                ? 'No events scheduled.'
                                : events
                                      .map(
                                        (e) =>
                                            '${e.title}\n${e.time} • ${e.venue}',
                                      )
                                      .join('\n\n'),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialog),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      ),
                      child: Center(
                        child: Container(
                          width: 30,
                          constraints: const BoxConstraints(minHeight: 24),
                          decoration: BoxDecoration(
                            color: referenceMonth && day == selectedDay
                                ? orange
                                : referenceMonth && eventName != null
                                ? const Color(0xFF5F2A15)
                                : null,
                            borderRadius: BorderRadius.circular(
                              referenceMonth && day == 2 ? 20 : 5,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  '$day'.padLeft(2, '0'),
                                  style: const TextStyle(
                                    fontFamily: 'Roboto',
                                    fontSize: 12,
                                    letterSpacing: 0,
                                  ),
                                ),
                              ),
                              if (referenceMonth && eventName != null)
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.circle,
                                    size: 4,
                                    color: orange,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LeaderboardsPage extends StatefulWidget {
  const LeaderboardsPage({super.key, required this.state});
  final AppState state;
  @override
  State<LeaderboardsPage> createState() => _LeaderboardsPageState();
}

class _LeaderboardsPageState extends State<LeaderboardsPage> {
  bool organizations = false;
  String filter = 'Overall';
  AppState get state => widget.state;

  int _score(int total, int participation, int achievements) =>
      switch (filter) {
        'Participation' => participation,
        'Achievements' => achievements,
        _ => total,
      };

  List<({String name, String? subtitle, int score, int xp, String? avatar})>
  get _rankings {
    final List<
      ({String name, String? subtitle, int score, int xp, String? avatar})
    >
    rows = organizations
        ? [
            for (final org in state.remoteOrganizations)
              (
                name: org.name,
                subtitle: '${org.memberCount} members',
                xp: org.xp,
                score: _score(org.xp, org.participationXp, org.achievementXp),
                avatar: null,
              ),
          ]
        : [
            for (final student in state.remoteLeaderboard)
              (
                name: student.name,
                subtitle: student.organization,
                xp: student.xp,
                score: _score(
                  student.xp,
                  student.participationXp,
                  student.achievementXp,
                ),
                avatar: student.avatar,
              ),
          ];
    rows.sort((a, b) {
      final score = b.score.compareTo(a.score);
      return score == 0 ? a.name.compareTo(b.name) : score;
    });
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final rankings = _rankings;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      children: [
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _tab(
                      'Top Leaders',
                      !organizations,
                      () => setState(() => organizations = false),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '/',
                      style: TextStyle(color: muted, fontSize: 21),
                    ),
                  ),
                  Expanded(
                    child: _tab(
                      'Top Organizations',
                      organizations,
                      () => setState(() => organizations = true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final label in [
                    'Overall',
                    'Participation',
                    'Achievements',
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: filter == label,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => filter = label),
                      selectedColor: orange,
                      backgroundColor: const Color(0xFF121726),
                      side: BorderSide(
                        color: filter == label ? orange : border,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: filter == label
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: filter == label ? Colors.white : muted,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (rankings.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'No rankings available.',
                    style: TextStyle(color: muted),
                  ),
                ),
              for (final (index, entry) in rankings.take(8).indexed)
                _RankingRow(
                  rank: index + 1,
                  organization: organizations,
                  name: entry.name,
                  subtitle: entry.subtitle,
                  points: '${entry.score} Points',
                  level: _levelFromXp(entry.xp),
                  avatar: entry.avatar,
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Leadership Levels',
                style: TextStyle(
                  fontSize: 20,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < 4; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      LevelEmblem(level: i + 1),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              [
                                'LEADER',
                                'ACTIVE LEADER',
                                'INSPIRING LEADER',
                                'ELITE LEADER',
                              ][i],
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.4,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Level ${i + 1}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              const Text(
                'CURRENT',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: _progressFromXp(state.profile?.xp ?? 0),
                color: const Color(0xFFF2BD62),
                backgroundColor: border,
                borderRadius: BorderRadius.all(Radius.circular(8)),
                minHeight: 8,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  LevelEmblem(level: _levelFromXp(state.profile?.xp ?? 0)),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _levelNameFromXp(state.profile?.xp ?? 0)
                              .toUpperCase(),
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Level ${_levelFromXp(state.profile?.xp ?? 0)}',
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tab(String text, bool selected, VoidCallback onTap) => Semantics(
    selected: selected,
    child: TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        backgroundColor: selected ? orange : Colors.transparent,
        foregroundColor: selected ? Colors.white : muted,
        shape: const StadiumBorder(),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: selected ? 16 : 12,
          height: 1.3,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

class _RankingRow extends StatelessWidget {
  const _RankingRow({
    required this.rank,
    required this.organization,
    required this.name,
    required this.points,
    this.subtitle,
    this.avatar,
    this.level,
  });
  final int rank;
  final bool organization;
  final String name, points;
  final String? subtitle, avatar;
  final int? level;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
    decoration: BoxDecoration(
      color: switch (rank) {
        1 => const Color(0xFF74381E),
        2 => const Color(0xFF57321F),
        3 => const Color(0xFF35252C),
        _ => rank.isOdd ? const Color(0xFF101A30) : const Color(0xFF0B1324),
      },
      border: const Border(bottom: BorderSide(color: border)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 26,
          child: rank <= 3
              ? UiArt(
                  [
                    'rank-one-transparent',
                    'rank-two-transparent',
                    'rank-three-transparent',
                  ][rank - 1],
                  width: 26,
                  height: 34,
                )
              : Text(
                  rank.toString().padLeft(3, '0'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 2,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
        ),
        const SizedBox(width: 8),
        if (avatar case final String image when image.isNotEmpty)
          ClipOval(
            child: Image.network(
              Uri.parse(apiBaseUrl).resolve(image).toString(),
              width: 39,
              height: 39,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Avatar(name: name, organization: organization, size: 39),
            ),
          )
        else
          Avatar(name: name, organization: organization, size: 39),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle case final String text when text.isNotEmpty)
                Text(text, style: const TextStyle(fontSize: 12, color: muted)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Level ${level ?? 1}',
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                points,
                textAlign: TextAlign.end,
                style: const TextStyle(fontSize: 12, color: muted),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
