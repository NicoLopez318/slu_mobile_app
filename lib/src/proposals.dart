import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'api.dart';
import 'model.dart';
import 'organization.dart';
import 'style.dart';

class ProposalsPage extends StatefulWidget {
  const ProposalsPage({super.key, required this.state});
  final AppState state;
  @override
  State<ProposalsPage> createState() => _ProposalsPageState();
}

class _ProposalsPageState extends State<ProposalsPage> {
  String query = '', status = 'All statuses';
  void open([Proposal? proposal]) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => ProposalEditor(state: widget.state, proposal: proposal),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    if (!state.canPropose && !state.president) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, color: muted, size: 48),
              SizedBox(height: 16),
              Text(
                'Activity proposals',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text(
                'Only moderators assigned by the president can access this section and propose activities.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, height: 1.6),
              ),
            ],
          ),
        ),
      );
    }
    final results = state.proposals
        .where(
          (p) =>
              ('${p.title} ${p.submitter}').toLowerCase().contains(
                query.toLowerCase(),
              ) &&
              (status == 'All statuses' || p.status == status),
        )
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(25, 12, 25, 30),
      children: [
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    const Text(
                      'Moderators',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (state.president)
                      OutlinedButton(
                        onPressed: () => manageMembers(context, state),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(40, 34),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          side: const BorderSide(color: border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                'Edit Moderators',
                                style: TextStyle(color: orange, fontSize: 12),
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.arrow_forward, color: orange, size: 20),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              for (final member in state.members.where((m) => m.moderator))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Avatar(
                          name: member.name,
                          imageUrl: member.avatar,
                          size: 56,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              member.name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              member.role,
                              style: const TextStyle(
                                fontSize: 13,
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
        const SizedBox(height: 7),
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Proposals',
                style: TextStyle(
                  fontSize: 26,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Text(
                'Compact mobile view',
                style: TextStyle(color: muted, fontSize: 12),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: state.canPropose ? () => open() : null,
                icon: const Icon(Icons.add, size: 23),
                label: const Text('Propose Activity'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(48, 42),
                  alignment: Alignment.centerLeft,
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                onChanged: (value) => setState(() => query = value),
                style: const TextStyle(fontSize: 12),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search, size: 20),
                  hintText: 'Search proposals...',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              StatusFilter(
                value: status,
                onChanged: (value) => setState(() => status = value),
              ),
              const SizedBox(height: 16),
              if (results.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No proposals found.',
                    style: TextStyle(color: muted),
                  ),
                ),
              for (final proposal in results)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      if (state.canPropose &&
                          proposal.canEdit &&
                          proposal.status == 'Draft') {
                        open(proposal);
                      } else {
                        _viewProposal(context, widget.state, proposal);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: navy,
                        border: Border.all(color: border),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            proposal.title,
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.35,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text.rich(
                            TextSpan(
                              text: 'Submitted by ',
                              children: [
                                TextSpan(
                                  text: proposal.submitter,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: muted,
                            ),
                          ),
                          if (proposal.date != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Date: ${dateLabel(proposal.date!)}',
                              style: const TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: muted,
                              ),
                            ),
                          ],
                          if (proposal.awaitingRequirements) ...[
                            const SizedBox(height: 8),
                            Text(
                              '${proposal.deferred.length} pending requirements',
                              style: const TextStyle(color: orange),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  displayedStatus(proposal.status),
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: statusColor(proposal.status),
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.visibility_outlined,
                                color: muted,
                                size: 19,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (state.canPropose) ProposalEditor(state: state, embedded: true),
      ],
    );
  }
}

void _viewProposal(
  BuildContext context,
  AppState state,
  Proposal proposal,
) => showDialog<void>(
  context: context,
  builder: (dialog) => AlertDialog(
    title: Text(proposal.title),
    content: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          StatusChip(proposal.status),
          const SizedBox(height: 16),
          Text(proposal.description),
          const SizedBox(height: 16),
          Text(
            'Date: ${proposal.date == null ? 'Not set' : dateLabel(proposal.date!)}\nVenue: ${proposal.venue}\nExpected participants: ${proposal.participants}',
            style: const TextStyle(color: muted, height: 1.7),
          ),
          const SizedBox(height: 16),
          Text(
            '${proposal.attachments.length + proposal.existingAttachments.values.fold(0, (count, names) => count + names.length)} supporting documents attached',
            style: const TextStyle(fontSize: 12, color: muted),
          ),
          if (proposal.adminFeedback != null &&
              proposal.adminFeedback!.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Administrator feedback:',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1B33),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                proposal.adminFeedback!,
                style: const TextStyle(fontSize: 12, color: muted, height: 1.6),
              ),
            ),
          ],
          if (proposal.missingDocuments.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Missing requirements:',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Text(
              proposal.missingDocuments.join('\n'),
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFFF6A6A),
                height: 1.6,
              ),
            ),
          ],
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(dialog),
        child: const Text('Close'),
      ),
      if (state.canPropose &&
          proposal.canEdit &&
          (proposal.status == 'Needs revision' ||
              proposal.awaitingRequirements))
        FilledButton(
          onPressed: () {
            Navigator.pop(dialog);
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) =>
                    ProposalEditor(state: state, proposal: proposal),
              ),
            );
          },
          style: FilledButton.styleFrom(backgroundColor: orange),
          child: const Text('Edit & Re-upload'),
        ),
    ],
  ),
);

class StatusFilter extends StatelessWidget {
  const StatusFilter({super.key, required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    initialValue: value,
    decoration: const InputDecoration(
      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      isDense: true,
    ),
    isExpanded: true,
    itemHeight: 56,
    menuMaxHeight: 360,
    selectedItemBuilder: (context) => [
      for (final s in [
        'All statuses',
        'Draft',
        'Under review',
        'Approved',
        'Needs revision',
        'Declined',
      ])
        Text(
          displayedStatus(s),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14),
        ),
    ],
    items: [
      for (final s in [
        'All statuses',
        'Draft',
        'Under review',
        'Approved',
        'Needs revision',
        'Declined',
      ])
        DropdownMenuItem(
          value: s,
          child: Text(displayedStatus(s), style: const TextStyle(fontSize: 16)),
        ),
    ],
    onChanged: (value) {
      if (value != null) onChanged(value);
    },
  );
}

class ProposalEditor extends StatefulWidget {
  const ProposalEditor({
    super.key,
    required this.state,
    this.proposal,
    this.embedded = false,
  });
  final AppState state;
  final Proposal? proposal;
  final bool embedded;
  @override
  State<ProposalEditor> createState() => _ProposalEditorState();
}

class _ProposalEditorState extends State<ProposalEditor> {
  final form = GlobalKey<FormState>();
  late var draft = widget.proposal?.copy() ?? Proposal();
  late final title = TextEditingController(text: draft.title);
  late final description = TextEditingController(text: draft.description);
  late final venue = TextEditingController(text: draft.venue);
  late final participants = TextEditingController(text: draft.participants);
  final revision = TextEditingController();
  late TimeOfDay? start = draft.startsAt == null
      ? null
      : TimeOfDay.fromDateTime(draft.startsAt!);
  late TimeOfDay? end = draft.endsAt == null
      ? null
      : TimeOfDay.fromDateTime(draft.endsAt!);
  bool busy = false;
  bool declared = false;
  Proposal? savedDraft;
  bool get revising => draft.id != null && draft.status == 'Needs revision';
  bool get fillingRequirements => draft.id != null && !revising;
  @override
  void dispose() {
    for (final c in [title, description, venue, participants, revision]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save(bool submit) async {
    if (!widget.state.canPropose) {
      notice(context, 'Only assigned moderators can propose activities.');
      return;
    }
    if (busy) return;
    if (submit && !form.currentState!.validate()) return;
    if (submit && draft.id == null && draft.unresolvedDocuments.isNotEmpty) {
      showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Required documents missing'),
          content: SingleChildScrollView(
            child: Text(
              'Upload each required document or mark it To be followed.\n\n${draft.unresolvedDocuments.join('\n')}',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('Continue editing'),
            ),
          ],
        ),
      );
      return;
    }
    draft.title = title.text.trim();
    draft.description = description.text.trim();
    draft.venue = venue.text.trim();
    draft.participants = participants.text.trim();
    draft.startsAt = _combineTime(start);
    draft.endsAt = _combineTime(end);
    if (!submit) {
      setState(() => busy = true);
      final error = await widget.state.saveProposalDraft(
        {
          'details[title]': draft.title,
          'details[description]': draft.description,
          'details[venue]': draft.venue,
          'details[date]': draft.date?.toIso8601String() ?? '',
          'details[starts_at]': draft.startsAt?.toIso8601String() ?? '',
          'details[ends_at]': draft.endsAt?.toIso8601String() ?? '',
          'details[capacity]': draft.participants,
          'details[off_campus]': draft.offCampus ? '1' : '0',
          for (final (index, key) in draft.deferred.indexed)
            'deferred[$index]': proposalDocumentKeys[key]!,
        },
        [
          for (final entry in draft.attachments.entries)
            ('documents[${proposalDocumentKeys[entry.key]}]', entry.value.path),
          for (final file in draft.supportingFiles)
            ('documents[supporting][]', file.path),
        ],
      );
      if (!mounted) return;
      setState(() => busy = false);
      if (error != null) {
        notice(context, 'Unable to save draft: $error');
        return;
      }
      final saved = widget.state.remoteDraft;
      if (saved != null) {
        savedDraft = saved;
        draft = saved.copy();
        title.text = draft.title;
        description.text = draft.description;
        venue.text = draft.venue;
        participants.text = draft.participants;
        start = draft.startsAt == null
            ? null
            : TimeOfDay.fromDateTime(draft.startsAt!);
        end = draft.endsAt == null
            ? null
            : TimeOfDay.fromDateTime(draft.endsAt!);
      }
      if (!widget.embedded) Navigator.pop(context);
      notice(context, 'Draft saved to your account.');
      return;
    }
    if (!fillingRequirements) {
      final startsAt = draft.startsAt;
      final endsAt = draft.endsAt;
      if (startsAt == null || endsAt == null || !endsAt.isAfter(startsAt)) {
        notice(context, 'Choose an end time after the start time.');
        return;
      }
      if (!declared) {
        notice(context, 'Confirm the declaration before submitting.');
        return;
      }
      if (revising && revision.text.trim().length < 10) {
        notice(context, 'Enter at least 10 characters in the revision note.');
        return;
      }
    }
    if (fillingRequirements && draft.attachments.isEmpty) {
      notice(context, 'Attach a pending requirement before submitting.');
      return;
    }
    setState(() => busy = true);
    final result = await api.submitMobileForm(
      draft.id == null ? 'proposals' : 'proposals/${draft.id}/revise',
      {
        if (!fillingRequirements) ...{
          'details[title]': draft.title,
          'details[description]': draft.description,
          'details[venue]': draft.venue,
          'details[starts_at]': draft.startsAt!.toIso8601String(),
          'details[ends_at]': draft.endsAt!.toIso8601String(),
          'details[capacity]': draft.participants,
          'details[off_campus]': draft.offCampus ? '1' : '0',
          'declaration': '1',
        },
        if (revising) 'revision': revision.text.trim(),
        for (final (index, key) in draft.deferred.indexed)
          'deferred[$index]': proposalDocumentKeys[key]!,
      },
      [
        for (final entry in draft.attachments.entries)
          ('documents[${proposalDocumentKeys[entry.key]}]', entry.value.path),
        for (final file in draft.supportingFiles)
          ('documents[supporting][]', file.path),
      ],
    );
    if (!mounted) return;
    setState(() => busy = false);
    final submitted = result.data['proposal'];
    if (result.error != null || submitted is! Map<String, dynamic>) {
      notice(
        context,
        result.error ?? 'Unable to confirm the proposal. Try again.',
      );
      return;
    }
    _upsert(Proposal.fromMobile(MobileProposal.fromJson(submitted)));
    await widget.state.refreshProposals();
    if (widget.embedded) {
      setState(() {
        draft = Proposal();
        start = end = null;
        declared = false;
        for (final controller in [title, description, venue, participants]) {
          controller.clear();
        }
      });
    } else {
      Navigator.pop(context);
    }
    notice(
      context,
      fillingRequirements
          ? 'Documents submitted.'
          : 'Proposal submitted for review.',
    );
  }

  DateTime? _combineTime(TimeOfDay? value) {
    final date = draft.date;
    if (date == null || value == null) return null;
    return DateTime(date.year, date.month, date.day, value.hour, value.minute);
  }

  void _upsert(Proposal value) {
    final records = widget.state.proposals;
    final id = value.id;
    final previous = savedDraft ?? widget.proposal;
    final index = id == null
        ? (previous == null ? -1 : records.indexOf(previous))
        : records.indexWhere(
            (proposal) => proposal.id == id || identical(proposal, previous),
          );
    if (index == -1) {
      records.insert(0, value);
    } else {
      records[index] = value;
    }
    widget.state.update();
  }

  Future<void> documents(bool pre) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      builder: (_) => DocumentSheet(
        proposal: draft,
        pre: pre,
        pendingOnly: fillingRequirements,
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final fields = <Widget>[
      AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Activity Proposal',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 18),
            if (fillingRequirements)
              Text(draft.title, style: const TextStyle(fontSize: 16))
            else ...[
              LabeledField(
                'Event Title',
                controller: title,
                hint: 'Enter event Title',
              ),
              LabeledField(
                'Event Description',
                controller: description,
                hint: 'Write event description',
                lines: 5,
              ),
              DateField(
                label: 'Proposed Date',
                value: draft.date,
                futureOnly: true,
                allowPast: revising,
                onChanged: (value) => setState(() => draft.date = value),
              ),
              for (final (label, value, isStart) in [
                ('Start time', start, true),
                ('End time', end, false),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: OutlinedButton.icon(
                    onPressed: busy
                        ? null
                        : () async {
                            final selected = await showTimePicker(
                              context: context,
                              initialTime:
                                  value ?? const TimeOfDay(hour: 8, minute: 0),
                            );
                            if (selected == null || !mounted) return;
                            setState(() {
                              if (isStart) {
                                start = selected;
                              } else {
                                end = selected;
                              }
                            });
                          },
                    icon: const Icon(Icons.schedule),
                    label: Text(
                      '$label *  ${value?.format(context) ?? 'Select time'}',
                    ),
                  ),
                ),
              LabeledField('Venue', controller: venue, hint: 'Enter venue'),
              LabeledField(
                'Expected Participants',
                controller: participants,
                hint: 'Enter expected number of participants',
                number: true,
              ),
              CheckboxListTile(
                title: const Text('Off-campus activity'),
                value: draft.offCampus,
                onChanged: busy
                    ? null
                    : (value) =>
                          setState(() => draft.offCampus = value ?? false),
                contentPadding: EdgeInsets.zero,
              ),
              if (revising)
                LabeledField('Revision note', controller: revision, lines: 3),
            ],
            if (!fillingRequirements) ...[
              const SizedBox(height: 10),
              const Text('Additional supporting files'),
              for (final name
                  in draft.existingAttachments['supporting'] ??
                      const <String>[])
                Text(name, style: const TextStyle(color: muted)),
              SupportingFiles(
                files: draft.supportingFiles,
                onChanged: (values) => setState(() {
                  draft.supportingFiles
                    ..clear()
                    ..addAll(values);
                }),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: FilledButton(
              onPressed: busy ? null : () => documents(true),
              style: FilledButton.styleFrom(
                backgroundColor: purple,
                minimumSize: const Size(40, 58),
              ),
              child: const Text(
                'Pre-Activity Form',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton(
              onPressed: busy ? null : () => documents(false),
              style: FilledButton.styleFrom(
                backgroundColor: purple,
                minimumSize: const Size(40, 58),
              ),
              child: const Text(
                'Post-Activity Form',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
      if (!fillingRequirements) ...[
        CheckboxListTile(
          title: const Text(
            'I confirm this proposal and its documents are accurate. *',
          ),
          value: declared,
          onChanged: busy
              ? null
              : (value) => setState(() => declared = value ?? false),
          contentPadding: EdgeInsets.zero,
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 18),
          child: Text(
            'Your proposal will be sent to the Student Leadership Unit Head for reviews',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 12, height: 1.6),
          ),
        ),
      ],
      Row(
        children: [
          if (draft.id == null) ...[
            Expanded(
              child: FilledButton(
                onPressed: busy ? null : () => _save(false),
                style: FilledButton.styleFrom(
                  backgroundColor: purple,
                  minimumSize: const Size(40, 44),
                ),
                child: const Text('Save Draft'),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: FilledButton(
              onPressed: busy ? null : () => _save(true),
              style: FilledButton.styleFrom(minimumSize: const Size(40, 44)),
              child: Text(
                busy
                    ? 'Submitting…'
                    : (fillingRequirements
                          ? 'Submit Documents'
                          : 'Submit Proposal'),
              ),
            ),
          ),
        ],
      ),
    ];
    if (widget.embedded) {
      return Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: fields,
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity Proposal', style: TextStyle(fontSize: 20)),
      ),
      body: SafeArea(
        child: Form(
          key: form,
          child: ListView(padding: const EdgeInsets.all(20), children: fields),
        ),
      ),
    );
  }
}

class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.futureOnly = false,
    this.allowPast = false,
  });
  final String label;
  final DateTime? value;
  final bool futureOnly;
  final bool allowPast;
  final ValueChanged<DateTime> onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              TextSpan(
                text: ' *',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          key: ValueKey('$label$value'),
          style: const TextStyle(fontSize: 14, height: 1.3),
          initialValue: value == null ? '' : dateLabel(value!),
          readOnly: true,
          decoration: const InputDecoration(
            hintText: 'Select date',
            isDense: true,
            suffixIconConstraints: BoxConstraints(minWidth: 46, minHeight: 46),
            suffixIcon: Icon(Icons.calendar_month_outlined),
          ),
          validator: (_) => value == null ? '$label is required' : null,
          onTap: () async {
            final now = DateUtils.dateOnly(DateTime.now());
            final first = futureOnly && !allowPast ? now : DateTime(2000);
            final last = futureOnly ? DateTime(now.year + 5) : now;
            final initial =
                value == null || value!.isBefore(first) || value!.isAfter(last)
                ? now
                : value!;
            final date = await showDatePicker(
              context: context,
              initialDate: initial,
              firstDate: first,
              lastDate: last,
            );
            if (date != null && context.mounted) onChanged(date);
          },
        ),
      ],
    ),
  );
}

class UploadButton extends StatefulWidget {
  const UploadButton({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.showHint = true,
    this.attachmentStyle = false,
    this.imagesOnly = false,
  });
  final String label;
  final Attachment? value;
  final bool showHint;
  final bool attachmentStyle;
  final bool imagesOnly;
  final ValueChanged<Attachment?> onChanged;
  @override
  State<UploadButton> createState() => _UploadButtonState();
}

class _UploadButtonState extends State<UploadButton> {
  bool busy = false;
  Future<void> pick() async {
    setState(() => busy = true);
    try {
      final file = await DeviceMedia.pick(imagesOnly: widget.imagesOnly);
      if (mounted && file != null) widget.onChanged(file);
    } on PlatformException catch (error) {
      if (mounted) {
        notice(context, error.message ?? 'Unable to attach this file.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (widget.attachmentStyle)
        OutlinedButton(
          onPressed: busy ? null : pick,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(48, 48),
            side: const BorderSide(color: border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(9),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  busy
                      ? 'Opening files...'
                      : widget.value?.name ?? widget.label,
                  style: const TextStyle(color: muted, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.attach_file, color: muted, size: 22),
            ],
          ),
        )
      else
        OutlinedButton.icon(
          onPressed: busy ? null : pick,
          style: OutlinedButton.styleFrom(
            side: BorderSide(
              color: widget.value == null
                  ? (widget.attachmentStyle ? border : Colors.white)
                  : green,
            ),
            alignment: Alignment.centerLeft,
            minimumSize: Size(48, widget.attachmentStyle ? 48 : 38),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          iconAlignment: widget.attachmentStyle
              ? IconAlignment.end
              : IconAlignment.start,
          icon: Icon(
            widget.value == null
                ? (widget.attachmentStyle
                      ? Icons.attach_file
                      : Icons.cloud_upload_outlined)
                : Icons.check_circle_outline,
            size: 20,
          ),
          label: Text(
            busy ? 'Opening files...' : widget.value?.name ?? widget.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      if (widget.showHint) const SizedBox(height: 8),
      if (widget.showHint || widget.value != null)
        Row(
          children: [
            const Expanded(
              child: Text(
                'PDF, JPG or PNG · Maximum 10 MB each',
                style: TextStyle(color: muted, fontSize: 10),
              ),
            ),
            if (widget.value != null)
              IconButton(
                tooltip: 'Remove attachment',
                visualDensity: VisualDensity.compact,
                onPressed: () => widget.onChanged(null),
                icon: const Icon(Icons.close, size: 17),
              ),
          ],
        ),
    ],
  );
}

class SupportingFiles extends StatelessWidget {
  const SupportingFiles({
    super.key,
    required this.files,
    required this.onChanged,
  });

  final List<Attachment> files;
  final ValueChanged<List<Attachment>> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (index, file) in files.indexed)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.attach_file),
          title: Text(file.name),
          trailing: IconButton(
            tooltip: 'Remove ${file.name}',
            icon: const Icon(Icons.close),
            onPressed: () => onChanged([...files]..removeAt(index)),
          ),
        ),
      UploadButton(
        label: files.isEmpty ? 'Attach file' : 'Attach another file',
        value: null,
        onChanged: (file) {
          if (file != null) onChanged([...files, file]);
        },
      ),
    ],
  );
}

class DocumentSheet extends StatefulWidget {
  const DocumentSheet({
    super.key,
    required this.proposal,
    required this.pre,
    this.pendingOnly = false,
  });
  final Proposal proposal;
  final bool pre;
  final bool pendingOnly;
  @override
  State<DocumentSheet> createState() => _DocumentSheetState();
}

class _DocumentSheetState extends State<DocumentSheet> {
  String _documentKey(String name) => '${widget.pre ? 'pre' : 'post'}:$name';

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * .85,
      child: AppCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${widget.pre ? 'Pre' : 'Post'}-Activity Form',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: [
                  for (final name in widget.pre ? preDocuments : postDocuments)
                    if (!widget.pendingOnly ||
                        widget.proposal.deferred.contains(_documentKey(name)) ||
                        widget.proposal.attachments.containsKey(
                          _documentKey(name),
                        ))
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF151127),
                          borderRadius: BorderRadius.circular(17),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text.rich(
                              TextSpan(
                                text: name,
                                children: [
                                  if (name == 'Budget Proposal')
                                    const TextSpan(text: ' (optional)')
                                  else
                                    const TextSpan(
                                      text: ' *',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                ],
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            for (final existing
                                in widget
                                        .proposal
                                        .existingAttachments[_documentKey(
                                      name,
                                    )] ??
                                    const <String>[])
                              Text(
                                'Current file: $existing',
                                style: const TextStyle(color: muted),
                              ),
                            UploadButton(
                              label: 'Upload files',
                              value: widget
                                  .proposal
                                  .attachments[_documentKey(name)],
                              onChanged: (value) => setState(() {
                                final key = _documentKey(name);
                                widget.proposal.setDocument(key, value);
                                if (value == null && widget.pendingOnly)
                                  widget.proposal.deferred.add(key);
                              }),
                            ),
                            if (name != 'Budget Proposal' &&
                                !widget.pendingOnly &&
                                !widget.proposal.hasDocument(
                                  _documentKey(name),
                                ))
                              CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('To be followed'),
                                value: widget.proposal.deferred.contains(
                                  _documentKey(name),
                                ),
                                onChanged: (value) => setState(() {
                                  final key = _documentKey(name);
                                  if (value == true) {
                                    widget.proposal.deferred.add(key);
                                  } else {
                                    widget.proposal.deferred.remove(key);
                                  }
                                }),
                              ),
                            if ((widget.pre && name == 'Budget Proposal') ||
                                (!widget.pre &&
                                    name == 'Attendance Sheet')) ...[
                              const SizedBox(height: 8),
                              const Text(
                                'for activities conducted outside the school/university',
                                style: TextStyle(color: muted, fontSize: 11),
                              ),
                            ],
                            if (name == 'CMO No. 63') ...[
                              const SizedBox(height: 8),
                              const Text(
                                '(CHED Memorandum Order No. 63)',
                                style: TextStyle(color: muted, fontSize: 11),
                              ),
                            ],
                          ],
                        ),
                      ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Center(
                child: SizedBox(
                  width: 156,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: purple,
                      minimumSize: const Size(156, 40),
                    ),
                    child: const Text('Save'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
