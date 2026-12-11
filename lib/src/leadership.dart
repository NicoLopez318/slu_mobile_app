import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'model.dart';
import 'proposals.dart';
import 'style.dart';

class LeadershipPage extends StatefulWidget {
  const LeadershipPage({super.key, required this.profile});
  final UserProfile profile;

  @override
  State<LeadershipPage> createState() => _LeadershipPageState();
}

class _LeadershipPageState extends State<LeadershipPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.profile.name?.toUpperCase(),
  );
  late final _student = TextEditingController(text: widget.profile.studentId);
  late final _course = TextEditingController(
    text: widget.profile.course?.toUpperCase(),
  );
  final _position = TextEditingController();
  final _revision = TextEditingController();
  final _files = <String, Attachment>{};
  final _deferred = <String>{};
  List<Attachment> _supporting = [];
  Map<String, dynamic>? _application;
  Map<String, dynamic>? _options;
  String? _error;
  int? _organization;
  String? _year;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final controller in [_name, _student, _course, _position, _revision]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final result = await api.getMobileForm('leadership');
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = result.error;
      if (result.error != null) return;
      _options = result.data;
      _applyApplication(result.data['application']);
    });
  }

  void _applyApplication(dynamic value) {
    _application = value is Map<String, dynamic> ? value : null;
    final deferred = _application?['deferred'];
    _deferred
      ..clear()
      ..addAll(
        deferred is List ? deferred.whereType<String>() : const <String>[],
      );
  }

  Map<String, dynamic> get _requirements =>
      (_options?['requirements'] as Map<String, dynamic>?) ?? const {};

  bool get _isRevision => _application?['status'] == 'needs_revision';

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    final fresh = _application == null;
    if (fresh &&
        _requirements.keys.any(
          (key) => !_files.containsKey(key) && !_deferred.contains(key),
        )) {
      notice(context, 'Attach each requirement or mark it To be followed.');
      return;
    }
    if (!fresh && !_isRevision && _files.isEmpty && _supporting.isEmpty) {
      notice(context, 'Attach a pending requirement before submitting.');
      return;
    }
    if (_isRevision && _revision.text.trim().length < 10) {
      notice(context, 'Enter at least 10 characters in the revision note.');
      return;
    }
    setState(() => _busy = true);
    final result = await api.submitMobileForm(
      'leadership',
      {
        if (fresh) ...{
          'name': _name.text.trim().toUpperCase(),
          'student_id': _student.text.trim(),
          'course': _course.text.trim().toUpperCase(),
          'year_level': _year!,
          'details[organization_id]': _organization.toString(),
          'details[position]': _position.text.trim().toUpperCase(),
        },
        if (_isRevision) 'revision': _revision.text.trim(),
        for (final (index, key) in _deferred.indexed) 'deferred[$index]': key,
      },
      [
        for (final entry in _files.entries)
          ('documents[${entry.key}]', entry.value.path),
        for (final file in _supporting) ('documents[supporting][]', file.path),
      ],
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (result.error != null) {
      notice(context, result.error!);
      return;
    }
    setState(() {
      _applyApplication(result.data['application']);
      _files.clear();
      _supporting = [];
      _revision.clear();
    });
    notice(
      context,
      fresh ? 'Leadership application submitted.' : 'Requirements submitted.',
    );
    if (_application == null) await _load();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Apply Leadership')),
    body: SafeArea(
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    TextButton(
                      onPressed: _load,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Form(
                  key: _form,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [_buildForm(context)],
                  ),
                ),
              ),
            ),
    ),
  );

  Widget _buildForm(BuildContext context) {
    final application = _application;
    final status = application?['status']?.toString() ?? '';
    final documents = application?['documents'];
    final organizations = (_options?['organizations'] as List?) ?? const [];
    final years = ((_options?['year_levels'] as List?) ?? const [])
        .whereType<String>();
    final canEdit =
        application == null ||
        _isRevision ||
        (_deferred.isNotEmpty || _files.isNotEmpty) &&
            const ['pending', 'in_review', 'Under review'].contains(status);

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (application == null) ...[
            LabeledField(
              'Full name',
              controller: _name,
              uppercase: true,
              maxLength: 120,
            ),
            LabeledField('Student ID', controller: _student, maxLength: 40),
            LabeledField(
              'Course',
              controller: _course,
              uppercase: true,
              maxLength: 100,
            ),
            _dropdown('Year level', years.contains(_year) ? _year : null, [
              for (final year in years) (year, year),
            ], (value) => setState(() => _year = value)),
            _dropdown('Organization', _organization, [
              for (final organization in organizations.whereType<Map>())
                if (organization['id'] is int)
                  (
                    organization['id'] as int,
                    organization['name']?.toString() ?? '',
                  ),
            ], (value) => setState(() => _organization = value)),
            LabeledField(
              'Position',
              controller: _position,
              uppercase: true,
              maxLength: 100,
            ),
          ] else ...[
            Text(
              'Application ${application['ticket'] ?? ''}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(sluReviewStatus(status)),
            if (_deferred.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                '${_deferred.length} pending requirements',
                style: const TextStyle(color: orange),
              ),
            ],
            if (application['remarks'] case final String remarks)
              Text(remarks, style: const TextStyle(color: muted)),
            const SizedBox(height: 16),
          ],
          if (canEdit) ...[
            if (_isRevision)
              LabeledField('Revision note', controller: _revision, lines: 3),
            for (final entry in _requirements.entries)
              if (application == null ||
                  _isRevision ||
                  _deferred.contains(entry.key) ||
                  _files.containsKey(entry.key))
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${entry.value} *',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      if (documents is Map)
                        for (final name in mobileDocumentNames(
                          documents[entry.key],
                        ))
                          Text(
                            'Current file: $name',
                            style: const TextStyle(color: muted),
                          ),
                      const SizedBox(height: 8),
                      UploadButton(
                        label: 'Attach file',
                        value: _files[entry.key],
                        onChanged: (file) => setState(() {
                          if (file == null) {
                            _files.remove(entry.key);
                            if (application != null) _deferred.add(entry.key);
                          } else {
                            _files[entry.key] = file;
                            _deferred.remove(entry.key);
                          }
                        }),
                      ),
                      if (application == null && !_files.containsKey(entry.key))
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('To be followed'),
                          value: _deferred.contains(entry.key),
                          onChanged: (value) => setState(() {
                            if (value == true) {
                              _deferred.add(entry.key);
                            } else {
                              _deferred.remove(entry.key);
                            }
                          }),
                        ),
                    ],
                  ),
                ),
            if (application == null || _isRevision) ...[
              const Text('Additional supporting files'),
              const SizedBox(height: 8),
              SupportingFiles(
                files: _supporting,
                onChanged: (files) => setState(() => _supporting = files),
              ),
            ],
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: Text(
                _busy
                    ? 'Submitting…'
                    : (application == null
                          ? 'Submit Application'
                          : 'Submit Requirements'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _dropdown<T>(
    String label,
    T? value,
    List<(T, String)> items,
    ValueChanged<T?> change,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      itemHeight: null,
      menuMaxHeight: 460,
      decoration: InputDecoration(labelText: '$label *'),
      onChanged: items.isEmpty || _busy ? null : change,
      validator: (value) => value == null ? 'Select $label' : null,
      items: [
        for (final (id, name) in items)
          DropdownMenuItem(
            value: id,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(name, style: const TextStyle(fontSize: 16)),
            ),
          ),
      ],
    ),
  );
}
