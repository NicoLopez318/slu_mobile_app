import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class Attachment {
  const Attachment({required this.name, required this.path});
  final String name, path;
}

class DeviceMedia {
  static const _channel = MethodChannel('iserve/device');
  static Future<Attachment?> pick({bool photo = false}) async {
    if (kIsWeb || !Platform.isAndroid) {
      throw PlatformException(
        code: 'ANDROID',
        message: 'Camera and file uploads are available on Android.',
      );
    }
    final result = await _channel.invokeMapMethod<String, dynamic>(
      photo ? 'capturePhoto' : 'pickDocument',
    );
    if (result == null) return null;
    return Attachment(
      name: result['name'] as String,
      path: result['path'] as String,
    );
  }
}

class Member {
  Member(this.name, this.role, {this.moderator = false});
  final String name, role;
  bool moderator;
}

const referencePostCopy =
    "lorem ipsum dolor sit amet consectetur adipiscing elit id quibusdam facilis sunt minim deserunt culpa illum quod fuga distinctio laboris eiusmod dolor dolor omnis aliqua quidem non tempor vel facilis excepturi assumenda facilis ut cupiditate consectetur est officia vero facilis aliqua corrupti expedita excepteur fuga tempor duis adipiscing deserunt est";

class Post {
  Post(
    this.author,
    this.text, {
    this.organization = false,
    this.image,
    this.kudos = 0,
    this.artwork,
    this.commentCount = 0,
  });
  final String author, text;
  final bool organization;
  final Attachment? image;
  final String? artwork;
  final int commentCount;
  int kudos;
  bool liked = false;
  final List<String> comments = [];
}

class Event {
  Event(
    this.title,
    this.date,
    this.time,
    this.venue,
    this.points,
    this.description, {
    this.registered = false,
  });
  final String title, time, venue, description;
  final DateTime date;
  final int points;
  bool registered;
  Attachment? timeInPhoto, timeOutPhoto;
  DateTime? timeIn, timeOut;
  String reflection = '';
  bool submitted = false;
}

const preDocuments = [
  'Letter of Intent',
  'Program Matrix',
  'Evaluation Form',
  'Budget Proposal',
  'Consent Form/Waiver',
  'CMO No. 63',
  'Resolution',
];
const postDocuments = [
  'Activity Documentation',
  'Narrative Report',
  'Evaluation Report',
  'Attendance Sheet',
  'Consent Form/Waiver',
  'CMO No. 63',
  'Financial Report',
];

class Proposal {
  Proposal({
    this.title = '',
    this.description = '',
    this.venue = '',
    this.participants = '',
    this.date,
    this.status = 'Draft',
    this.submitter = 'Franco Fernandez',
  });
  String title, description, venue, participants, status, submitter;
  DateTime? date;
  final Map<String, Attachment> attachments = {};
  Attachment? extra;
  List<String> get missingDocuments => [
    for (final name in preDocuments)
      if (name != 'Budget Proposal' && !attachments.containsKey('pre:$name'))
        'Pre: $name',
    for (final name in postDocuments)
      if (!attachments.containsKey('post:$name')) 'Post: $name',
  ];
}

class Achievement {
  Achievement(
    this.title,
    this.description,
    this.venue,
    this.award,
    this.date, {
    this.status = 'Under review',
    this.document,
    this.artwork,
  });
  final String title, description, venue, award;
  final DateTime date;
  final DateTime submitted = DateTime.now();
  final Attachment? document;
  final String? artwork;
  String status;
  late final Post socialPost = Post(
    'Franco Fernandez',
    description,
    artwork: artwork,
    kudos: 192,
    commentCount: 2,
  );
}

class AppState extends ChangeNotifier {
  String name = 'Franco Fernandez';
  String previewRole = 'President';
  bool get president => previewRole == 'President';
  bool get canPropose =>
      previewRole == 'Moderator' || (president && members.first.moderator);
  final members = [
    Member('Franco Fernandez', 'President', moderator: true),
    Member('May Mayers', 'Vice President', moderator: true),
    Member('Jojo Mojojo', 'Secretary', moderator: true),
    Member('Bruno Krono', 'Auditor'),
    Member('Brinson Bros', 'Treasurer'),
    Member('Mayla Malala', 'PRO'),
    Member('Jungtaek GongJu', '1st Year Representative'),
    Member('Jungtaek GongJu', '2nd Year Representative'),
    Member('Jungtaek GongJu', '3rd Year Representative'),
    Member('Jungtaek GongJu', '4th Year Representative'),
  ];
  final posts = [
    Post(
      'Funtime',
      referencePostCopy,
      organization: true,
      kudos: 192,
      commentCount: 2,
      artwork: 'organization-post-one',
    ),
    Post(
      'Funtime',
      referencePostCopy,
      organization: true,
      kudos: 192,
      commentCount: 2,
      artwork: 'organization-post-two',
    ),
  ];
  final events = [
    Event(
      'University Clean Drive',
      DateTime(2026, 3, 18),
      '8:00 AM – 4:00 PM',
      'Chapel',
      50,
      'Join your organization in keeping our campus clean. Capture your time-in and time-out photos and share a reflection.',
      registered: true,
    ),
    Event(
      'Leadership Seminar',
      DateTime(2026, 5, 20),
      '8:00 AM – 12:00 PM',
      'Chapel',
      50,
      'Learn leadership skills and develop your leadership potential.',
    ),
    Event(
      'Student Organization Fair',
      DateTime(2026, 5, 22),
      '1:00 PM – 4:00 PM',
      'Forest',
      30,
      'Discover organizations and find your community.',
    ),
    Event(
      'Community Outreach Program',
      DateTime(2026, 5, 25),
      '7:00 AM – 12:00 PM',
      'Gym',
      60,
      'Give back to the community and make a positive impact.',
      registered: true,
    ),
    Event(
      'Leadership Summit 2026',
      DateTime(2026, 5, 28),
      '8:00 AM – 5:00 PM',
      'University Hall',
      80,
      'Empowering leaders. Building communities. Join the biggest leadership event of the year!',
    ),
  ];
  final proposals = [
    Proposal(
      title: 'Organization Recruitment',
      submitter: 'Juju mujuju',
      date: DateTime(2026, 5, 12),
      status: 'Under review',
    ),
    Proposal(
      title: 'Organization Recruitment',
      submitter: 'Junas Muna',
      date: DateTime(2026, 5, 12),
      status: 'Approved',
    ),
    Proposal(
      title: 'Organization Recruitment',
      submitter: 'Lunas Bukas',
      date: DateTime(2026, 5, 12),
      status: 'Needs revision',
    ),
    Proposal(
      title: 'Organization Recruitment',
      submitter: 'Buras Bukas',
      date: DateTime(2026, 5, 12),
      status: 'Approved',
    ),
  ];
  final achievements = [
    Achievement(
      'Achievement 001',
      referencePostCopy,
      'University Hall',
      'Leadership Award',
      DateTime(2026, 5, 18),
    ),
    Achievement(
      'Achievement 002',
      referencePostCopy,
      'University Hall',
      'Leadership Award',
      DateTime(2026, 5, 18),
      status: 'Approved',
      artwork: 'achievement-one',
    ),
    Achievement(
      'Achievement 003',
      referencePostCopy,
      'University Hall',
      'Leadership Award',
      DateTime(2026, 5, 18),
      status: 'Needs revision',
    ),
    Achievement(
      'Achievement 004',
      referencePostCopy,
      'University Hall',
      'Leadership Award',
      DateTime(2026, 5, 18),
      status: 'Approved',
      artwork: 'achievement-two',
    ),
    Achievement(
      'Achievement 005',
      referencePostCopy,
      'University Hall',
      'Leadership Award',
      DateTime(2026, 5, 18),
      status: 'Declined',
    ),
  ];
  final notifications = [true, true, false, true];
  void update() => notifyListeners();
}

String dateLabel(DateTime value) =>
    '${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][value.month - 1]} ${value.day}, ${value.year}';
String clockLabel(DateTime value) =>
    '${value.hour % 12 == 0 ? 12 : value.hour % 12}:${value.minute.toString().padLeft(2, '0')} ${value.hour < 12 ? 'AM' : 'PM'}';
