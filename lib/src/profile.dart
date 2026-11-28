import 'package:flutter/material.dart';

import 'model.dart';
import 'organization.dart';
import 'proposals.dart';
import 'style.dart';

const badges = <(String, String, String)>[
  ('Leadership Active', 'badge-leadership', 'May 10, 2026'),
  ('Community Hero', 'badge-community', 'May 8, 2026'),
  ('30-Day Streak', 'badge-streak', 'May 6, 2026'),
  ('Top Participant', 'badge-participant', 'May 2, 2026'),
  ('Team Player', 'badge-team', 'April 28, 2026'),
  ('Mentor Badge', 'badge-mentor', 'Event 001'),
];

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 14, 24, 30),
    children: [
      AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.name,
                        style: const TextStyle(
                          fontSize: 28,
                          height: 1.12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Bachelor of Science in\nInformation Technology\n4th Year\nFuntime Organization',
                        style: TextStyle(
                          color: muted,
                          fontSize: 13,
                          height: 1.7,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Avatar(name: state.name, size: 112),
              ],
            ),
            const SizedBox(height: 18),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Row(
                    children: [
                      Expanded(
                        child: Text(
                          'My Stats',
                          style: TextStyle(
                            fontSize: 18,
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
                              fontSize: 11,
                              color: Color(0xFFCBCBD2),
                            ),
                          ),
                          Icon(Icons.arrow_drop_down, size: 14),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const _StatsGrid(),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(
              'My Badges',
              action: 'View All Badges',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    appBar: AppBar(title: const Text('My Badges')),
                    body: const SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: BadgeGrid(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Badges you’ve earned through your participation',
              style: TextStyle(color: muted, fontSize: 12),
            ),
            const SizedBox(height: 16),
            const BadgeGrid(),
          ],
        ),
      ),
      const SizedBox(height: 22),
      SectionTitle(
        'My Achievements',
        action: 'Achievement Archives',
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => AchievementArchives(state: state),
          ),
        ),
      ),
      const SizedBox(height: 12),
      for (final achievement in state.achievements.where(
        (a) => a.status == 'Approved',
      ))
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: PostCard(
            post: achievement.socialPost,
            state: state,
            profile: true,
          ),
        ),
      FilledButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => AchievementEditor(state: state),
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: purple,
          foregroundColor: Colors.white,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                'Submit Achievement',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
            SizedBox(width: 12),
            Icon(Icons.add, size: 26),
          ],
        ),
      ),
    ],
  );
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final columns = constraints.maxWidth / textScale < 340 ? 2 : 3;
      final width = (constraints.maxWidth - 10 * (columns - 1)) / columns;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final stat in [
            ('3000', 'Total Points'),
            ('2450', 'Participation EXP'),
            ('550', 'Achievements EXP'),
            ('3', 'Level'),
            ('15', 'Badges Earned'),
            ('Top 1', 'Top Leader Ranking'),
          ])
            Container(
              width: width,
              constraints: const BoxConstraints(minHeight: 82),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: stat.$1 == 'Top 1'
                    ? const Color(0xFFE9A014)
                    : const Color(0xFF131827),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    stat.$1,
                    style: TextStyle(
                      color: stat.$1 == 'Top 1' ? navy : Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stat.$2,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: stat.$1 == 'Top 1' ? navy : muted,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

class BadgeGrid extends StatelessWidget {
  const BadgeGrid({super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final badge in badges)
          Container(
            width: (constraints.maxWidth - 12) / 2,
            constraints: const BoxConstraints(minHeight: 180),
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
            decoration: BoxDecoration(
              color: const Color(0xFF131722),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                UiArt(badge.$2, width: 94, height: 107),
                const SizedBox(height: 12),
                Text(
                  badge.$1,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text(
                  badge.$3.startsWith('Event')
                      ? 'Earned at ${badge.$3}'
                      : 'Earned on ${badge.$3}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: muted),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class AchievementEditor extends StatefulWidget {
  const AchievementEditor({super.key, required this.state});
  final AppState state;
  @override
  State<AchievementEditor> createState() => _AchievementEditorState();
}

class _AchievementEditorState extends State<AchievementEditor> {
  final form = GlobalKey<FormState>();
  final title = TextEditingController(),
      description = TextEditingController(),
      venue = TextEditingController(),
      award = TextEditingController();
  DateTime? date;
  Attachment? document;
  @override
  void dispose() {
    for (final c in [title, description, venue, award]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Form(
        key: form,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Submit Achievement',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  LabeledField('Achievement Title', controller: title),
                  DateField(
                    label: 'Date Achieved',
                    value: date,
                    onChanged: (value) => setState(() => date = value),
                  ),
                  LabeledField(
                    'Description',
                    controller: description,
                    hint: 'Describe your achievement',
                    lines: 11,
                  ),
                  LabeledField('Venue', controller: venue),
                  LabeledField('Award Received', controller: award),
                  const Text(
                    'Supporting Documentation',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  UploadButton(
                    label: 'Attach file',
                    showHint: false,
                    attachmentStyle: true,
                    value: document,
                    onChanged: (value) => setState(() => document = value),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 44),
                    ),
                    onPressed: () {
                      if (!form.currentState!.validate()) return;
                      if (document == null) {
                        notice(
                          context,
                          'Attach supporting documentation before submitting.',
                        );
                        return;
                      }
                      widget.state.achievements.insert(
                        0,
                        Achievement(
                          title.text.trim(),
                          description.text.trim(),
                          venue.text.trim(),
                          award.text.trim(),
                          date!,
                          document: document,
                        ),
                      );
                      widget.state.update();
                      Navigator.pop(context);
                      notice(
                        context,
                        'Achievement saved for review in this preview.',
                      );
                    },
                    child: const Text('Submit'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class AchievementArchives extends StatefulWidget {
  const AchievementArchives({super.key, required this.state});
  final AppState state;
  @override
  State<AchievementArchives> createState() => _AchievementArchivesState();
}

class _AchievementArchivesState extends State<AchievementArchives> {
  String query = '', status = 'All statuses';
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.state,
    builder: (_, _) {
      final results = widget.state.achievements
          .where(
            (a) =>
                a.title.toLowerCase().contains(query.toLowerCase()) &&
                (status == 'All statuses' || a.status == status),
          )
          .toList();
      return Scaffold(
        body: SafeArea(
          child: AppCard(
            padding: const EdgeInsets.all(16),
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                const Text(
                  'Achievement Archive',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                TextField(
                  onChanged: (value) => setState(() => query = value),
                  style: const TextStyle(fontSize: 12),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search ...',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                StatusFilter(
                  value: status,
                  onChanged: (value) => setState(() => status = value),
                ),
                const SizedBox(height: 20),
                if (results.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'No achievements found.',
                      style: TextStyle(color: muted),
                    ),
                  ),
                for (final item in results)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: AppCard(
                      padding: const EdgeInsets.all(12),
                      radius: 12,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Date Achieved',
                                  style: TextStyle(color: muted, fontSize: 12),
                                ),
                              ),
                              Text(
                                dateLabel(item.date),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Submitted',
                                  style: TextStyle(color: muted, fontSize: 12),
                                ),
                              ),
                              Text(
                                item.document == null
                                    ? 'May 12, 2026'
                                    : dateLabel(item.submitted),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: StatusChip(item.status),
                                ),
                              ),
                              IconButton(
                                tooltip: 'View achievement details',
                                constraints: const BoxConstraints.tightFor(
                                  width: 32,
                                  height: 32,
                                ),
                                style: IconButton.styleFrom(
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.more_horiz),
                                onPressed: () => showDialog<void>(
                                  context: context,
                                  builder: (dialog) => AlertDialog(
                                    title: Text(item.title),
                                    content: Text(
                                      '${item.description}\n\nVenue: ${item.venue}\nAward: ${item.award}\nDocument: ${item.document?.name ?? 'Sample record'}',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(dialog),
                                        child: const Text('Close'),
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
                  ),
                FilledButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => AchievementEditor(state: widget.state),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Submit Achievement'),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
