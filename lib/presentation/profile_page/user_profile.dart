import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:project/features/auth/domain/auth_provider.dart' as auth;
import 'package:project/provider/connection_prov.dart' as conn;
import 'package:project/provider/user_profile_prov.dart' as prof;
import 'package:universal_html/html.dart' as html;
import 'dart:io';

class UserProfile extends ConsumerStatefulWidget {
  final prof.UserProfileProv userProfile;

  const UserProfile({super.key, required this.userProfile});

  @override
  ConsumerState<UserProfile> createState() => _UserProfileState();
}

class _UserProfileState extends ConsumerState<UserProfile> {
  bool _isLoading = false;
  bool _isFollowLoading = false;

  Future<void> _toggleFollow(
    BuildContext context,
    WidgetRef ref,
    String userId,
  ) async {
    setState(() => _isFollowLoading = true);
    final notifier = ref.read(conn.connectionProvider.notifier);
    final isFollowing = notifier.isFollowing(userId);

    try {
      if (isFollowing) {
        await notifier.unfollowUser(userId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Unfollowed user'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () => _toggleFollow(context, ref, userId),
              ),
            ),
          );
        }
      } else {
        await notifier.followUser(userId);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Followed user')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    } finally {
      if (mounted) {
        setState(() => _isFollowLoading = false);
      }
    }
  }

  Future<void> _sendConnectionRequest(
    BuildContext context,
    WidgetRef ref,
    String to,
  ) async {
    setState(() => _isLoading = true);
    final currentUserId = ref.read(auth.currentUserIdProvider);
    if (currentUserId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please log in to connect')));
      setState(() => _isLoading = false);
      return;
    }

    final notifier = ref.read(conn.connectionProvider.notifier);
    try {
      await notifier.sendConnectionRequest(
        from: currentUserId,
        to: to,
        message: 'Connection request sent',
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Connection request sent')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to send connection request: ${e.toString()}'),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _acceptConnectionRequest(
    BuildContext context,
    WidgetRef ref,
    String from,
    String to,
    String connectionId,
  ) async {
    setState(() => _isLoading = true);
    final notifier = ref.read(conn.connectionProvider.notifier);
    try {
      await notifier.acceptRequest(connectionId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connection request accepted')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to accept connection: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _declineConnectionRequest(
    BuildContext context,
    WidgetRef ref,
    String from,
    String to,
    String connectionId,
  ) async {
    setState(() => _isLoading = true);
    final notifier = ref.read(conn.connectionProvider.notifier);
    try {
      await notifier.declineRequest(connectionId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connection request declined')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to decline connection: ${e.toString()}'),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _removeConnection(
    BuildContext context,
    WidgetRef ref,
    String from,
    String to,
    String connectionId,
  ) async {
    setState(() => _isLoading = true);
    final notifier = ref.read(conn.connectionProvider.notifier);
    try {
      await notifier.removeConnection(from, to, connectionId);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Connection removed')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to remove connection: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _blockUser(
    BuildContext context,
    WidgetRef ref,
    String blockerId,
    String blockedId,
  ) async {
    setState(() => _isLoading = true);
    final notifier = ref.read(conn.connectionProvider.notifier);
    try {
      await notifier.blockUser(blockerId: blockerId, blockedId: blockedId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User blocked successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to block user: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _unblockUser(
    BuildContext context,
    WidgetRef ref,
    String blockerId,
    String blockedId,
  ) async {
    setState(() => _isLoading = true);
    final notifier = ref.read(conn.connectionProvider.notifier);
    try {
      await notifier.unblockUser(blockerId: blockerId, blockedId: blockedId);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User unblocked successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to unblock user: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _viewResume(BuildContext context, String? resumePath) async {
    try {
      if (resumePath == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('No resume available')));
        return;
      }

      if (kIsWeb) {
        // For web, assume resume is accessible via URL
        html.window.open(resumePath, '_blank');
      } else {
        if (File(resumePath).existsSync()) {
          await OpenFile.open(resumePath);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Resume file not found')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error opening resume: ${e.toString()}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = ref.watch(auth.currentUserIdProvider);
    final connectionState = ref.watch(conn.connectionProvider);
    final isFollowing = ref.watch(
      conn.connectionProvider.select(
        (state) => state.follows.any(
          (f) =>
              f.followerId == currentUserId &&
              f.followedId == widget.userProfile.id,
        ),
      ),
    );
    final isConnected = connectionState.accepted.any(
      (conn) =>
          (conn.from == currentUserId && conn.to == widget.userProfile.id) ||
          (conn.from == widget.userProfile.id && conn.to == currentUserId),
    );
    final isBlockedByCurrentUser = connectionState.blocked.any(
      (b) =>
          b['user_id'] == currentUserId &&
          b['blocked_user_id'] == widget.userProfile.id,
    );
    final isBlockedByOtherUser = connectionState.blocked.any(
      (b) =>
          b['user_id'] == widget.userProfile.id &&
          b['blocked_user_id'] == currentUserId,
    );

    if (isBlockedByCurrentUser || isBlockedByOtherUser) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isBlockedByCurrentUser
                    ? 'You have blocked this user'
                    : 'You have been blocked by this user',
              ),
              if (isBlockedByCurrentUser)
                ElevatedButton(
                  onPressed:
                      _isLoading
                          ? null
                          : () => _unblockUser(
                            context,
                            ref,
                            currentUserId!,
                            widget.userProfile.id,
                          ),
                  child:
                      _isLoading
                          ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                          : const Text('Unblock User'),
                ),
            ],
          ),
        ),
      );
    }

    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F2F1),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Image.network(
              'https://upload.wikimedia.org/wikipedia/commons/c/ca/LinkedIn_logo_initials.png',
              width: 32,
              height: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F6F8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search',
                    border: InputBorder.none,
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (currentUserId != widget.userProfile.id)
            IconButton(
              icon: const Icon(Icons.block),
              onPressed:
                  _isLoading
                      ? null
                      : () => _blockUser(
                        context,
                        ref,
                        currentUserId!,
                        widget.userProfile.id,
                      ),
              tooltip: 'Block User',
            ),
        ],
      ),
      body:
          isMobile
              ? SingleChildScrollView(child: _buildMobileProfile(context))
              : _buildDesktopProfile(context),
    );
  }

  Widget _buildMobileProfile(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderSection(),
            const SizedBox(height: 16),
            _buildProfileDetailsCard(context),
            const SizedBox(height: 16),
            _buildActionButtons(context, ref, widget.userProfile.id),
            const SizedBox(height: 16),
            _buildResumeSection(context),
            const SizedBox(height: 16),
            _buildCertificationsSection(),
            const SizedBox(height: 16),
            _buildExperienceSection(),
            const SizedBox(height: 16),
            _buildEducationSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopProfile(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 3,
          child: SingleChildScrollView(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderSection(),
                  const SizedBox(height: 16),
                  _buildProfileDetailsCard(context),
                  const SizedBox(height: 24),
                  _buildActionButtons(context, ref, widget.userProfile.id),
                  const SizedBox(height: 24),
                  _buildResumeSection(context),
                  const SizedBox(height: 24),
                  _buildCertificationsSection(),
                  const SizedBox(height: 24),
                  _buildExperienceSection(),
                  const SizedBox(height: 24),
                  _buildEducationSection(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
        Container(
          width: 360,
          color: const Color(0xFFF3F2F1),
          child: SingleChildScrollView(
            child: Container(
              height: MediaQuery.of(context).size.height,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Profile language',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'English',
                    style: TextStyle(color: Color(0xFF666666)),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Public profile & URL',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'www.linkedin.com/in/${widget.userProfile.name.toLowerCase().replaceAll(' ', '-')}',
                    style: const TextStyle(color: Color(0xFF0077B5)),
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),
                  const Text(
                    'Who viewed your profile',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.userProfile.profileVisits ?? 0} viewers',
                    style: const TextStyle(color: Color(0xFF666666)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderSection() {
    final hasCoverImage =
        widget.userProfile.coverImagePath?.isNotEmpty ?? false;
    final hasProfileImage =
        widget.userProfile.profileImagePath?.isNotEmpty ?? false;
    final initial =
        widget.userProfile.name.isNotEmpty
            ? widget.userProfile.name[0].toUpperCase()
            : '?';

    return SizedBox(
      width: double.infinity,
      height: 260,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: const Color(0xFFE8E8E8),
              borderRadius: BorderRadius.circular(4),
              image:
                  hasCoverImage
                      ? DecorationImage(
                        image: NetworkImage(widget.userProfile.coverImagePath!),
                        fit: BoxFit.cover,
                      )
                      : null,
            ),
            child:
                !hasCoverImage
                    ? const Center(
                      child: Text(
                        'No cover photo',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    )
                    : null,
          ),
          Positioned(
            bottom: 8,
            left: 16,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 60,
                backgroundColor: const Color(0xFF0077B5),
                backgroundImage:
                    hasProfileImage
                        ? NetworkImage(widget.userProfile.profileImagePath!)
                        : null,
                onBackgroundImageError:
                    hasProfileImage
                        ? (exception, stackTrace) {
                          print('Error loading profile picture: $exception');
                        }
                        : null,
                child:
                    !hasProfileImage
                        ? Text(
                          initial,
                          style: const TextStyle(
                            fontSize: 40,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                        : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileDetailsCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.userProfile.name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.userProfile.bio ?? 'No bio provided',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  Icons.location_on,
                  color: Color(0xFF0077B5),
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  widget.userProfile.location?.isNotEmpty == true
                      ? widget.userProfile.location!
                      : 'No location provided',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF666666),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            _buildSectionTitle('About'),
            const SizedBox(height: 8),
            Text(
              widget.userProfile.bio?.isNotEmpty == true
                  ? widget.userProfile.bio!
                  : 'No about section available.',
              style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
            ),
            const SizedBox(height: 16),
            _buildSectionTitle('Work Experience'),
            const SizedBox(height: 8),
            if (widget.userProfile.workExperience?.isNotEmpty == true)
              ...widget.userProfile.workExperience!.map(
                (exp) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '${exp['position'] ?? 'Unknown Position'} at ${exp['company'] ?? 'Unknown Company'}\n${exp['startDate'] ?? ''} - ${exp['endDate'] ?? 'Present'}\n${exp['description'] ?? ''}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF666666),
                    ),
                  ),
                ),
              )
            else
              const Text(
                'No work experience added.',
                style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
              ),
            const SizedBox(height: 16),
            _buildSectionTitle('Education'),
            const SizedBox(height: 8),
            if (widget.userProfile.education?.isNotEmpty == true)
              ...widget.userProfile.education!.map(
                (edu) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${edu['degree'] ?? 'No Degree'}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        '${edu['school'] ?? 'No School'}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF666666),
                        ),
                      ),
                      Text(
                        '${edu['startDate'] ?? ''} - ${edu['endDate'] ?? 'Present'}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF666666),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              const Text(
                'No education added.',
                style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
              ),
            const SizedBox(height: 16),
            _buildSectionTitle('Skills'),
            const SizedBox(height: 8),
            // Wrap(
            //   spacing: 8,
            //   children: (widget.userProfile.skills?.isNotEmpty == true)
            //       ? widget.userProfile.skills!
            //           .map((skill) => Chip(
            //                 label: Text(skill['name']?.toString() ?? 'Unknown Skill'),
            //                 backgroundColor: const Color(0xFFF3F6F8),
            //                 labelStyle: const TextStyle(color: Color(0xFF666666)),
            //               ))
            //           .toList()
            //       : [
            //           const Text(
            //             'No skills added.',
            //             style: TextStyle(color: Color(0xFF666666)),
            //           )
            //         ],
            // ),
            const SizedBox(height: 16),
            _buildSectionTitle('Industry'),
            const SizedBox(height: 8),
            Text(
              widget.userProfile.industry?.isNotEmpty == true
                  ? widget.userProfile.industry!
                  : 'No industry provided',
              style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Color(0xFF0077B5),
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    WidgetRef ref,
    String userId,
  ) {
    final connectionStatus = _getConnectionButtonText(ref, userId);
    final hasIncomingRequest = connectionStatus == 'Accept Request';
    final isConnected = connectionStatus == 'Connected';
    final currentUserId = ref.read(auth.currentUserIdProvider);
    final isFollowing = ref.watch(
      conn.connectionProvider.select(
        (state) => state.follows.any(
          (f) =>
              f.followerId == currentUserId &&
              f.followedId == widget.userProfile.id,
        ),
      ),
    );

    return Row(
      children: [
        Expanded(
          child:
              hasIncomingRequest
                  ? Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed:
                              _isLoading
                                  ? null
                                  : () {
                                    final request = ref
                                        .read(conn.connectionProvider)
                                        .pending
                                        .firstWhere(
                                          (c) =>
                                              c.from == widget.userProfile.id &&
                                              c.to == currentUserId,
                                        );
                                    _acceptConnectionRequest(
                                      context,
                                      ref,
                                      widget.userProfile.id,
                                      currentUserId!,
                                      request.id,
                                    );
                                  },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0077B5),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child:
                              _isLoading
                                  ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                  : const Text('Accept'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed:
                              _isLoading
                                  ? null
                                  : () {
                                    final request = ref
                                        .read(conn.connectionProvider)
                                        .pending
                                        .firstWhere(
                                          (c) =>
                                              c.from == widget.userProfile.id &&
                                              c.to == currentUserId,
                                        );
                                    _declineConnectionRequest(
                                      context,
                                      ref,
                                      widget.userProfile.id,
                                      currentUserId!,
                                      request.id,
                                    );
                                  },
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child:
                              _isLoading
                                  ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                  : const Text('Decline'),
                        ),
                      ),
                    ],
                  )
                  : ElevatedButton(
                    onPressed:
                        _isLoading
                            ? null
                            : connectionStatus == 'Connect'
                            ? () => _sendConnectionRequest(
                              context,
                              ref,
                              widget.userProfile.id,
                            )
                            : isConnected
                            ? () {
                              final connection = ref
                                  .read(conn.connectionProvider)
                                  .accepted
                                  .firstWhere(
                                    (c) =>
                                        (c.from == currentUserId &&
                                            c.to == widget.userProfile.id) ||
                                        (c.from == widget.userProfile.id &&
                                            c.to == currentUserId),
                                  );
                              _removeConnection(
                                context,
                                ref,
                                currentUserId!,
                                widget.userProfile.id,
                                connection.id,
                              );
                            }
                            : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isConnected
                              ? Colors.grey[300]
                              : const Color(0xFF0077B5),
                      foregroundColor:
                          isConnected ? Colors.black : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child:
                        _isLoading
                            ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                            : Text(
                              isConnected ? 'Connected' : connectionStatus,
                            ),
                  ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton(
            onPressed:
                _isFollowLoading
                    ? null
                    : () => _toggleFollow(context, ref, widget.userProfile.id),
            style: ElevatedButton.styleFrom(
              backgroundColor: isFollowing ? Colors.grey[300] : Colors.white,
              foregroundColor:
                  isFollowing ? Colors.black : const Color(0xFF0077B5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(
                  color:
                      isFollowing
                          ? Colors.transparent
                          : const Color(0xFF0077B5),
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            child:
                _isFollowLoading
                    ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                    : Text(isFollowing ? 'Following' : 'Follow'),
          ),
        ),
      ],
    );
  }

  String _getConnectionButtonText(WidgetRef ref, String userId) {
    final currentUserId = ref.read(auth.currentUserIdProvider);
    final state = ref.watch(conn.connectionProvider);
    if (currentUserId == null) return 'Connect';

    if (state.accepted.any(
      (c) =>
          (c.from == currentUserId && c.to == userId) ||
          (c.from == userId && c.to == currentUserId),
    )) {
      return 'Connected';
    }

    if (state.pending.any(
      (c) => c.from == currentUserId && c.to == userId && c.status == 'pending',
    )) {
      return 'Requested';
    }

    if (state.pending.any(
      (c) => c.from == userId && c.to == currentUserId && c.status == 'pending',
    )) {
      return 'Accept Request';
    }

    return 'Connect';
  }

  Widget _buildResumeSection(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resume',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0077B5),
              ),
            ),
            const SizedBox(height: 12),
            if (widget.userProfile.resumePath != null)
              ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                title: Text(
                  widget.userProfile.resumePath!.split('/').last,
                  style: const TextStyle(color: Color(0xFF666666)),
                ),
                onTap:
                    () => _viewResume(context, widget.userProfile.resumePath),
              )
            else
              const Text(
                'No resume uploaded.',
                style: TextStyle(color: Color(0xFF666666)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCertificationsSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Certifications',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0077B5),
              ),
            ),
            const SizedBox(height: 12),
            if (widget.userProfile.certifications?.isEmpty != false)
              const Text(
                'No certifications added yet',
                style: TextStyle(color: Color(0xFF666666)),
              )
            else
              Column(
                children:
                    widget.userProfile.certifications!
                        .map(
                          (cert) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cert['name'] ?? 'Unknown Certification',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0077B5),
                                  ),
                                ),
                                Text(
                                  '${cert['issuedBy'] ?? 'Unknown Issuer'}\nIssued: ${cert['issueDate'] ?? 'N/A'}${cert['expirationDate'] != null ? ' • Expires: ${cert['expirationDate']}' : ''}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildExperienceSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Experience',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0077B5),
              ),
            ),
            const SizedBox(height: 12),
            if (widget.userProfile.workExperience?.isEmpty != false)
              const Text(
                'No experience added yet',
                style: TextStyle(color: Color(0xFF666666)),
              )
            else
              Column(
                children:
                    widget.userProfile.workExperience!
                        .map(
                          (exp) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${exp['position'] ?? 'Unknown Position'} at ${exp['company'] ?? 'Unknown Company'}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0077B5),
                                  ),
                                ),
                                Text(
                                  '${exp['startDate'] ?? ''} - ${exp['endDate'] ?? 'Present'}\n${exp['description'] ?? ''}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEducationSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Education',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0077B5),
              ),
            ),
            const SizedBox(height: 12),
            if (widget.userProfile.education?.isEmpty != false)
              const Text(
                'No education added yet',
                style: TextStyle(color: Color(0xFF666666)),
              )
            else
              Column(
                children:
                    widget.userProfile.education!
                        .map(
                          (edu) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${edu['degree'] ?? 'No Degree'}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0077B5),
                                  ),
                                ),
                                Text(
                                  '${edu['school'] ?? 'No School'}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                                Text(
                                  '${edu['startDate'] ?? ''} - ${edu['endDate'] ?? 'Present'}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF666666),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
              ),
          ],
        ),
      ),
    );
  }
}
