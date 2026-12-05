import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'api.dart';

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
    this.comments = const [],
  });
  final String author, text;
  final bool organization;
  final Attachment? image;
  final String? artwork;
  final int commentCount;
  int kudos;
  bool liked = false;
  final List<String> comments;
}

class Event {
  Event({
    this.id = 0,
    required this.title,
    required this.date,
    required this.time,
    required this.venue,
    required this.points,
    required this.description,
    this.registered = false,
  });
  final int id;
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
    this.submitter = '',
    this.adminFeedback,
  });
  String title, description, venue, participants, status, submitter;
  String? adminFeedback;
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
    this.author = '',
  });
  final String title, description, venue, award, author;
  final DateTime date;
  final DateTime submitted = DateTime.now();
  final Attachment? document;
  final String? artwork;
  String status;
  late final Post socialPost = Post(
    author,
    description,
    artwork: artwork,
    kudos: 192,
    commentCount: 2,
  );
}

class AppState extends ChangeNotifier {
  String name = '';
  String previewRole = 'President';
  bool get president => previewRole == 'President';
  bool get canPropose =>
      previewRole == 'Moderator' ||
      (president && members.isNotEmpty && members.first.moderator);
  List<Member> members = [];
  List<Post> posts = [];
  List<Event> events = [];
  List<Proposal> proposals = [];
  List<Achievement> achievements = [];
  List<bool> notifications = [];

  /// Data fetched from the backend API.
  UserProfile? profile;
  List<MobileEvent> remoteEvents = const [];
  List<MobileOrganization> remoteOrganizations = const [];
  List<LeaderboardEntry> remoteLeaderboard = const [];
  List<MobilePost> remotePosts = const [];
  List<MobileMember> remoteMembers = const [];
  List<MobileProposal> remoteProposals = const [];
  List<MobileAnnouncement> remoteAnnouncements = const [];
  List<MobileAchievement> remoteAchievements = const [];
  bool loaded = false;
  String? loadError;

  Future<void> load() async {
    if (loaded) return;
    final profileResult = await api.profile();
    if (!profileResult.ok) {
      loadError = profileResult.error ?? 'Unable to load profile.';
      loaded = true;
      notifyListeners();
      return;
    }
    profile = profileResult;
    name = profileResult.name ?? name;
    previewRole = profileResult.role ?? previewRole;

    final eventsResult = await api.events();
    if (eventsResult.ok) {
      remoteEvents = eventsResult.events ?? const [];
      events = remoteEvents.map((e) {
        final date = e.startsAt;
        final time = date != null
            ? '${date.hour % 12 == 0 ? 12 : date.hour % 12}:${date.minute.toString().padLeft(2, '0')} ${date.hour < 12 ? 'AM' : 'PM'}'
            : '8:00 AM';
        return Event(
          id: int.tryParse(e.id.toString()) ?? 0,
          title: e.title,
          date: date ?? DateTime.now(),
          time: time,
          venue: e.venue,
          points: e.points,
          description: e.description,
        );
      }).toList();
    }

    final orgsResult = await api.organizations();
    if (orgsResult.ok) {
      remoteOrganizations = orgsResult.organizations ?? const [];
    }

    final lbResult = await api.leaderboard();
    if (lbResult.ok) {
      remoteLeaderboard = lbResult.leaders ?? const [];
    }

    final postsResult = await api.posts();
    if (postsResult.ok) {
      remotePosts = postsResult.posts ?? const [];
      posts = remotePosts.map((p) => Post(
        p.author,
        p.text,
        organization: p.organization,
        image: p.image != null ? Attachment(name: 'post-${p.id}', path: p.image!) : null,
        kudos: p.kudos,
        commentCount: p.commentCount,
        artwork: p.createdAt != null ? 'post-${p.id}' : null,
        comments: p.comments,
      )).toList();
    }

    final membersResult = await api.members();
    if (membersResult.ok) {
      remoteMembers = membersResult.members ?? const [];
      members = remoteMembers.map((m) => Member(m.name, m.role, moderator: m.moderator)).toList();
    }

    final proposalsResult = await api.proposals();
    if (proposalsResult.ok) {
      remoteProposals = proposalsResult.proposals ?? const [];
      proposals = remoteProposals.map((p) => Proposal(
        title: p.title,
        description: p.description,
        venue: p.venue,
        participants: p.participants,
        date: p.date,
        status: p.status,
        submitter: p.submitter,
      )).toList();
    }

    final announcementsResult = await api.announcements();
    if (announcementsResult.ok) {
      remoteAnnouncements = announcementsResult.announcements ?? const [];
      notifications = List.filled(remoteAnnouncements.length, true);
    }

    final achievementsResult = await api.achievements();
    if (achievementsResult.ok) {
      remoteAchievements = achievementsResult.achievements ?? const [];
      achievements = remoteAchievements.map((a) => Achievement(
        a.title,
        a.description,
        a.venue,
        a.award,
        a.date ?? DateTime.now(),
        status: a.status,
        artwork: a.status == 'Approved' ? 'achievement-${a.id}' : null,
        author: profile?.name ?? name,
      )).toList();
    }

    loaded = true;
    notifyListeners();
  }

  void update() => notifyListeners();
}

String dateLabel(DateTime value) =>
    '${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][value.month - 1]} ${value.day}, ${value.year}';
String clockLabel(DateTime value) =>
    '${value.hour % 12 == 0 ? 12 : value.hour % 12}:${value.minute.toString().padLeft(2, '0')} ${value.hour < 12 ? 'AM' : 'PM'}';

int levelFromXp(int xp) {
  if (xp >= 4000) return 4;
  if (xp >= 2500) return 3;
  if (xp >= 1000) return 2;
  return 1;
}
