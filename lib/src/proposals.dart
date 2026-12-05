import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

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
                        child: Avatar(name: member.name, size: 56),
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
                      if (proposal.status == 'Draft' ||
                          proposal.status == 'Needs revision') {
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

void _viewProposal(BuildContext context, AppState state, Proposal proposal) => showDialog<void>(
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
            '${proposal.attachments.length} supporting documents attached',
            style: const TextStyle(fontSize: 12, color: muted),
          ),
          if (proposal.adminFeedback != null && proposal.adminFeedback!.isNotEmpty) ...[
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
              style: const TextStyle(fontSize: 12, color: Color(0xFFFF6A6A), height: 1.6),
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
      if (proposal.status == 'Needs revision')
        FilledButton(
          onPressed: () {
            Navigator.pop(dialog);
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => ProposalEditor(state: state, proposal: proposal),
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
    itemHeight: null,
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
          child: Text(displayedStatus(s), style: const TextStyle(fontSize: 14)),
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
  late final draft = widget.proposal ?? Proposal();
  late final title = TextEditingController(text: draft.title);
  late final description = TextEditingController(text: draft.description);
  late final venue = TextEditingController(text: draft.venue);
  late final participants = TextEditingController(text: draft.participants);
  @override
  void dispose() {
    for (final c in [title, description, venue, participants]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save(bool submit) {
    if (!widget.state.canPropose) {
      notice(context, 'Only assigned moderators can propose activities.');
      return;
    }
    if (submit && !form.currentState!.validate()) return;
    if (submit && draft.missingDocuments.isNotEmpty) {
      showDialog<void>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Required documents missing'),
          content: SingleChildScrollView(
            child: Text(
              'Upload both document sets before submitting. Budget Proposal is optional.\n\n${draft.missingDocuments.join('\n')}',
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
    draft.status = submit ? 'Under review' : 'Draft';
    if (!widget.state.proposals.contains(draft)) {
      widget.state.proposals.insert(0, draft);
    }
    widget.state.update();
    if (!widget.embedded) Navigator.pop(context);
    notice(
      context,
      submit
          ? 'Proposal saved for review in this preview.'
          : 'Draft saved for this preview session.',
    );
  }

  Future<void> documents(bool pre) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      builder: (_) => DocumentSheet(proposal: draft, pre: pre),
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
              onChanged: (value) => setState(() => draft.date = value),
            ),
            LabeledField('Venue', controller: venue, hint: 'Enter venue'),
            LabeledField(
              'Expected Participants',
              controller: participants,
              hint: 'Enter expected number of participants',
              number: true,
            ),
            UploadButton(
              label: 'Upload files',
              showHint: false,
              value: draft.extra,
              onChanged: (value) => setState(() => draft.extra = value),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: FilledButton(
              onPressed: () => documents(true),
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
              onPressed: () => documents(false),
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
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Text(
          'Your proposal will be sent to the Student Leadership Unit Head for reviews',
          textAlign: TextAlign.center,
          style: TextStyle(color: muted, fontSize: 12, height: 1.6),
        ),
      ),
      Row(
        children: [
          Expanded(
            child: FilledButton(
              onPressed: () => _save(false),
              style: FilledButton.styleFrom(
                backgroundColor: purple,
                minimumSize: const Size(40, 44),
              ),
              child: const Text('Save Draft'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              onPressed: () => _save(true),
              style: FilledButton.styleFrom(minimumSize: const Size(40, 44)),
              child: const Text('Submit Proposal'),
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
  });
  final String label;
  final DateTime? value;
  final bool futureOnly;
  final ValueChanged<DateTime> onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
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
            final first = futureOnly ? now : DateTime(2000);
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
  });
  final String label;
  final Attachment? value;
  final bool showHint;
  final bool attachmentStyle;
  final ValueChanged<Attachment?> onChanged;
  @override
  State<UploadButton> createState() => _UploadButtonState();
}

class _UploadButtonState extends State<UploadButton> {
  bool busy = false;
  Future<void> pick() async {
    setState(() => busy = true);
    try {
      final file = await DeviceMedia.pick();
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

class DocumentSheet extends StatefulWidget {
  const DocumentSheet({super.key, required this.proposal, required this.pre});
  final Proposal proposal;
  final bool pre;
  @override
  State<DocumentSheet> createState() => _DocumentSheetState();
}

class _DocumentSheetState extends State<DocumentSheet> {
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
                          Text(
                            '$name${name == 'Budget Proposal' ? ' (optional)' : ''}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 10),
                          UploadButton(
                            label: 'Upload files',
                            value: widget
                                .proposal
                                .attachments['${widget.pre ? 'pre' : 'post'}:$name'],
                            onChanged: (value) => setState(() {
                              final key =
                                  '${widget.pre ? 'pre' : 'post'}:$name';
                              if (value == null) {
                                widget.proposal.attachments.remove(key);
                              } else {
                                widget.proposal.attachments[key] = value;
                              }
                            }),
                          ),
                          if ((widget.pre && name == 'Budget Proposal') ||
                              (!widget.pre && name == 'Attendance Sheet')) ...[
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
