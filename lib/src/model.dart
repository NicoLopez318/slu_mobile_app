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
  static Future<Attachment?> pick({
    bool photo = false,
    bool imagesOnly = false,
    List<String> watermark = const [],
  }) async {
    if (kIsWeb || !Platform.isAndroid) {
      throw PlatformException(
        code: 'ANDROID',
        message: 'Camera and file uploads are available on Android.',
      );
    }
    final result = await _channel.invokeMapMethod<String, dynamic>(
      photo ? 'capturePhoto' : 'pickDocument',
      {'imagesOnly': imagesOnly, 'watermark': watermark},
    );
    if (result == null) return null;
    return Attachment(
      name: result['name'] as String,
      path: result['path'] as String,
    );
  }
}

class Member {
  Member(
    this.name,
    this.role, {
    this.id = 0,
    this.moderator = false,
    this.canChangeModerator = false,
    this.canRemove = false,
    this.avatar,
  });
  final int id;
  final String name, role;
  final String? avatar;
  final bool canRemove;
  final bool canChangeModerator;
  bool moderator;
  bool updating = false;
}

const referencePostCopy =
    "lorem ipsum dolor sit amet consectetur adipiscing elit id quibusdam facilis sunt minim deserunt culpa illum quod fuga distinctio laboris eiusmod dolor dolor omnis aliqua quidem non tempor vel facilis excepturi assumenda facilis ut cupiditate consectetur est officia vero facilis aliqua corrupti expedita excepteur fuga tempor duis adipiscing deserunt est";

class Post {
  Post(
    this.author,
    this.text, {
    this.organization = false,
    this.canInteract = true,
    this.authorAvatar,
    this.image,
    this.imageUrl,
    this.remoteId,
    this.kudos = 0,
    this.liked = false,
    this.artwork,
    this.title,
    this.createdAt,
    this.commentCount = 0,
    List<String> comments = const [],
  }) : comments = List.of(comments);
  final String author, text;
  final String? authorAvatar;
  final bool organization;
  final bool canInteract;
  final Attachment? image;
  final String? imageUrl;
  final int? remoteId;
  final String? artwork;
  final String? title;
  final DateTime? createdAt;
  final int commentCount;
  int kudos;
  bool liked;
  bool updating = false;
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
  bool remote = false;
  bool registering = false;
  Attachment? timeInPhoto, timeOutPhoto;
  DateTime? timeIn, timeOut;
  bool hasTimeInPhoto = false, hasTimeOutPhoto = false;
  String reflection = '';
  bool submitted = false;
  String? attendanceStatus;

  void applyAttendance(Map<String, dynamic> attendance) {
    registered = true;
    timeIn = DateTime.tryParse(attendance['time_in']?.toString() ?? '')
        ?.toLocal();
    timeOut = DateTime.tryParse(attendance['time_out']?.toString() ?? '')
        ?.toLocal();
    hasTimeInPhoto = attendance['has_time_in_photo'] == true;
    hasTimeOutPhoto = attendance['has_time_out_photo'] == true;
    reflection = attendance['reflection']?.toString() ?? '';
    attendanceStatus = attendance['status']?.toString();
    submitted =
        reflection.isNotEmpty &&
        attendanceStatus != 'needs_revision' &&
        attendanceStatus != 'declined';
  }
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

const proposalDocumentKeys = {
  'pre:Letter of Intent': 'pre_intent',
  'pre:Program Matrix': 'pre_matrix',
  'pre:Evaluation Form': 'pre_evaluation',
  'pre:Budget Proposal': 'pre_budget',
  'pre:Consent Form/Waiver': 'pre_consent',
  'pre:CMO No. 63': 'pre_cmo',
  'pre:Resolution': 'pre_resolution',
  'post:Activity Documentation': 'post_documentation',
  'post:Narrative Report': 'post_narrative',
  'post:Evaluation Report': 'post_evaluation',
  'post:Attendance Sheet': 'post_attendance',
  'post:Consent Form/Waiver': 'post_consent',
  'post:CMO No. 63': 'post_cmo',
  'post:Financial Report': 'post_financial',
};

class Proposal {
  Proposal({
    this.id,
    this.title = '',
    this.description = '',
    this.venue = '',
    this.participants = '',
    this.date,
    this.startsAt,
    this.endsAt,
    this.offCampus = false,
    this.status = 'Draft',
    this.submitter = '',
    this.adminFeedback,
    this.canEdit = true,
  });
  int? id;
  String title, description, venue, participants, status, submitter;
  String? adminFeedback;
  DateTime? date;
  DateTime? startsAt, endsAt;
  bool offCampus;
  bool canEdit;
  final Map<String, Attachment> attachments = {};
  final Map<String, List<String>> existingAttachments = {};
  final Set<String> deferred = {};
  final List<Attachment> supportingFiles = [];
  bool get awaitingRequirements =>
      deferred.isNotEmpty && (status == 'Under review' || status == 'Pending');
  void setDocument(String key, Attachment? file) {
    if (file == null) {
      attachments.remove(key);
    } else {
      attachments[key] = file;
      deferred.remove(key);
    }
  }

  static Map<String, String> get requiredDocuments => {
    for (final name in preDocuments)
      if (name != 'Budget Proposal') 'pre:$name': 'Pre: $name',
    for (final name in postDocuments) 'post:$name': 'Post: $name',
  };

  bool hasDocument(String key) =>
      attachments.containsKey(key) ||
      (existingAttachments[key]?.isNotEmpty ?? false);
  List<String> get unresolvedDocuments => [
    for (final entry in requiredDocuments.entries)
      if (!hasDocument(entry.key) && !deferred.contains(entry.key)) entry.value,
  ];
  List<String> get missingDocuments => [
    for (final entry in requiredDocuments.entries)
      if (!hasDocument(entry.key)) entry.value,
  ];

  Proposal copy() =>
      Proposal(
          id: id,
          title: title,
          description: description,
          venue: venue,
          participants: participants,
          date: date,
          startsAt: startsAt,
          endsAt: endsAt,
          offCampus: offCampus,
          status: status,
          submitter: submitter,
          adminFeedback: adminFeedback,
          canEdit: canEdit,
        )
        ..attachments.addAll(attachments)
        ..existingAttachments.addAll(existingAttachments)
        ..deferred.addAll(deferred)
        ..supportingFiles.addAll(supportingFiles);

  factory Proposal.fromMobile(MobileProposal value) {
    final proposal = Proposal(
      id: value.id,
      title: value.title,
      description: value.description,
      venue: value.venue,
      participants: value.participants,
      date: value.date ?? value.startsAt,
      startsAt: value.startsAt,
      endsAt: value.endsAt,
      offCampus: value.offCampus,
      status: sluReviewStatus(value.status),
      submitter: value.submitter,
      adminFeedback: value.remarks,
      canEdit: value.canEdit,
    );
    for (final entry in proposalDocumentKeys.entries) {
      if (value.documents[entry.value] case final files?) {
        proposal.existingAttachments[entry.key] = files;
      }
      if (value.deferred.contains(entry.value))
        proposal.deferred.add(entry.key);
    }
    proposal.existingAttachments['supporting'] = [
      for (final entry in value.documents.entries)
        if (entry.key == 'supporting' || entry.key.startsWith('supporting_'))
          ...entry.value,
    ];
    return proposal;
  }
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
    this.id,
    this.pendingEvidence = false,
    this.remarks,
    this.imageUrl,
    this.existingFiles = const [],
  });
  final int? id;
  final String title, description, venue, award, author;
  final DateTime date;
  final DateTime submitted = DateTime.now();
  final Attachment? document;
  final String? artwork;
  final String? remarks, imageUrl;
  final bool pendingEvidence;
  final List<String> existingFiles;
  String status;
  late final Post socialPost = Post(
    author,
    description,
    title: id == null ? null : title,
    createdAt: date,
    artwork: artwork,
    imageUrl: imageUrl,
  );

  factory Achievement.fromMobile(
    MobileAchievement value,
    String fallbackAuthor,
  ) => Achievement(
    value.title,
    value.description,
    value.venue,
    value.award,
    value.date ?? DateTime.now(),
    id: value.id,
    status: value.status,
    pendingEvidence: value.deferred.contains('evidence'),
    author: value.author ?? fallbackAuthor,
    remarks: value.remarks,
    imageUrl: value.image,
    existingFiles: [
      for (final entry in value.documents.entries)
        if (entry.key == 'evidence' || entry.key.startsWith('evidence_'))
          ...mobileDocumentNames(entry.value),
    ],
  );
}

class OrganizationProfile {
  OrganizationProfile(Map<String, dynamic> data)
    : name = data['name']?.toString() ?? '',
      description = data['description']?.toString() ?? '',
      biography = data['biography']?.toString() ?? '',
      logo = data['logo']?.toString(),
      banner = data['banner']?.toString(),
      canManage = data['can_manage'] == true,
      canPropose = data['can_propose'] == true,
      achievements = [
        for (final record
            in (data['achievements'] as List? ?? const [])
                .whereType<Map<String, dynamic>>())
          Achievement.fromMobile(MobileAchievement.fromJson(record), ''),
      ];

  final String name, description, biography;
  final String? logo, banner;
  final bool canManage, canPropose;
  final List<Achievement> achievements;
}

class AppState extends ChangeNotifier {
  String name = '';
  String previewRole = 'President';
  bool get president =>
      organizationProfile?.canManage ?? (previewRole == 'President');
  bool get canPropose =>
      organizationProfile?.canPropose ??
      (previewRole == 'Moderator' ||
          (president && members.isNotEmpty && members.first.moderator));
  List<Member> members = [];
  List<Post> posts = [];
  String? postsError;
  List<Event> events = [];
  List<Proposal> proposals = [];
  List<Achievement> achievements = [];
  List<bool> notifications = [];

  /// Data fetched from the backend API.
  UserProfile? profile;
  OrganizationProfile? organizationProfile;
  List<MobileEvent> remoteEvents = const [];
  List<MobileOrganization> remoteOrganizations = const [];
  List<LeaderboardEntry> remoteLeaderboard = const [];
  List<MobilePost> remotePosts = const [];
  List<MobileMember> remoteMembers = const [];
  List<MobileProposal> remoteProposals = const [];
  Proposal? remoteDraft;
  List<MobileAnnouncement> remoteAnnouncements = const [];
  String? announcementsError;
  List<MobileAchievement> remoteAchievements = const [];
  bool loaded = false;
  bool _disposed = false;
  String? loadError;

  Future<void> load() async {
    if (loaded) return;
    final profileResult = await api.profile();
    if (!profileResult.ok) {
      loadError = profileResult.error ?? 'Unable to load profile.';
      loaded = true;
      update();
      return;
    }
    profile = profileResult;
    name = profileResult.name ?? name;
    previewRole = profileResult.role ?? previewRole;
    final hasOrganization = profileResult.organization?.isNotEmpty == true;
    final eventsFuture = api.events();
    final organizationsFuture = api.organizations();
    final leaderboardFuture = api.leaderboard();
    final announcementsFuture = api.announcements();
    final achievementsFuture = api.achievements();
    final membersFuture = hasOrganization ? api.members() : null;
    final proposalsFuture = hasOrganization ? api.proposals() : null;
    if (hasOrganization) {
      await Future.wait([refreshOrganization(), refreshPosts()]);
    }

    final eventsResult = await eventsFuture;
    if (eventsResult.ok) {
      remoteEvents = eventsResult.events ?? const [];
      events = remoteEvents.map((e) {
        final date = e.startsAt?.toLocal();
        final time = date != null ? clockLabel(date) : 'Time to be announced';
        final event = Event(
          id: int.tryParse(e.id.toString()) ?? 0,
          title: e.title,
          date: date ?? DateTime.now(),
          time: time,
          venue: e.venue,
          points: e.points,
          description: e.description,
        )..remote = true;
        if (e.attendance case final attendance?)
          event.applyAttendance(attendance);
        return event;
      }).toList();
    }

    final orgsResult = await organizationsFuture;
    if (orgsResult.ok) {
      remoteOrganizations = orgsResult.organizations ?? const [];
    }

    final lbResult = await leaderboardFuture;
    if (lbResult.ok) {
      remoteLeaderboard = lbResult.leaders ?? const [];
    }

    final membersResult = await membersFuture;
    if (membersResult?.ok == true) {
      _applyMembers(membersResult!.members ?? const []);
    }

    final proposalsResult = await proposalsFuture;
    if (proposalsResult?.ok == true) {
      _applyProposals(proposalsResult!);
    }

    final announcementsResult = await announcementsFuture;
    announcementsError = announcementsResult.error;
    if (announcementsResult.ok) {
      remoteAnnouncements = announcementsResult.announcements ?? const [];
      notifications = List.filled(remoteAnnouncements.length, true);
    }

    final achievementsResult = await achievementsFuture;
    if (achievementsResult.ok) {
      remoteAchievements = achievementsResult.achievements ?? const [];
      achievements = remoteAchievements
          .map((a) => Achievement.fromMobile(a, name))
          .toList();
    }

    loaded = true;
    update();
  }

  Future<void> refreshOrganization() async {
    final result = await api.getMobileForm('organization');
    if (result.data['organization'] case final Map<String, dynamic> data) {
      organizationProfile = OrganizationProfile(data);
      update();
    }
  }

  Future<void> refreshPosts() async {
    final result = await api.posts();
    postsError = result.error;
    if (result.ok) {
      remotePosts = result.posts ?? const [];
      posts = [for (final post in remotePosts) _postFromMobile(post)];
    }
    update();
  }

  Post postFromMobile(MobilePost post) => _postFromMobile(post);

  Post _postFromMobile(MobilePost post) => Post(
    post.author,
    post.text,
    remoteId: post.id,
    organization: post.organization,
    canInteract: post.canInteract,
    authorAvatar: post.authorAvatar,
    imageUrl: post.image,
    kudos: post.kudos,
    liked: post.liked,
    commentCount: post.commentCount,
    comments: post.comments,
    createdAt: post.createdAt?.toLocal(),
  );

  void _applyMembers(List<MobileMember> values) {
    remoteMembers = values;
    members = values
        .map(
          (member) => Member(
            member.name,
            member.role,
            id: member.id,
            moderator: member.moderator,
            canChangeModerator: member.canChangeModerator,
            canRemove: member.canRemove,
            avatar: member.avatar,
          ),
        )
        .toList();
  }

  Future<void> refreshMembers() async {
    final result = await api.members();
    if (!result.ok) return;
    _applyMembers(result.members ?? const []);
    update();
  }

  void _applyProposals(ProposalList result) {
    remoteProposals = result.proposals ?? const [];
    remoteDraft = result.draft == null
        ? null
        : _proposalFromDraft(result.draft!);
    proposals = [
      if (remoteDraft case final draft?) draft,
      ...remoteProposals.map(Proposal.fromMobile),
    ];
  }

  Proposal _proposalFromDraft(Map<String, dynamic> value) {
    final details = value['details'] is Map
        ? Map<String, dynamic>.from(value['details'] as Map)
        : <String, dynamic>{};
    final files = value['documents'] is Map
        ? Map<String, dynamic>.from(value['documents'] as Map)
        : <String, dynamic>{};
    final startsAt = DateTime.tryParse(details['starts_at']?.toString() ?? '')
        ?.toLocal();
    final date =
        DateTime.tryParse(details['date']?.toString() ?? '')?.toLocal() ??
        startsAt;
    final proposal = Proposal(
      title: details['title']?.toString() ?? '',
      description: details['description']?.toString() ?? '',
      venue: details['venue']?.toString() ?? '',
      participants: details['capacity']?.toString() ?? '',
      date: date,
      startsAt: startsAt,
      endsAt: DateTime.tryParse(details['ends_at']?.toString() ?? '')
          ?.toLocal(),
      offCampus: [
        '1',
        'true',
      ].contains(details['off_campus']?.toString().toLowerCase()),
      status: 'Draft',
      submitter: name,
    );
    for (final entry in proposalDocumentKeys.entries) {
      final existing = files[entry.value];
      final names = mobileDocumentNames(existing);
      if (names.isNotEmpty) proposal.existingAttachments[entry.key] = names;
    }
    proposal.existingAttachments['supporting'] = [
      for (final entry in files.entries)
        if (entry.key == 'supporting' || entry.key.startsWith('supporting_'))
          ...mobileDocumentNames(entry.value),
    ];
    final deferred = details['deferred_documents'];
    if (deferred is List) {
      for (final key in deferred.whereType<String>()) {
        for (final entry in proposalDocumentKeys.entries) {
          if (entry.value == key) proposal.deferred.add(entry.key);
        }
      }
    }
    return proposal;
  }

  Future<void> refreshProposals() async {
    final result = await api.proposals();
    if (!result.ok) return;
    _applyProposals(result);
    update();
  }

  Future<String?> saveProposalDraft(
    Map<String, String> fields,
    List<(String, String)> files,
  ) async {
    final result = await api.submitMobileForm('proposal-draft', fields, files);
    if (result.error != null) return result.error;
    await refreshProposals();
    return null;
  }

  Future<String?> togglePostKudos(Post post) async {
    if (post.updating) return null;
    post.updating = true;
    update();
    try {
      if (post.remoteId == null) {
        post.liked = !post.liked;
        post.kudos += post.liked ? 1 : -1;
        return null;
      }
      final error = await api.togglePostKudos(post.remoteId!);
      if (error == null) await refreshPosts();
      return error;
    } finally {
      post.updating = false;
      update();
    }
  }

  Future<String?> commentOnPost(Post post, String body) async {
    if (post.remoteId == null) {
      post.comments.add(body);
      update();
      return null;
    }
    final error = await api.commentOnPost(post.remoteId!, body);
    if (error == null) await refreshPosts();
    return error;
  }

  Future<String?> setMemberModerator(Member member, bool moderator) async {
    if (member.id <= 0) return 'This member cannot be updated.';
    if (member.updating) return null;
    member.updating = true;
    update();
    try {
      final error = await api.setMemberModerator(member.id, moderator);
      if (error == null) await refreshMembers();
      return error;
    } finally {
      member.updating = false;
      update();
    }
  }

  Future<String?> removeMember(Member member) async {
    if (member.id <= 0) return 'This member cannot be removed.';
    if (member.updating) return null;
    member.updating = true;
    update();
    try {
      final error = await api.removeOrganizationMember(member.id);
      if (error == null) {
        await refreshMembers();
        await refreshOrganization();
      }
      return error;
    } finally {
      member.updating = false;
      update();
    }
  }

  void update() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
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
