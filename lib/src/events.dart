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
        .where((e) =>
            e.date.year == today.year &&
            e.date.month == today.month &&
            e.date.day == today.day)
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
          AttendanceCard(event: ongoingEvents.first, state: state)
        else
          const Center(
            child: Text('No ongoing events today',
                style: TextStyle(fontSize: 12, color: muted)),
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
              if (state.events.length > 1) eventSection(state.events[1]),
              for (final event in state.events.skip(2).take(2))
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: eventSection(event),
                ),
              const SizedBox(height: 18),
              // Keep the supplied campaign artwork intact; expose its copy to accessibility.
              if (state.events.isNotEmpty)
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
              if (state.events.isNotEmpty) detailsFor(state.events.last),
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
              onPressed: event.registered
                  ? null
                  : () {
                      event.registered = true;
                      state.update();
                    },
              label: Text(event.registered ? 'Registered' : 'Register now'),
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
    setState(() => busy = true);
    try {
      // Capture GPS location (required by backend for attendance validation).
      Position? position;
      try {
        final serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          if (!mounted) return;
          notice(
            context,
            'Location services are disabled. Enable location in device settings and try again.',
          );
          setState(() => busy = false);
          return;
        }
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
          if (permission == LocationPermission.denied) {
            if (!mounted) return;
            notice(
              context,
              'Location permission is required for attendance. Grant it in device settings and try again.',
            );
            setState(() => busy = false);
            return;
          }
        }
        if (permission == LocationPermission.deniedForever) {
          if (!mounted) return;
          notice(
            context,
            'Location permission is permanently denied. Enable it in app settings to record attendance.',
          );
          setState(() => busy = false);
          return;
        }
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: 15),
        );
      } catch (e) {
        if (!mounted) return;
        notice(
          context,
          'Unable to get location. Enable location and try again.',
        );
        setState(() => busy = false);
        return;
      }

      final photo = await DeviceMedia.pick(photo: true);
      if (!mounted || photo == null) return;
      final event = widget.event;
      setState(() {
        if (timeIn) {
          event.timeInPhoto = photo;
          event.timeIn = DateTime.now();
        } else {
          event.timeOutPhoto = photo;
          event.timeOut = DateTime.now();
        }
      });
      widget.state.update();
      // Submit attendance evidence to backend with GPS location.
      final clockError = await api.clock(
        action: timeIn ? 'in' : 'out',
        photoPath: photo.path,
        lat: position.latitude,
        lng: position.longitude,
        accuracy: position.accuracy,
      );
      if (!mounted) return;
      if (clockError == null) {
        notice(context, timeIn ? 'Time-in submitted.' : 'Time-out submitted.');
      } else if (clockError.contains('Confirm your Student ID')) {
        final confirmed = await _confirmStudentIdDialog();
        if (!mounted) return;
        if (confirmed) {
          // Retry once after confirming student ID.
          final retryError = await api.clock(
            action: timeIn ? 'in' : 'out',
            photoPath: photo.path,
            lat: position.latitude,
            lng: position.longitude,
            accuracy: position.accuracy,
          );
          if (!mounted) return;
          if (retryError == null) {
            notice(context, timeIn ? 'Time-in submitted.' : 'Time-out submitted.');
          } else {
            notice(context, timeIn ? 'Time-in failed: $retryError' : 'Time-out failed: $retryError');
          }
        } else {
          notice(context, 'Student ID confirmation was cancelled.');
        }
      } else {
        notice(context, timeIn ? 'Time-in failed: $clockError' : 'Time-out failed: $clockError');
      }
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

  /// Shows a dialog asking the user to confirm their Student ID before
  /// attendance can be recorded. Returns true if the user confirmed successfully.
  Future<bool> _confirmStudentIdDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setState) => AlertDialog(
          title: const Text('Confirm Student ID'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Your Student ID must be confirmed before recording attendance.',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                key: const ValueKey('student-id-field'),
                decoration: const InputDecoration(
                  labelText: 'Student ID',
                  border: OutlineInputBorder(),
                ),
                maxLength: 40,
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                controller.dispose();
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: controller.text.isEmpty
                  ? null
                  : () async {
                      final id = controller.text.trim();
                      final error = await api.confirmStudentId(id);
                      if (!mounted) return;
                      if (error == null) {
                        controller.dispose();
                        Navigator.pop(dialogContext, true);
                      } else {
                        notice(context, 'Confirm failed: $error');
                      }
                    },
              child: const Text('Confirm'),
            ),
          ],
        ),
      ),
    );
    return result == true;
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
            const Center(child: StatusChip('Under review'))
          else
            Center(
              child: FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        if (event.timeInPhoto == null ||
                            event.timeOutPhoto == null ||
                            reflection.text.trim().isEmpty) {
                          notice(
                            context,
                            'Add both attendance photos and your reflection before submitting.',
                          );
                          return;
                        }
                        event.reflection = reflection.text.trim();
                        event.submitted = true;
                        setState(() {});
                        widget.state.update();
                        // Submit journal to backend.
                        final journalOk = await api.journal(
                          assignmentId: event.id,
                          module: 'module_1',
                          answer: reflection.text.trim(),
                        );
                        if (!mounted) return;
                        if (journalOk) {
                          notice(context, 'Attendance submitted for review.');
                        } else {
                          notice(context, 'Attendance saved locally; server submit failed.');
                        }
                      },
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
    void takePhoto() {
      if (!timeIn && event.timeInPhoto == null) {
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
                  time == null ? 'March 18, 2026' : dateLabel(time),
                  style: const TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  time == null
                      ? (timeIn ? '8:00 AM' : '4:00 PM')
                      : clockLabel(time),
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
                    onPressed: busy || event.submitted ? null : takePhoto,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF858585),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: photo == null
                        ? const Icon(
                            Icons.camera_alt_outlined,
                            color: Color(0xFF282828),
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
                    onPressed: busy || event.submitted ? null : takePhoto,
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
