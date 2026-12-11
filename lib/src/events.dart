import 'dart:io';

import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'api.dart';
import 'dashboard.dart';
import 'model.dart';
import 'style.dart';

String eventArt(Event event) => event.title.contains('Fair')
    ? 'event-fair'
    : event.title.contains('Outreach')
    ? 'event-outreach'
    : 'event-leadership';

class EventsPage extends StatefulWidget {
  const EventsPage({super.key, required this.state});
  final AppState state;
  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  Event? expandedEvent;
  AppState get state => widget.state;

  /// Returns events whose date is today (same day), ordered as in state.events.
  List<Event> get ongoingEvents {
    final today = DateTime.now();
    return state.events
        .where(
          (e) => e.remote
              ? e.registered &&
                    (DateUtils.isSameDay(e.date, today) ||
                        (e.timeOut != null && !e.submitted))
              : DateUtils.isSameDay(e.date, today),
        )
        .toList();
  }

  void toggleDetails(Event event) => setState(() {
    expandedEvent = identical(expandedEvent, event) ? null : event;
  });
  Widget detailsFor(Event event) => AnimatedSize(
    duration: const Duration(milliseconds: 240),
    curve: Curves.easeInOut,
    alignment: Alignment.topCenter,
    child: identical(expandedEvent, event)
        ? Padding(
            padding: const EdgeInsets.only(top: 14),
            child: _EventDetails(
              key: ValueKey('inline-details-${event.title}'),
              event: event,
              state: state,
              onClose: () => toggleDetails(event),
            ),
          )
        : const SizedBox(width: double.infinity),
  );
  Widget eventSection(Event event) => Column(
    key: ValueKey('event-section-${event.title}'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _EventTile(
        event: event,
        expanded: identical(expandedEvent, event),
        onDetails: () => toggleDetails(event),
      ),
      detailsFor(event),
    ],
  );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) => ListView(
      key: const ValueKey('events-list'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 22),
      children: [
        if (ongoingEvents.isNotEmpty)
          for (final event in ongoingEvents)
            AttendanceCard(key: ValueKey(event.id), event: event, state: state)
        else
          const Center(
            child: Text(
              'No ongoing events today',
              style: TextStyle(fontSize: 12, color: muted),
            ),
          ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 26),
          child: Column(
            children: [
              SectionTitle(
                'Upcoming Events',
                action: 'View Full Calendar',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: const Text('Upcoming Events')),
                      body: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [CalendarCard(state: state)],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (state.events.isEmpty)
                const Text(
                  'No events available.',
                  style: TextStyle(color: muted),
                ),
              for (final event in state.events)
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: eventSection(event),
                ),
              const SizedBox(height: 18),
              // Keep the supplied campaign artwork intact; expose its copy to accessibility.
              if (state.events.isNotEmpty && !state.events.last.remote)
                Semantics(
                  label:
                      'FEATURED EVENT. ${state.events.last.title}. ${state.events.last.description} +${state.events.last.points} points.',
                  child: AspectRatio(
                    aspectRatio: 352 / 277,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const ExcludeSemantics(
                          child: UiArt('featured-event', fit: BoxFit.fill),
                        ),
                        Align(
                          alignment: const Alignment(0, .91),
                          child: FractionallySizedBox(
                            widthFactor: .34,
                            heightFactor: .15,
                            child: TextButton(
                              onPressed: () => toggleDetails(state.events.last),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.transparent,
                                padding: EdgeInsets.zero,
                              ),
                              child: const Text('Join Event'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _EventTile extends StatelessWidget {
  const _EventTile({
    required this.event,
    required this.expanded,
    required this.onDetails,
  });
  final Event event;
  final bool expanded;
  final VoidCallback onDetails;
  @override
  Widget build(BuildContext context) {
    final status = event.registered
        ? 'Registered'
        : event.title.contains('Fair')
        ? 'Pending'
        : 'Open';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return Container(
      key: ValueKey('event-card-${event.title}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131A2B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF29324A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: panel,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      months[event.date.month - 1],
                      style: const TextStyle(fontSize: 12, color: muted),
                    ),
                    Text(
                      '${event.date.day}',
                      style: const TextStyle(
                        fontSize: 24,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${event.time}\n${event.venue}',
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: linkBlue.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    color: linkBlue,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '+${event.points} points',
                style: const TextStyle(
                  color: green,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: UiArt(
                  eventArt(event),
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  event.description,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton(
              key: ValueKey('details-${event.title}'),
              onPressed: onDetails,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(48, 48),
                textStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(expanded ? 'Hide Details' : 'View Details'),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventDetails extends StatelessWidget {
  const _EventDetails({
    super.key,
    required this.event,
    required this.state,
    required this.onClose,
  });
  final Event event;
  final AppState state;
  final VoidCallback onClose;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF402318),
      border: Border.all(color: orange),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                event.title,
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Close event details',
              onPressed: onClose,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: UiArt(
                eventArt(event),
                width: 64,
                height: 64,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${dateLabel(event.date)}\n${event.time}\n${event.venue}',
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  color: Color(0xFFE0D2CB),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Text(
          'About this event',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          event.description,
          style: const TextStyle(
            fontSize: 14,
            height: 1.6,
            color: Color(0xFFE0D2CB),
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '+${event.points} points',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: green,
              ),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF00852B),
              ),
              icon: Icon(
                event.registered ? Icons.check_circle_outline : Icons.add,
                size: 20,
              ),
              onPressed: event.registered || event.registering
                  ? null
                  : () async {
                      if (!event.remote) {
                        event.registered = true;
                        state.update();
                        return;
                      }
                      event.registering = true;
                      state.update();
                      final result = await api.submitMobileForm(
                        'events/${event.id}',
                        {'action': 'join'},
                        const [],
                      );
                      event.registering = false;
                      if (result.data['attendance']
                          case final Map<String, dynamic> attendance) {
                        event.applyAttendance(attendance);
                      }
                      state.update();
                      if (context.mounted && result.error != null)
                        notice(context, result.error!);
                    },
              label: Text(
                event.registering
                    ? 'Registering…'
                    : event.registered
                    ? 'Registered'
                    : 'Register now',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
          'Points are awarded after your attendance is approved.',
          style: TextStyle(fontSize: 12, height: 1.5, color: Color(0xFFE0D2CB)),
        ),
      ],
    ),
  );
}

class AttendanceCard extends StatefulWidget {
  const AttendanceCard({super.key, required this.event, required this.state});
  final Event event;
  final AppState state;
  @override
  State<AttendanceCard> createState() => _AttendanceCardState();
}

class _AttendanceCardState extends State<AttendanceCard> {
  late final reflection = TextEditingController(text: widget.event.reflection);
  bool busy = false;
  @override
  void dispose() {
    reflection.dispose();
    super.dispose();
  }

  Future<void> capture(bool timeIn) async {
    if (busy) return;
    final event = widget.event;
    setState(() => busy = true);
    try {
      final position = event.remote ? await _attendanceLocation() : null;
      if (!mounted || (event.remote && position == null)) return;

      final photo = await DeviceMedia.pick(
        photo: true,
        watermark: [timeIn ? 'TIME IN' : 'TIME OUT'],
      );
      if (!mounted || photo == null) return;
      if (position != null) {
        final result = await api.submitMobileForm(
          'events/${event.id}',
          {
            'action': timeIn ? 'in' : 'out',
            'latitude': position.latitude.toString(),
            'longitude': position.longitude.toString(),
            'location_accuracy': position.accuracy.toString(),
          },
          [('photo', photo.path)],
        );
        if (!mounted) return;
        final attendance = result.data['attendance'];
        if (result.error != null || attendance is! Map<String, dynamic>) {
          notice(context, result.error ?? 'Unable to confirm attendance.');
          return;
        }
        event.applyAttendance(attendance);
      }
      if (!mounted) return;
      if (timeIn) {
        event.timeInPhoto = photo;
        event.timeIn ??= DateTime.now();
      } else {
        event.timeOutPhoto = photo;
        event.timeOut ??= DateTime.now();
      }
      widget.state.update();
      notice(context, timeIn ? 'Time-in recorded.' : 'Time-out recorded.');
    } on PlatformException catch (error) {
      if (mounted) {
        notice(
          context,
          error.message ?? 'Unable to open the camera. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<Position?> _attendanceLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        if (mounted)
          notice(context, 'Enable location services to record attendance.');
        return null;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted)
          notice(context, 'Enable location permission to record attendance.');
        return null;
      }
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );
    } catch (_) {
      if (mounted) notice(context, 'Unable to get your location. Try again.');
      return null;
    }
  }

  Future<void> _submitReflection() async {
    final event = widget.event;
    final answer = reflection.text.trim();
    if (!(event.hasTimeInPhoto || event.timeInPhoto != null) ||
        !(event.hasTimeOutPhoto || event.timeOutPhoto != null) ||
        answer.isEmpty) {
      notice(
        context,
        'Add both attendance photos and your reflection before submitting.',
      );
      return;
    }
    setState(() => busy = true);
    try {
      if (event.remote) {
        final result = await api.submitMobileForm('events/${event.id}', {
          'action': 'reflection',
          'reflection': answer,
        }, const []);
        if (!mounted) return;
        final attendance = result.data['attendance'];
        if (result.error != null || attendance is! Map<String, dynamic>) {
          notice(context, result.error ?? 'Unable to confirm the reflection.');
          return;
        }
        event.applyAttendance(attendance);
      } else {
        event.reflection = answer;
        event.submitted = true;
      }
      widget.state.update();
      notice(context, 'Attendance submitted for review.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Ongoing Events',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 20),
          Text(
            event.title,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              height: 1.15,
            ),
          ),
          Text(
            '${event.time} · ${event.venue}',
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: 13, color: muted),
          ),
          const Divider(height: 22),
          const Text(
            'Attendance',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: muted,
            ),
          ),
          const SizedBox(height: 24),
          _captureRow(true),
          const SizedBox(height: 28),
          _captureRow(false),
          const Divider(height: 36),
          const Text(
            'Reflection',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: muted,
            ),
          ),
          const SizedBox(height: 30),
          SizedBox(
            height: 305,
            child: CustomPaint(
              painter: _ReflectionLines(),
              child: TextField(
                key: const ValueKey('reflection'),
                controller: reflection,
                readOnly: event.submitted,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 14,
                  height: 2.55,
                ),
                onChanged: (text) => event.reflection = text,
                decoration: const InputDecoration(
                  filled: false,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 46,
                    vertical: 8,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 34),
          if (event.submitted)
            Center(
              child: StatusChip(
                event.attendanceStatus == 'approved'
                    ? 'Approved'
                    : 'Under review',
              ),
            )
          else
            Center(
              child: FilledButton(
                onPressed: busy ? null : _submitReflection,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF00AE00),
                  minimumSize: const Size(130, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: const Text(
                  'Submit',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _captureRow(bool timeIn) {
    final event = widget.event;
    final photo = timeIn ? event.timeInPhoto : event.timeOutPhoto;
    final time = timeIn ? event.timeIn : event.timeOut;
    final proofSaved = timeIn ? event.hasTimeInPhoto : event.hasTimeOutPhoto;
    void takePhoto() {
      if (!timeIn && !event.hasTimeInPhoto && event.timeInPhoto == null) {
        notice(context, 'Capture your time-in photo first.');
        return;
      }
      capture(timeIn);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time == null ? 'Not recorded' : dateLabel(time),
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  time == null ? '—' : clockLabel(time),
                  style: const TextStyle(
                    fontSize: 30,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 130,
            child: Column(
              children: [
                SizedBox(
                  height: 44,
                  width: 130,
                  child: FilledButton(
                    onPressed: busy || event.submitted || proofSaved
                        ? null
                        : takePhoto,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF858585),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: photo == null
                        ? Icon(
                            proofSaved
                                ? Icons.check_circle_outline
                                : Icons.camera_alt_outlined,
                            color: const Color(0xFF282828),
                            size: 26,
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.file(
                              File(photo.path),
                              width: 130,
                              height: 44,
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 130,
                  child: FilledButton(
                    onPressed: busy || event.submitted || proofSaved
                        ? null
                        : takePhoto,
                    style: FilledButton.styleFrom(
                      backgroundColor: timeIn
                          ? const Color(0xFF008900)
                          : const Color(0xFFFF0000),
                      minimumSize: const Size(130, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      timeIn ? 'Time in' : 'Time out',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReflectionLines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF292E40)
      ..strokeWidth = 1;
    for (var y = 31.0; y < size.height; y += 37) {
      canvas.drawLine(Offset(48, y), Offset(size.width - 48, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
