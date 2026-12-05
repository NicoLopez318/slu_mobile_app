import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'model.dart';
import 'api.dart';
import 'style.dart';

class OrganizationPage extends StatefulWidget {
  const OrganizationPage({super.key, required this.state});
  final AppState state;
  @override
  State<OrganizationPage> createState() => _OrganizationPageState();
}

class _OrganizationPageState extends State<OrganizationPage> {
  bool members = false;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.only(top: 5, bottom: 30),
    children: [
      AppCard(
        padding: const EdgeInsets.fromLTRB(5, 15, 5, 18),
        child: Column(
          children: [
            const UiArt(
              'organization-banner',
              width: double.infinity,
              height: 142,
              fit: BoxFit.cover,
            ),
            const SizedBox(height: 10),
            Avatar(name: widget.state.profile?.organization ?? '', organization: true, size: 66),
            const SizedBox(height: 16),
            Text(
              widget.state.profile?.organization ?? '',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '${widget.state.remoteOrganizations.isNotEmpty ? widget.state.remoteOrganizations.first.memberCount : 0} members   ·   Level ${levelFromXp(widget.state.profile?.xp ?? 0)}   ·   ${widget.state.profile?.xp ?? 0} pts',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Roboto',
                color: Color(0xFFAAB2C4),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              widget.state.profile?.organizationDescription != null && widget.state.profile!.organizationDescription!.isNotEmpty
                  ? widget.state.profile!.organizationDescription!
                  : '',
              style: TextStyle(
                fontFamily: 'Roboto',
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
            if (widget.state.profile?.organization != null &&
                widget.state.profile!.organization!.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton(
                  onPressed: () => _editOrganizationDetails(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: purple,
                    side: BorderSide(color: purple),
                  ),
                  child: const Text('Edit Details',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ),
          ],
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
                    label: 'Achievements',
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
            if (!members) ...[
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
            leading: Avatar(name: member.name, size: 40),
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
        for (final post in widget.state.posts)
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 12, 10),
            child: PostCard(post: post, state: widget.state),
          ),
      ],
    ],
  );
  Future<void> _editOrganizationDetails(BuildContext context) async {
    final profile = widget.state.profile;
    if (profile == null || profile.organization == null) return;
    final descriptionCtrl = TextEditingController(text: profile.organizationDescription ?? '');
    final biographyCtrl = TextEditingController();
    Attachment? image;
    Attachment? banner;
    bool busy = false;
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Organization Details'),
        content: SizedBox(
          width: 340,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: descriptionCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: biographyCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Biography',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: busy ? null : () async {
                        final picked = await DeviceMedia.pick(photo: true);
                        if (!dialogContext.mounted) return;
                        setState(() => image = picked);
                      },
                      icon: const Icon(Icons.image),
                      label: const Text('Image', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: busy ? null : () async {
                        final picked = await DeviceMedia.pick(photo: true);
                        if (!dialogContext.mounted) return;
                        setState(() => banner = picked);
                      },
                      icon: const Icon(Icons.image),
                      label: const Text('Banner', style: TextStyle(fontSize: 12)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: busy ? null : () async {
              setState(() => busy = true);
              final error = await api.updateOrganization(
                description: descriptionCtrl.text.trim().isEmpty ? null : descriptionCtrl.text.trim(),
                biography: biographyCtrl.text.trim().isEmpty ? null : biographyCtrl.text.trim(),
                imagePath: image?.path,
                bannerPath: banner?.path,
              );
              setState(() => busy = false);
              if (!dialogContext.mounted) return;
              if (error == null) {
                Navigator.pop(dialogContext);
                widget.state.load();
                if (context.mounted) notice(context, 'Organization details saved.');
              } else {
                notice(dialogContext, 'Unable to save: $error');
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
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
                decoration: const InputDecoration(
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
                          final file = await DeviceMedia.pick();
                          if (!sheet.mounted || file == null) return;
                          if (!RegExp(
                            r'\.(jpg|jpeg|png)$',
                            caseSensitive: false,
                          ).hasMatch(file.name)) {
                            notice(
                              sheet,
                              'Choose a JPG or PNG image for your post.',
                            );
                            return;
                          }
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
                          busy = true;
                          final error = await api.createPost(
                            body: text.text.trim(),
                            imagePath: image?.path,
                          );
                          if (error != null) {
                            busy = false;
                            notice(sheet, 'Unable to create post: $error');
                            return;
                          }
                          state.posts.insert(
                            0,
                            Post(
                              state.name,
                              text.text.trim(),
                              organization: true,
                              image: image,
                              kudos: 0,
                              commentCount: 0,
                              comments: const [],
                            ),
                          );
                          state.update();
                          Navigator.pop(sheet);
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
    final photo = post.imageUrl != null
        ? Image.network(
            post.imageUrl!,
            width: double.infinity,
            height: profile ? 181 : 105,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => UiArt(
              post.artwork ?? (profile ? 'achievement-one' : 'organization-post-one'),
              width: double.infinity,
              height: profile ? 181 : 101,
              fit: BoxFit.cover,
            ),
          )
        : post.image != null
            ? Image.file(
                File(post.image!.path),
                width: double.infinity,
                height: profile ? 181 : 105,
                fit: BoxFit.cover,
              )
            : UiArt(
                post.artwork ??
                    (profile ? 'achievement-one' : 'organization-post-one'),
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
                    const Row(
                      children: [
                        Flexible(
                          child: Text(
                            'January 20, 2026 · ',
                            style: TextStyle(
                              fontFamily: 'Roboto',
                              color: muted,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        Icon(Icons.public, color: muted, size: 12),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (profile)
            ClipRRect(borderRadius: BorderRadius.circular(16), child: photo),
          if (profile) const SizedBox(height: 12),
          Text(
            post.text,
            style: TextStyle(
              fontFamily: 'Roboto',
              height: profile ? 1.45 : 1.65,
              fontSize: 14,
              color: const Color(0xFFD1D1D8),
            ),
          ),
          if (!profile) ...[
            const SizedBox(height: 14),
            Center(child: SizedBox(width: 315, child: photo)),
          ],
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              TextButton.icon(
                onPressed: () {
                  post.liked = !post.liked;
                  post.kudos += post.liked ? 1 : -1;
                  state.update();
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
            '${post.commentCount + post.comments.length} comments',
            style: const TextStyle(fontSize: 12, color: muted),
          ),
        ],
      ),
    );
  }

  Future<void> _comments(BuildContext context) async {
    final text = TextEditingController();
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
                    children: post.comments.isEmpty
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
                            for (final comment in post.comments)
                              ListTile(
                                leading: const Icon(Icons.chat_bubble_outline),
                                title: Text(comment),
                              ),
                          ],
                  ),
                ),
                TextField(
                  controller: text,
                  decoration: const InputDecoration(
                    hintText: 'Write a comment...',
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    if (text.text.trim().isEmpty) return;
                    refresh(() {
                      post.comments.add(text.text.trim());
                      text.clear();
                    });
                    state.update();
                  },
                  child: const Text('Send comment'),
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
                          leading: Avatar(name: member.name, size: 36),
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
                                onChanged: (value) {
                                  member.moderator = value;
                                  state.update();
                                },
                              ),
                              if (member != state.members.first)
                                IconButton(
                                  tooltip: 'Remove member',
                                  icon: const Icon(
                                    Icons.person_remove_outlined,
                                    size: 19,
                                  ),
                                  onPressed: () async {
                                    final remove = await showDialog<bool>(
                                      context: sheet,
                                      builder: (dialog) => AlertDialog(
                                        title: const Text('Remove member?'),
                                        content: Text(
                                          'Remove ${member.name} from FunTime in this preview?',
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(dialog, false),
                                            child: const Text('Cancel'),
                                          ),
                                          FilledButton(
                                            onPressed: () =>
                                                Navigator.pop(dialog, true),
                                            child: const Text('Remove'),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (remove == true && sheet.mounted) {
                                      state.members.remove(member);
                                      state.update();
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
