import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'model.dart';
import 'api.dart';
import 'leadership.dart';
import 'proposals.dart';
import 'style.dart';

class OrganizationPage extends StatefulWidget {
  const OrganizationPage({super.key, required this.state});
  final AppState state;
  @override
  State<OrganizationPage> createState() => _OrganizationPageState();
}

class _OrganizationPageState extends State<OrganizationPage> {
  bool members = false;
  bool browsingOrganizations = false;
  bool browsePostsLoading = false;
  MobileOrganization? selectedBrowseOrganization;
  List<Post> browsePosts = const [];
  String? browsePostsError;
  @override
  Widget build(BuildContext context) {
    final profile = widget.state.profile;
    final organization = widget.state.organizationProfile;
    if (profile != null && (profile.organization?.isEmpty ?? true)) {
      return _organizationBrowser(context, profile);
    }
    if (browsingOrganizations) {
      return _organizationBrowser(context, profile);
    }
    final name = organization?.name ?? profile?.organization ?? '';
    final description =
        organization?.description ?? profile?.organizationDescription ?? '';
    return ListView(
      padding: const EdgeInsets.only(top: 5, bottom: 30),
      children: [
        AppCard(
          padding: const EdgeInsets.fromLTRB(5, 15, 5, 18),
          child: Column(
            children: [
              if (organization?.banner case final String banner
                  when banner.isNotEmpty)
                Image.network(
                  Uri.parse(apiBaseUrl).resolve(banner).toString(),
                  width: double.infinity,
                  height: 142,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const _OrganizationBanner(),
                )
              else
                const _OrganizationBanner(),
              const SizedBox(height: 10),
              if (organization?.logo case final String logo
                  when logo.isNotEmpty)
                ClipOval(
                  child: Image.network(
                    Uri.parse(apiBaseUrl).resolve(logo).toString(),
                    width: 66,
                    height: 66,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        Avatar(name: name, organization: true, size: 66),
                  ),
                )
              else
                Avatar(name: name, organization: true, size: 66),
              const SizedBox(height: 16),
              Text(
                name,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${widget.state.members.length} members',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  color: Color(0xFFAAB2C4),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                description,
                style: TextStyle(
                  fontFamily: 'Roboto',
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
              if (organization?.biography case final String biography
                  when biography.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(biography, style: const TextStyle(color: muted)),
              ],
              if (organization?.canManage == true)
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton(
                    onPressed: () => _editOrganizationDetails(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: purple,
                      side: BorderSide(color: purple),
                    ),
                    child: const Text(
                      'Edit Profile',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        _organizationAnnouncements(context),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => setState(() => browsingOrganizations = true),
              icon: const Icon(Icons.explore_outlined, size: 18),
              label: const Text('Browse organizations'),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _OrganizationTab(
                      label: 'Posts',
                      selected: !members,
                      onTap: () => setState(() => members = false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _OrganizationTab(
                      label: 'Members',
                      selected: members,
                      onTap: () => setState(() => members = true),
                    ),
                  ),
                ],
              ),
              if (!members && name.isNotEmpty) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: () => composePost(context, widget.state),
                    icon: const Icon(Icons.add, size: 20),
                    label: const Text('Post'),
                    style: FilledButton.styleFrom(
                      backgroundColor: purple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const Divider(height: 1, color: border),
        if (members) ...[
          const SizedBox(height: 20),
          for (final member in widget.state.members)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                vertical: 14,
                horizontal: 25,
              ),
              leading: Avatar(
                name: member.name,
                imageUrl: member.avatar,
                size: 40,
              ),
              title: Text(
                member.name,
                style: const TextStyle(fontFamily: 'Roboto', fontSize: 14),
              ),
              subtitle: Text(
                member.role,
                style: const TextStyle(
                  fontFamily: 'Roboto',
                  color: muted,
                  fontSize: 12,
                ),
              ),
              trailing: IconButton(
                tooltip: 'View member',
                icon: const Icon(
                  Icons.visibility_outlined,
                  color: muted,
                  size: 24,
                ),
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (dialog) => AlertDialog(
                    title: Text(member.name),
                    content: Text(
                      '${member.role}\n${widget.state.profile?.organization ?? ''}${member.moderator ? '\nModerator' : ''}',
                    ),
                    actions: [
                      if (widget.state.president)
                        TextButton(
                          onPressed: () {
                            Navigator.pop(dialog);
                            manageMembers(context, widget.state);
                          },
                          child: const Text('Manage members'),
                        ),
                      TextButton(
                        onPressed: () => Navigator.pop(dialog),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ] else ...[
          const SizedBox(height: 14),
          if ((organization?.achievements ?? const <Achievement>[]).isNotEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(10, 0, 12, 10),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Member achievements',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          for (final achievement
              in organization?.achievements ?? const <Achievement>[])
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 12, 10),
              child: PostCard(
                post: achievement.socialPost,
                state: widget.state,
              ),
            ),
          const Padding(
            padding: EdgeInsets.fromLTRB(10, 0, 12, 10),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Organization posts',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          if (widget.state.postsError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 12, 10),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.state.postsError!,
                      style: const TextStyle(color: muted),
                    ),
                    TextButton.icon(
                      onPressed: widget.state.refreshPosts,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            )
          else if (widget.state.posts.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(10, 0, 12, 10),
              child: AppCard(
                child: Text(
                  'No organization posts yet.',
                  style: TextStyle(color: muted),
                ),
              ),
            )
          else
            for (final post in widget.state.posts)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 12, 10),
                child: PostCard(post: post, state: widget.state),
              ),
        ],
      ],
    );
  }

  Widget _organizationAnnouncements(BuildContext context) {
    final announcements = widget.state.remoteAnnouncements
        .where((item) => item.unit == 'leadership' || item.unit == 'all')
        .toList();
    final error = widget.state.announcementsError;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: AppCard(
        padding: const EdgeInsets.all(16),
        radius: 18,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.campaign_outlined, color: purple, size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Organization Announcements',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (error != null)
              Text(error, style: const TextStyle(color: muted, fontSize: 12))
            else if (announcements.isEmpty)
              const Text(
                'There are no current organization announcements.',
                style: TextStyle(color: muted, fontSize: 12),
              )
            else
              for (var index = 0; index < announcements.length; index++) ...[
                if (index > 0) const Divider(height: 20, color: border),
                Text(
                  announcements[index].title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (announcements[index].publishedAt case final publishedAt?)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      MaterialLocalizations.of(context)
                          .formatMediumDate(publishedAt.toLocal()),
                      style: const TextStyle(color: muted, fontSize: 10),
                    ),
                  ),
                if (announcements[index].body.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      announcements[index].body,
                      style: const TextStyle(
                        color: Color(0xFFD6DCEA),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
              ],
          ],
        ),
      ),
    );
  }

  Widget _organizationBrowser(BuildContext context, UserProfile? profile) {
    final selected = selectedBrowseOrganization;
    final organizations = widget.state.remoteOrganizations;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 30),
      children: [
        Row(
          children: [
            if (selected != null)
              TextButton.icon(
                onPressed: () =>
                    setState(() => selectedBrowseOrganization = null),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Organizations'),
              )
            else if (profile?.organization?.isNotEmpty == true)
              TextButton.icon(
                onPressed: () => setState(() {
                  browsingOrganizations = false;
                  selectedBrowseOrganization = null;
                }),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('My organization'),
              ),
            Expanded(
              child: Text(
                selected?.name ?? 'Organizations',
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (selected case final organization?) ...[
          AppCard(
            padding: const EdgeInsets.all(16),
            radius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  organization.description ?? 'Student organization',
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
                const SizedBox(height: 5),
                Text(
                  '${organization.memberCount} members',
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (browsePostsLoading)
            const Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (browsePostsError != null)
            AppCard(
              child: Column(
                children: [
                  Text(
                    browsePostsError!,
                    style: const TextStyle(color: muted),
                    textAlign: TextAlign.center,
                  ),
                  TextButton.icon(
                    onPressed: () => _openOrganizationPosts(organization),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            )
          else if (browsePosts.isEmpty)
            const AppCard(
              child: Text(
                'This organization has not shared any posts yet.',
                style: TextStyle(color: muted),
              ),
            )
          else
            for (final post in browsePosts)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PostCard(post: post, state: widget.state),
              ),
        ] else ...[
          AppCard(
            padding: const EdgeInsets.all(16),
            radius: 18,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Browse organization posts',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Choose an organization to see its public posts and updates.',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
                if (profile?.organization?.isEmpty ?? true) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.groups_outlined),
                      label: const Text('Apply Leadership'),
                      onPressed: profile == null
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    LeadershipPage(profile: profile),
                              ),
                            ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (organizations.isEmpty)
            const AppCard(
              child: Text(
                'No organizations are currently published.',
                style: TextStyle(color: muted),
              ),
            )
          else
            for (final organization in organizations)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  padding: const EdgeInsets.all(15),
                  radius: 18,
                  child: Row(
                    children: [
                      Avatar(
                        name: organization.name,
                        organization: true,
                        size: 44,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              organization.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (organization.description?.isNotEmpty == true)
                              Padding(
                                padding: const EdgeInsets.only(top: 3),
                                child: Text(
                                  organization.description!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            Text(
                              '${organization.memberCount} members',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _openOrganizationPosts(organization),
                        icon: const Icon(Icons.arrow_forward, size: 16),
                        label: const Text('View posts'),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ],
    );
  }

  Future<void> _openOrganizationPosts(MobileOrganization organization) async {
    setState(() {
      selectedBrowseOrganization = organization;
      browsePostsLoading = true;
      browsePostsError = null;
      browsePosts = const [];
    });
    final result = await api.posts(organizationId: organization.id);
    if (!mounted) return;
    setState(() {
      browsePostsLoading = false;
      browsePostsError = result.error;
      browsePosts = result.ok
          ? (result.posts ?? const <MobilePost>[])
                .map(widget.state.postFromMobile)
                .toList()
          : const [];
    });
  }

  Future<void> _editOrganizationDetails(BuildContext context) async {
    final state = widget.state;
    final profile = state.organizationProfile;
    if (profile?.canManage != true) return;
    final descriptionCtrl = TextEditingController(text: profile!.description);
    final biographyCtrl = TextEditingController(text: profile.biography);
    Attachment? image;
    Attachment? banner;
    bool busy = false;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, refresh) => AlertDialog(
          title: const Text('Edit Organization Profile'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 340,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: descriptionCtrl,
                    maxLines: 3,
                    maxLength: 1000,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: biographyCtrl,
                    maxLines: 3,
                    maxLength: 2000,
                    decoration: const InputDecoration(
                      labelText: 'Biography',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  UploadButton(
                    label: 'Choose logo',
                    value: image,
                    imagesOnly: true,
                    showHint: false,
                    onChanged: (file) => refresh(() => image = file),
                  ),
                  const SizedBox(height: 8),
                  UploadButton(
                    label: 'Choose banner',
                    value: banner,
                    imagesOnly: true,
                    showHint: false,
                    onChanged: (file) => refresh(() => banner = file),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      refresh(() => busy = true);
                      final error = await api.updateOrganization(
                        description: descriptionCtrl.text.trim(),
                        biography: biographyCtrl.text.trim(),
                        imagePath: image?.path,
                        bannerPath: banner?.path,
                      );
                      if (!dialogContext.mounted) return;
                      refresh(() => busy = false);
                      if (error == null) {
                        Navigator.pop(dialogContext, true);
                      } else {
                        notice(dialogContext, 'Unable to save: $error');
                      }
                    },
              child: Text(busy ? 'Saving…' : 'Save'),
            ),
          ],
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 250));
    descriptionCtrl.dispose();
    biographyCtrl.dispose();
    if (saved == true) {
      await state.refreshOrganization();
      if (context.mounted) notice(context, 'Organization profile saved.');
    }
  }
}

class _OrganizationBanner extends StatelessWidget {
  const _OrganizationBanner();

  @override
  Widget build(BuildContext context) => const UiArt(
    'organization-banner',
    width: double.infinity,
    height: 142,
    fit: BoxFit.cover,
  );
}

Future<void> composePost(BuildContext context, AppState state) async {
  final text = TextEditingController();
  Attachment? image;
  var busy = false;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => StatefulBuilder(
      builder: (sheet, refresh) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            22,
            0,
            22,
            MediaQuery.viewInsetsOf(sheet).bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Create organization post',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: text,
                minLines: 5,
                maxLines: 8,
                maxLength: 2000,
                decoration: const InputDecoration(
                  labelText: 'Post *',
                  hintText: 'Share an achievement or update with your organization...',
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: busy
                    ? null
                    : () async {
                        refresh(() => busy = true);
                        try {
                          final file = await DeviceMedia.pick(imagesOnly: true);
                          if (!sheet.mounted || file == null) return;
                          refresh(() => image = file);
                        } on PlatformException catch (e) {
                          if (sheet.mounted) {
                            notice(sheet, e.message ?? 'Unable to open files.');
                          }
                        } finally {
                          if (sheet.mounted) refresh(() => busy = false);
                        }
                      },
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(image?.name ?? 'Attach photo'),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        if (text.text.trim().isEmpty) {
                          notice(sheet, 'Write something before posting.');
                          return;
                        }
                        refresh(() => busy = true);
                        final error = await api.createPost(
                          body: text.text.trim(),
                          imagePath: image?.path,
                        );
                        if (!sheet.mounted) return;
                        if (error != null) {
                          refresh(() => busy = false);
                          notice(sheet, 'Unable to create post: $error');
                          return;
                        }
                        Navigator.pop(sheet);
                        await state.refreshPosts();
                      },
                child: const Text('Post'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 300));
  text.dispose();
}

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.state,
    this.profile = false,
  });
  final Post post;
  final bool profile;
  final AppState state;
  @override
  Widget build(BuildContext context) {
    final photo = post.imageUrl?.isNotEmpty == true
        ? Image.network(
            Uri.parse(apiBaseUrl).resolve(post.imageUrl!).toString(),
            width: double.infinity,
            height: profile ? 181 : 105,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          )
        : post.image != null
        ? Image.file(
            File(post.image!.path),
            width: double.infinity,
            height: profile ? 181 : 105,
            fit: BoxFit.cover,
          )
        : post.artwork == null
        ? null
        : UiArt(
            post.artwork!,
            width: double.infinity,
            height: profile
                ? 181
                : post.artwork == 'organization-post-two'
                ? 90
                : 101,
            fit: BoxFit.cover,
          );
    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: profile ? 16 : 20,
        vertical: 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(
                name: post.author,
                imageUrl: post.authorAvatar,
                organization: post.organization,
                size: 40,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.author,
                      style: const TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (post.createdAt case final date?)
                      Text(
                        dateLabel(date),
                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (profile && photo != null)
            ClipRRect(borderRadius: BorderRadius.circular(16), child: photo),
          if (profile && photo != null) const SizedBox(height: 12),
          if (post.title case final String title) ...[
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
          ],
          Text(
            post.text,
            style: TextStyle(
              fontFamily: 'Roboto',
              height: profile ? 1.45 : 1.65,
              fontSize: 14,
              color: const Color(0xFFD1D1D8),
            ),
          ),
          if (!profile && photo != null) ...[
            const SizedBox(height: 14),
            Center(child: SizedBox(width: 315, child: photo)),
          ],
          const SizedBox(height: 20),
          if (post.canInteract)
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                TextButton.icon(
                  onPressed: post.updating
                      ? null
                      : () async {
                          final error = await state.togglePostKudos(post);
                          if (error != null && context.mounted) {
                            notice(context, 'Unable to update kudos: $error');
                          }
                        },
                  style: TextButton.styleFrom(
                    foregroundColor: post.liked ? orange : muted,
                    backgroundColor: const Color(0xFF10172F),
                    minimumSize: const Size(48, 48),
                  ),
                  icon: Icon(
                    post.liked ? Icons.favorite : Icons.favorite_border,
                    size: 22,
                  ),
                  label: Text('Kudos ${post.kudos}'),
                ),
                TextButton.icon(
                  onPressed: () => _comments(context),
                  style: TextButton.styleFrom(
                    foregroundColor: muted,
                    backgroundColor: const Color(0xFF10172F),
                    minimumSize: const Size(48, 48),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline, size: 22),
                  label: const Text('Comment'),
                ),
              ],
            ),
          const SizedBox(height: 8),
          Text(
            '${post.commentCount > post.comments.length ? post.commentCount : post.comments.length} comments',
            style: const TextStyle(fontSize: 12, color: muted),
          ),
        ],
      ),
    );
  }

  Future<void> _comments(BuildContext context) async {
    final text = TextEditingController();
    var busy = false;
    List<String> visibleComments() {
      for (final current in state.posts) {
        if (current.remoteId == post.remoteId && post.remoteId != null) {
          return current.comments;
        }
      }
      return post.comments;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, refresh) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              0,
              22,
              MediaQuery.viewInsetsOf(sheet).bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Comments',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: visibleComments().isEmpty
                        ? [
                            const Padding(
                              padding: EdgeInsets.all(14),
                              child: Text(
                                'Be the first to comment.',
                                style: TextStyle(color: muted),
                              ),
                            ),
                          ]
                        : [
                            for (final comment in visibleComments())
                              ListTile(
                                leading: const Icon(Icons.chat_bubble_outline),
                                title: Text(comment),
                              ),
                          ],
                  ),
                ),
                TextField(
                  controller: text,
                  onChanged: (_) => refresh(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Comment *',
                    hintText: 'Write a comment...',
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: busy || text.text.trim().isEmpty
                      ? null
                      : () async {
                          refresh(() => busy = true);
                          final error = await state.commentOnPost(
                            post,
                            text.text.trim(),
                          );
                          if (!sheet.mounted) return;
                          refresh(() => busy = false);
                          if (error != null) {
                            notice(sheet, 'Unable to add comment: $error');
                          } else {
                            text.clear();
                            refresh(() {});
                          }
                        },
                  child: Text(busy ? 'Sending…' : 'Send comment'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    text.dispose();
  }
}

void manageMembers(BuildContext context, AppState state) {
  if (!state.president) {
    notice(context, 'Only the president can manage members and moderators.');
    return;
  }
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => ListenableBuilder(
      listenable: state,
      builder: (_, _) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(sheet).height * .75,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Members & moderators',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Assigned moderators can propose activities. Membership is assigned through the management system.',
                  style: TextStyle(color: muted, height: 1.5),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView(
                    children: [
                      for (final member in state.members)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Avatar(
                            name: member.name,
                            imageUrl: member.avatar,
                            size: 36,
                          ),
                          title: Text(
                            member.name,
                            style: const TextStyle(fontSize: 13),
                          ),
                          subtitle: Text(
                            member.role,
                            style: const TextStyle(fontSize: 12, color: muted),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch(
                                value: member.moderator,
                                activeThumbColor: orange,
                                onChanged:
                                    member.updating ||
                                        !member.canChangeModerator
                                    ? null
                                    : (value) async {
                                        final error = await state
                                            .setMemberModerator(member, value);
                                        if (error != null && sheet.mounted) {
                                          notice(
                                            sheet,
                                            'Unable to update moderator: $error',
                                          );
                                        }
                                      },
                              ),
                              if (member.canRemove)
                                IconButton(
                                  tooltip: 'Remove member',
                                  icon: const Icon(
                                    Icons.person_remove_outlined,
                                    size: 19,
                                  ),
                                  onPressed: member.updating
                                      ? null
                                      : () async {
                                          final remove = await showDialog<bool>(
                                            context: sheet,
                                            builder: (dialog) => AlertDialog(
                                              title: const Text(
                                                'Remove member?',
                                              ),
                                              content: Text(
                                                'Remove ${member.name} from this organization?',
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        dialog,
                                                        false,
                                                      ),
                                                  child: const Text('Cancel'),
                                                ),
                                                FilledButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        dialog,
                                                        true,
                                                      ),
                                                  child: const Text('Remove'),
                                                ),
                                              ],
                                            ),
                                          );
                                          if (remove == true && sheet.mounted) {
                                            final error = await state
                                                .removeMember(member);
                                            if (error != null &&
                                                sheet.mounted) {
                                              notice(
                                                sheet,
                                                'Unable to remove member: $error',
                                              );
                                            }
                                          }
                                        },
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(sheet),
                  child: const Text('Done'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _OrganizationTab extends StatelessWidget {
  const _OrganizationTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: selected ? orange : muted,
        backgroundColor: selected
            ? orange.withValues(alpha: .12)
            : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    ),
  );
}
