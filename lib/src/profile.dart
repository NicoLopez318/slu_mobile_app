import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';

import 'api.dart';
import 'model.dart';
import 'organization.dart';
import 'proposals.dart';
import 'style.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) {
    final p = state.profile;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 14, 24, 30),
      children: [
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final identity = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p?.name ?? state.name,
                        style: const TextStyle(
                          fontSize: 28,
                          height: 1.12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${p?.course ?? ''}\n${p?.yearLevel ?? ''}',
                        style: TextStyle(
                          color: muted,
                          fontSize: 13,
                          height: 1.7,
                        ),
                      ),
                      if (p?.studentId != null && p!.studentId!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            'Student ID: ${p.studentId}',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ),
                      if (p?.email != null && p!.email!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            p.email!,
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                        ),
                    ],
                  );
                  final photo = _ProfilePhoto(
                    state: state,
                    name: p?.name ?? state.name,
                    imageUrl: p?.avatar,
                  );
                  if (constraints.maxWidth < 320) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        identity,
                        const SizedBox(height: 12),
                        Align(alignment: Alignment.centerRight, child: photo),
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: identity),
                      const SizedBox(width: 8),
                      photo,
                    ],
                  );
                },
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
                    _StatsGrid(xp: state.profile?.xp ?? 0),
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
                      body: SingleChildScrollView(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: BadgeGrid(badges: _badgeList(state)),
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
              BadgeGrid(badges: _badgeList(state)),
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
}

class _ProfilePhoto extends StatefulWidget {
  const _ProfilePhoto({required this.state, required this.name, this.imageUrl});
  final AppState state;
  final String name;
  final String? imageUrl;

  @override
  State<_ProfilePhoto> createState() => _ProfilePhotoState();
}

class _ProfilePhotoState extends State<_ProfilePhoto> {
  bool busy = false;
  String? uploadedAvatar;

  Future<void> _changePhoto() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
      );
      if (!mounted || file == null) return;
      const limit = 2 * 1024 * 1024;
      final size = file.lengthSync() ?? await file.length();
      if (size == null || size < 1 || size > limit) {
        notice(context, 'Select a photo up to 2 MB.');
        return;
      }
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.isEmpty || bytes.length > limit) {
        notice(context, 'Select a photo up to 2 MB.');
        return;
      }
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Change profile photo?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Use this photo for your profile?'),
              const SizedBox(height: 16),
              ClipOval(
                child: Image.memory(
                  bytes,
                  width: 144,
                  height: 144,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Change photo'),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
      final result = await api.updateAvatar(name: file.name, bytes: bytes);
      if (!mounted) return;
      if (result.error != null) {
        notice(context, result.error!);
        return;
      }
      final avatar = result.data['avatar'] as String?;
      final refreshed = await api.profile();
      if (!mounted) return;
      if (refreshed.ok) {
        widget.state.profile = refreshed;
        widget.state.update();
      }
      setState(() => uploadedAvatar = refreshed.ok ? null : avatar);
      notice(context, 'Profile photo updated.');
    } catch (_) {
      if (mounted) notice(context, 'Unable to select or upload the photo.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Avatar(
        name: widget.name,
        imageUrl: uploadedAvatar ?? widget.imageUrl,
        size: 96,
      ),
      const SizedBox(height: 8),
      TextButton.icon(
        onPressed: busy ? null : _changePhoto,
        icon: busy
            ? const SizedBox.square(
                dimension: 15,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.photo_camera_outlined, size: 16),
        label: Text(busy ? 'Saving…' : 'Change photo'),
      ),
    ],
  );
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.xp});
  final int xp;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final scaledWidth = constraints.maxWidth / textScale;
      final columns = scaledWidth < 220
          ? 1
          : scaledWidth < 340
          ? 2
          : 3;
      final width = (constraints.maxWidth - 10 * (columns - 1)) / columns;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children:
            [
              (xp.toString(), 'Total Points'),
              ('0', 'Participation EXP'),
              ('0', 'Achievements EXP'),
              ('3', 'Level'),
              ('0', 'Badges Earned'),
              ('-', 'Leaderboard Rank'),
            ].mapIndexed((i, stat) {
              final (value, label) = stat;
              final isTop = i == 0;
              return Container(
                width: width,
                constraints: const BoxConstraints(minHeight: 82),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isTop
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
                      value,
                      style: TextStyle(
                        color: isTop ? navy : Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: isTop ? navy : muted,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
      );
    },
  );
}

extension _IndexedIterable<T> on Iterable<T> {
  List<R> mapIndexed<R>(R Function(int, T) f) {
    var i = 0;
    return map((e) => f(i++, e)).toList();
  }
}

List<(String, String, String)> _badgeList(AppState state) {
  return state.achievements.map((a) {
    final artwork = a.artwork ?? 'badge-default';
    final date = dateLabel(a.date);
    return (a.title, artwork, date);
  }).toList();
}

class BadgeGrid extends StatelessWidget {
  const BadgeGrid({super.key, required this.badges});
  final List<(String, String, String)> badges;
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
  const AchievementEditor({super.key, required this.state, this.achievement});
  final AppState state;
  final Achievement? achievement;
  @override
  State<AchievementEditor> createState() => _AchievementEditorState();
}

class _AchievementEditorState extends State<AchievementEditor> {
  final form = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.achievement?.title);
  late final description = TextEditingController(
    text: widget.achievement?.description,
  );
  late final venue = TextEditingController(text: widget.achievement?.venue);
  late final award = TextEditingController(text: widget.achievement?.award);
  final revision = TextEditingController();
  late DateTime? date = widget.achievement?.date;
  late bool defer = widget.achievement?.pendingEvidence ?? false;
  List<Attachment> files = [];
  bool busy = false;
  bool declared = false;
  bool get isRevision => widget.achievement?.status == 'Needs revision';
  bool get editDetails => widget.achievement == null || isRevision;

  Future<void> _submit() async {
    if (busy || !form.currentState!.validate()) return;
    if (files.isEmpty &&
        (widget.achievement == null && !defer ||
            widget.achievement != null && !isRevision)) {
      notice(
        context,
        editDetails
            ? 'Attach supporting documentation or mark it To be followed.'
            : 'Attach supporting documentation before submitting.',
      );
      return;
    }
    if (isRevision && revision.text.trim().length < 10) {
      notice(context, 'Enter at least 10 characters in the revision note.');
      return;
    }
    if (editDetails && !declared) {
      notice(context, 'Confirm the declaration before submitting.');
      return;
    }
    setState(() => busy = true);
    final id = widget.achievement?.id;
    final result = await api.submitMobileForm(
      id == null ? 'achievements' : 'achievements/$id/revise',
      {
        if (editDetails) ...{
          'details[title]': title.text.trim(),
          'details[description]': description.text.trim(),
          'details[venue]': venue.text.trim(),
          'details[award]': award.text.trim(),
          'details[achievement_date]': date!.toIso8601String().split('T').first,
          'declaration': '1',
        },
        if (isRevision) 'revision': revision.text.trim(),
        if (defer && files.isEmpty) 'deferred[0]': 'evidence',
      },
      [for (final file in files) ('documents[evidence][]', file.path)],
    );
    if (!mounted) return;
    setState(() => busy = false);
    final data = result.data['achievement'];
    if (result.error != null || data is! Map<String, dynamic>) {
      notice(
        context,
        result.error ?? 'Unable to confirm the achievement submission.',
      );
      return;
    }
    final achievement = Achievement.fromMobile(
      MobileAchievement.fromJson(data),
      widget.state.name,
    );
    final records = widget.state.achievements;
    final index = records.indexWhere((record) => record.id == achievement.id);
    if (index < 0) {
      records.insert(0, achievement);
    } else {
      records[index] = achievement;
    }
    widget.state.update();
    notice(context, 'Achievement submitted for review.');
    Navigator.pop(context);
  }

  @override
  void dispose() {
    for (final c in [title, description, venue, award, revision]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.achievement == null ? 'Submit Achievement' : 'Edit Achievement',
      ),
    ),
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
                  if (editDetails) ...[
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
                    if (isRevision)
                      LabeledField(
                        'Revision note',
                        controller: revision,
                        lines: 3,
                      ),
                  ] else ...[
                    Text(
                      widget.achievement!.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const Text(
                    'Supporting Documentation *',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  for (final name
                      in widget.achievement?.existingFiles ?? const <String>[])
                    Text(
                      'Current file: $name',
                      style: const TextStyle(color: muted),
                    ),
                  SupportingFiles(
                    files: files,
                    onChanged: (values) => setState(() {
                      files = values;
                      if (files.isNotEmpty) defer = false;
                    }),
                  ),
                  if (editDetails &&
                      files.isEmpty &&
                      (widget.achievement?.existingFiles.isEmpty ?? true))
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('To be followed'),
                      value: defer,
                      onChanged: busy
                          ? null
                          : (value) => setState(() => defer = value ?? false),
                    ),
                  if (editDetails)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'I confirm this submission is accurate. *',
                      ),
                      value: declared,
                      onChanged: busy
                          ? null
                          : (value) =>
                                setState(() => declared = value ?? false),
                    ),
                  const SizedBox(height: 14),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 44),
                    ),
                    onPressed: busy ? null : _submit,
                    child: Text(busy ? 'Submitting…' : 'Submit'),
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
                          if (item.pendingEvidence)
                            const Text(
                              'Pending requirement: Supporting documentation',
                              style: TextStyle(color: orange, fontSize: 12),
                            ),
                          if (item.id != null &&
                              (item.status == 'Needs revision' ||
                                  item.pendingEvidence &&
                                      item.status == 'Under review'))
                            TextButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => AchievementEditor(
                                    state: widget.state,
                                    achievement: item,
                                  ),
                                ),
                              ),
                              child: Text(
                                item.status == 'Needs revision'
                                    ? 'Edit & Re-upload'
                                    : 'Upload pending documents',
                              ),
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
                                      [
                                        item.description,
                                        'Venue: ${item.venue}',
                                        'Award: ${item.award}',
                                        for (final name in item.existingFiles)
                                          'Document: $name',
                                        if (item.remarks case final remarks?)
                                          remarks,
                                      ].join('\n\n'),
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
