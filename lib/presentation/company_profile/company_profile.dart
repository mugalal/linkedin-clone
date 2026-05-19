import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';
import 'package:project/jobs_hiring/presentation/pages/job_appication_page.dart';

import 'package:project/model/job_action.dart';
import 'package:project/provider/comProf_provider.dart';
import 'package:project/routes/app_routes.dart';
import 'package:project/jobs_hiring/presentation/widgets/JobPostingCard.dart';
import 'package:project/widgets/analytics.dart';
import 'package:image_picker/image_picker.dart';
import 'package:project/widgets/company_update_card.dart';

import 'package:project/widgets/edit_com_dialog.dart';
import 'package:project/model/follower.dart';
import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';

class CompanyProfileScreen extends ConsumerStatefulWidget {
  final String userId;
  final String token;
  final bool justCreated;

  const CompanyProfileScreen({
    super.key,
    required this.userId,
    required this.token,
    this.justCreated = false,
  });

  @override
  ConsumerState<CompanyProfileScreen> createState() => _CompanyProfileState();
}

class _CompanyProfileState extends ConsumerState<CompanyProfileScreen> {
  final Logger _logger = Logger();
  final TextEditingController _updateTitleController = TextEditingController();
  final TextEditingController _updateContentController =
      TextEditingController();
  final TextEditingController _mediaUrlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _logger.i(
      'CompanyProfileScreen: initState called for userId: ${widget.userId}',
    );
    if (!widget.justCreated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(comProfileProvider.notifier)
            .loadProfile(widget.userId, widget.token)
            .catchError((e) {
              _handleApiError(e);
              _retryLoadProfileIfNeeded();
            });
      });
    } else {
      final state = ref.read(comProfileProvider);
      if (state.companyId == null && state.userId == widget.userId) {
        _logger.i(
          'CompanyProfileScreen: Syncing state after creation for userId: ${widget.userId}',
        );
        ref.read(comProfileProvider.notifier).retryLoadProfile(widget.token);
      }
    }
  }

  void _retryLoadProfileIfNeeded() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(comProfileProvider);
      if (!state.hasProfile &&
          state.userId == widget.userId &&
          state.error != null) {
        _logger.i('CompanyProfileScreen: Retrying loadProfile due to error');
        ref
            .read(comProfileProvider.notifier)
            .retryLoadProfile(widget.token)
            .catchError(_handleApiError);
      }
    });
  }

  @override
  void dispose() {
    _updateTitleController.dispose();
    _updateContentController.dispose();
    _mediaUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(comProfileProvider);
    final authState = ref.watch(authProvider);

    _logger.i(
      'CompanyProfileScreen: build called, hasProfile: ${state.hasProfile}, userId: ${state.userId}, isAuthenticated: ${authState.isAuthenticated}',
    );

    if (!authState.isAuthenticated || widget.token.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleUnauthenticatedState();
      });
      return const Scaffold(
        body: Center(child: Text('Authentication required')),
      );
    }

    if (state.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!state.hasProfile && state.userId.isNotEmpty && !widget.justCreated) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Create Company Profile'),
          actions: [
            TextButton(
              onPressed: () {
                AppRoutes.navigateToCreateCompanyProfile(
                  context,
                  widget.userId,
                );
              },
              child: const Text(
                'Create Profile',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        body: const Center(
          child: Text('No company profile found. Create one now!'),
        ),
      );
    }

    if (!state.hasProfile) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('No company profile found')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF3F2EF),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        automaticallyImplyLeading: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF333333)),
          onPressed: () {
            _logger.i('CompanyProfileScreen: Navigating back');
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            Image.network(
              'https://upload.wikimedia.org/wikipedia/commons/c/ca/LinkedIn_logo_initials.png',
              width: 32,
              errorBuilder: (context, error, stackTrace) {
                _logger.e(
                  'CompanyProfileScreen: Error loading LinkedIn logo: $error',
                );
                return const Icon(Icons.error);
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search',
                  filled: true,
                  fillColor: const Color(0xFFECEFF1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF666666),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
                style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
              ),
            ),
          ],
        ),
        actions:
            MediaQuery.of(context).size.width < 600
                ? [
                  IconButton(
                    icon: const Icon(Icons.home, color: Color(0xFF333333)),
                    onPressed: () {
                      _logger.i('CompanyProfileScreen: Navigating to home');
                      Navigator.pushNamed(context, AppRoutes.home);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert, color: Color(0xFF333333)),
                    onPressed: () {
                      _logger.i('CompanyProfileScreen: More options pressed');
                    },
                  ),
                ]
                : [
                  IconButton(
                    icon: const Icon(Icons.people, color: Color(0xFF333333)),
                    onPressed: () {
                      _logger.i('CompanyProfileScreen: People pressed');
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.work, color: Color(0xFF333333)),
                    onPressed: () {
                      _logger.i('CompanyProfileScreen: Work pressed');
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.message, color: Color(0xFF333333)),
                    onPressed: () {
                      _logger.i('CompanyProfileScreen: Message pressed');
                      Navigator.pushNamed(context, AppRoutes.messages);
                    },
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.notifications,
                      color: Color(0xFF333333),
                    ),
                    onPressed: () {
                      _logger.i('CompanyProfileScreen: Notifications pressed');
                    },
                  ),
                ],
      ),
      body:
          MediaQuery.of(context).size.width < 600
              ? _buildMobileCompanyProfile(context, state)
              : _buildDesktopProfile(context, state),
    );
  }

  Widget _buildMobileCompanyProfile(
    BuildContext context,
    ComProfileState state,
  ) {
    if (!state.hasProfile || state.userId.isEmpty) {
      _logger.w('CompanyProfileScreen: No company profile available');
      return const Center(child: Text('No company profile available'));
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildComCoverPhoto(context, state),
          const SizedBox(height: 12),
          _buildCompanylogo(context, state),
          const SizedBox(height: 32),
          _buildCompanyDetailsCard(context, state),
          const SizedBox(height: 12),
          _buildJobPostings(context, state),
          const SizedBox(height: 12),
          if (state.hasProfile)
            ElevatedButton(
              onPressed: () => _showJobPostingDialog(context),
              child: const Text('Post a Job'),
            ),
          const SizedBox(height: 12),
          _buildPostUpdateButton(context),
          const SizedBox(height: 12),
          _buildCompanyUpdates(context, state),
          const SizedBox(height: 12),
          _buildComSuggestedForYou(context, state),
          const SizedBox(height: 12),
          _buildCompanyAnalytics(state),
        ],
      ),
    );
  }

  Widget _buildDesktopProfile(BuildContext context, ComProfileState state) {
    if (!state.hasProfile || state.userId.isEmpty) {
      _logger.w('CompanyProfileScreen: No company profile available');
      return const Center(child: Text('No company profile available'));
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildComCoverPhoto(context, state),
                const SizedBox(height: 12),
                Center(
                  child: Transform.translate(
                    offset: const Offset(0, -50),
                    child: _buildCompanylogo(context, state),
                  ),
                ),
                const SizedBox(height: 32),
                _buildCompanyDetailsCard(context, state),
                const SizedBox(height: 20),
                _buildJobPostings(context, state),
                const SizedBox(height: 20),
                if (state.hasProfile)
                  ElevatedButton(
                    onPressed: () => _showJobPostingDialog(context),
                    child: const Text('Post a Job'),
                  ),
                const SizedBox(height: 20),
                _buildPostUpdateButton(context),
                const SizedBox(height: 20),
                _buildCompanyUpdates(context, state),
                const SizedBox(height: 20),
                _buildComSuggestedForYou(context, state),
                const SizedBox(height: 20),
                _buildCompanyAnalytics(state),
              ],
            ),
          ),
        ),
        Container(
          width: 300,
          color: Colors.white,
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Company Info',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                state.industry.isNotEmpty
                    ? state.industry
                    : 'Industry not specified',
                style: const TextStyle(color: Color(0xFF666666), fontSize: 14),
              ),
              const SizedBox(height: 16),
              const Text(
                'Website',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => _launchWebsite(context, state.website),
                child: Text(
                  state.website.isNotEmpty ? state.website : 'Not provided',
                  style: const TextStyle(
                    color: Color(0xFF0A66C2),
                    fontSize: 14,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Created At',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                state.createdAt != null
                    ? DateFormat('dd/MM/yyyy').format(state.createdAt!)
                    : 'Not provided',
                style: const TextStyle(color: Color(0xFF666666), fontSize: 14),
              ),
              const SizedBox(height: 16),
              const Text(
                'Follower Count',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                state.followerCount.toString(),
                style: const TextStyle(color: Color(0xFF666666), fontSize: 14),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPostUpdateButton(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF0A66C2),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
      onPressed: () => _showUpdateDialog(context),
      child: const Text(
        'Post an Update',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          fontFamily: 'Roboto',
        ),
      ),
    );
  }

  Future<void> _showUpdateDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text(
              'Post an Update',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                fontFamily: 'Roboto',
              ),
            ),
            contentPadding: const EdgeInsets.all(20),
            content: SingleChildScrollView(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _updateTitleController,
                      decoration: InputDecoration(
                        labelText: 'Title *',
                        labelStyle: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          fontFamily: 'Roboto',
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFF0A66C2),
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _updateContentController,
                      decoration: InputDecoration(
                        labelText: 'Content *',
                        labelStyle: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          fontFamily: 'Roboto',
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFF0A66C2),
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                      maxLines: 4,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _mediaUrlController,
                      decoration: InputDecoration(
                        labelText: 'Media URL (optional)',
                        labelStyle: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          fontFamily: 'Roboto',
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(
                            color: Color(0xFF0A66C2),
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _updateTitleController.clear();
                  _updateContentController.clear();
                  _mediaUrlController.clear();
                },
                child: const Text(
                  'Cancel',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF666666),
                    fontFamily: 'Roboto',
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A66C2),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  elevation: 2,
                ),
                onPressed: () async {
                  if (_updateTitleController.text.isEmpty ||
                      _updateContentController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Title and content are required'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }
                  try {
                    await ref
                        .read(comProfileProvider.notifier)
                        .postUpdate(
                          title: _updateTitleController.text,
                          content: _updateContentController.text,
                          mediaUrl:
                              _mediaUrlController.text.isNotEmpty
                                  ? _mediaUrlController.text
                                  : null,
                          token: widget.token,
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Update posted successfully'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                    Navigator.pop(context);
                    _updateTitleController.clear();
                    _updateContentController.clear();
                    _mediaUrlController.clear();
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                child: const Text(
                  'Post',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Roboto',
                  ),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildCompanyUpdates(BuildContext context, ComProfileState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Company Updates',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF333333),
                ),
              ),
              TextButton(
                onPressed: () {
                  _logger.i('CompanyProfileScreen: View all updates pressed');
                },
                child: const Text(
                  'View all',
                  style: TextStyle(color: Color(0xFF0A66C2), fontSize: 14),
                ),
              ),
            ],
          ),
        ),
        if (state.updates.isEmpty)
          const Text(
            'No updates posted yet',
            style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
          )
        else
          Column(
            children:
                state.updates
                    .map(
                      (update) => CompanyUpdateCard(
                        update: update,
                        companyLogoUrl: state.logoUrl ?? '',
                        companyName: state.companyName,
                      ),
                    )
                    .toList(),
          ),
      ],
    );
  }

  Widget _buildCompanylogo(BuildContext context, ComProfileState state) {
    final hasProfileImage = state.logoUrl != null && state.logoUrl!.isNotEmpty;
    final initial = state.companyName.isNotEmpty ? state.companyName[0] : '?';

    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: () => _pickImage(context, true),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 60,
                backgroundColor: const Color(0xFFECEFF1),
                backgroundImage:
                    hasProfileImage ? NetworkImage(state.logoUrl!) : null,
                child:
                    !hasProfileImage
                        ? Text(
                          initial,
                          style: const TextStyle(
                            fontSize: 48,
                            color: Color(0xFF666666),
                            fontWeight: FontWeight.w600,
                          ),
                        )
                        : null,
              ),
            ),
            if (hasProfileImage) _buildProfileImageDeleteButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildComCoverPhoto(BuildContext context, ComProfileState state) {
    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        color: const Color(0xFFECEFF1),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt, size: 36, color: Color(0xFF666666)),
            Text(
              'Cover Photo Not Supported',
              style: TextStyle(
                color: Color(0xFF666666),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImageDeleteButton(BuildContext context) {
    return Positioned(
      top: 0,
      right: 0,
      child: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.6),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.delete, color: Colors.white, size: 18),
        ),
        onPressed: () => _confirmDelete(context, isProfilePhoto: true),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context, {
    required bool isProfilePhoto,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text(
              'Confirm Delete',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF333333),
              ),
            ),
            content: const Text(
              'Are you sure you want to delete this profile photo?',
              style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Color(0xFF0A66C2)),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildCompanyDetailsCard(BuildContext context, ComProfileState state) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      elevation: 2,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.companyName.isNotEmpty
                  ? state.companyName
                  : 'Unnamed Company',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (state.location.isNotEmpty) ...[
                  const Icon(
                    Icons.location_on,
                    color: Color(0xFF0A66C2),
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    state.location,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF666666),
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
                if (state.size.isNotEmpty)
                  Text(
                    state.size,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF666666),
                    ),
                  ),
              ],
            ),
            if (state.website.isNotEmpty) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: () => _launchWebsite(context, state.website),
                child: Row(
                  children: [
                    const Icon(Icons.link, size: 16, color: Color(0xFF0A66C2)),
                    const SizedBox(width: 4),
                    Text(
                      state.website.replaceFirst(RegExp(r'https?://'), ''),
                      style: const TextStyle(
                        color: Color(0xFF0A66C2),
                        fontSize: 14,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (state.description.isNotEmpty) ...[
              const Text(
                'About',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                state.description,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF666666),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (state.followersList.isNotEmpty) ...[
              const Text(
                'Followers',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Color(0xFF333333),
                ),
              ),
              Text(
                '${state.followerCount} followers',
                style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount:
                      state.followersList.length > 5
                          ? 5
                          : state.followersList.length,
                  itemBuilder: (context, index) {
                    final follower = state.followersList[index];
                    final hasAvatar = (follower.avatarUrl?.isNotEmpty ?? false);

                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Tooltip(
                        message: follower.name,
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: const Color(0xFFECEFF1),
                          backgroundImage:
                              hasAvatar
                                  ? NetworkImage(follower.avatarUrl!)
                                  : null,
                          child:
                              !hasAvatar
                                  ? Text(
                                    follower.name.isNotEmpty
                                        ? follower.name[0]
                                        : '?',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF666666),
                                    ),
                                  )
                                  : null,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 16),
            Center(
              child: OutlinedButton(
                onPressed: () => _openCompanyEditDialog(context, state),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF0A66C2)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'Edit Company Profile',
                  style: TextStyle(
                    color: Color(0xFF0A66C2),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _launchWebsite(BuildContext context, String url) async {
    if (url.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No website provided')));
      return;
    }
    try {
      final uri = Uri.parse(url.startsWith('http') ? url : 'https://$url');
      await launchUrl(uri);
      _logger.i('CompanyProfileScreen: Launched website: $url');
    } catch (e) {
      _logger.e('CompanyProfileScreen: Error launching website: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not launch website')));
    }
  }

  Widget _buildJobPostings(BuildContext context, ComProfileState state) {
    return Builder(
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final jobs = ref.watch(
              comProfileProvider.select((s) => s.jobPostings),
            );
            final isLoading = ref.watch(
              comProfileProvider.select((s) => s.isLoading),
            );
            final error = ref.watch(comProfileProvider.select((s) => s.error));

            if (isLoading)
              return const Center(child: CircularProgressIndicator());
            if (error != null)
              return Text(
                'Error: $error',
                style: const TextStyle(color: Colors.red),
              );
            if (jobs.isEmpty) return const Text('No job postings yet');

            return Column(
              children:
                  jobs
                      .map(
                        (job) => JobPostingCard(
                          key: ValueKey(job.id),
                          id: job.id ?? 'Not specified',
                          title: job.title ?? 'No title',
                          description: job.description ?? 'No description',
                          location: job.location ?? 'Not specified',
                          employmentType: job.employmentType ?? 'Not specified',
                          salary: job.salary,
                          experienceLevel: job.experienceLevel ?? '',
                          isActive: job.isActive,
                          companyId: job.companyId ?? 'Not specified',
                          companyName: job.companyName ?? state.companyName,
                          createdAt: job.createdAt ?? DateTime.now(),
                          onViewApplications: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => JobApplicationsPage(
                                      jobId: job.id ?? '',
                                      token: widget.token ?? '',
                                      jobTitle: job.title ?? '',
                                    ),
                              ),
                            );
                          },
                          jobActions: const JobActions(),
                          token: widget.token,
                        ),
                      )
                      .toList(),
            );
          },
        );
      },
    );
  }

  Future<void> _showJobPostingDialog(
    BuildContext context, {
    JobModel? jobToEdit,
  }) async {
    final isEditing = jobToEdit != null;

    final titleController = TextEditingController(text: jobToEdit?.title ?? '');
    final descriptionController = TextEditingController(
      text: jobToEdit?.description ?? '',
    );
    final locationController = TextEditingController(
      text: jobToEdit?.location ?? '',
    );

    const validEmploymentTypes = ['full-time', 'part-time', 'contract'];
    const validWorkplaceTypes = ['Remote', 'On-site', 'Hybrid'];
    const validExperienceLevels = ['entry-level', 'mid-level', 'senior-level'];

    String? selectedEmploymentType =
        isEditing
            ? (validEmploymentTypes.contains(jobToEdit?.employmentType)
                ? jobToEdit?.employmentType
                : 'full-time')
            : 'full-time';

    String? selectedWorkplaceType =
        isEditing
            ? (validWorkplaceTypes.contains(jobToEdit?.workplaceType)
                ? jobToEdit?.workplaceType
                : 'Remote')
            : 'Remote';

    String? selectedExperienceLevel =
        isEditing
            ? (validExperienceLevels.contains(jobToEdit?.experienceLevel)
                ? jobToEdit?.experienceLevel
                : 'mid-level')
            : 'mid-level';

    final industryController = TextEditingController(
      text: jobToEdit?.industry ?? '',
    );
    final salaryController = TextEditingController(
      text: jobToEdit?.salary?.toString() ?? '',
    );
    final expiresAtController = TextEditingController(
      text:
          jobToEdit?.expiresAt != null
              ? DateFormat('yyyy-MM-dd').format(jobToEdit!.expiresAt!)
              : DateFormat(
                'yyyy-MM-dd',
              ).format(DateTime.now().add(Duration(days: 30))),
    );

    await showDialog(
      context: context,
      builder:
          (context) => StatefulBuilder(
            builder:
                (context, setState) => AlertDialog(
                  title: Text(
                    isEditing ? 'Edit Job Posting' : 'Create Job Posting',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      fontFamily: 'Roboto',
                    ),
                  ),
                  contentPadding: const EdgeInsets.all(20),
                  content: SingleChildScrollView(
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.8,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: titleController,
                            decoration: InputDecoration(
                              labelText: 'Job Title *',
                              labelStyle: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                                fontFamily: 'Roboto',
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: Colors.grey[400]!,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: Color(0xFF0A66C2),
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: descriptionController,
                            decoration: InputDecoration(
                              labelText: 'Description *',
                              labelStyle: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                                fontFamily: 'Roboto',
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: Colors.grey[400]!,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: Color(0xFF0A66C2),
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                            ),
                            maxLines: 3,
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: locationController,
                            decoration: InputDecoration(
                              labelText: 'Location (e.g., San Francisco, CA) *',
                              labelStyle: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                                fontFamily: 'Roboto',
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: Colors.grey[400]!,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: Color(0xFF0A66C2),
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                            ),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value: selectedEmploymentType,
                            decoration: InputDecoration(
                              labelText: 'Employment Type *',
                              labelStyle: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                                fontFamily: 'Roboto',
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: Colors.grey[400]!,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: Color(0xFF0A66C2),
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'full-time',
                                child: Text('Full-Time'),
                              ),
                              DropdownMenuItem(
                                value: 'part-time',
                                child: Text('Part-Time'),
                              ),
                              DropdownMenuItem(
                                value: 'contract',
                                child: Text('Contract'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                selectedEmploymentType = value;
                              });
                            },
                            dropdownColor: Colors.white,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                              fontFamily: 'Roboto',
                            ),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value: selectedWorkplaceType,
                            decoration: InputDecoration(
                              labelText: 'Workplace Type *',
                              labelStyle: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                                fontFamily: 'Roboto',
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: Colors.grey[400]!,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: Color(0xFF0A66C2),
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Remote',
                                child: Text('Remote'),
                              ),
                              DropdownMenuItem(
                                value: 'On-site',
                                child: Text('On-Site'),
                              ),
                              DropdownMenuItem(
                                value: 'Hybrid',
                                child: Text('Hybrid'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                selectedWorkplaceType = value;
                              });
                            },
                            dropdownColor: Colors.white,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                              fontFamily: 'Roboto',
                            ),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value: selectedExperienceLevel,
                            decoration: InputDecoration(
                              labelText: 'Experience Level *',
                              labelStyle: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                                fontFamily: 'Roboto',
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: Colors.grey[400]!,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: Color(0xFF0A66C2),
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'entry-level',
                                child: Text('Entry-Level'),
                              ),
                              DropdownMenuItem(
                                value: 'mid-level',
                                child: Text('Mid-Level'),
                              ),
                              DropdownMenuItem(
                                value: 'senior-level',
                                child: Text('Senior-Level'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() {
                                selectedExperienceLevel = value;
                              });
                            },
                            dropdownColor: Colors.white,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                              fontFamily: 'Roboto',
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: industryController,
                            decoration: InputDecoration(
                              labelText: 'Industry (e.g., Technology) *',
                              labelStyle: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                                fontFamily: 'Roboto',
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: Colors.grey[400]!,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: Color(0xFF0A66C2),
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: salaryController,
                            decoration: InputDecoration(
                              labelText: 'Salary (e.g., 120000) *',
                              labelStyle: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                                fontFamily: 'Roboto',
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: Colors.grey[400]!,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: Color(0xFF0A66C2),
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                            ),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: expiresAtController,
                            decoration: InputDecoration(
                              labelText: 'Expires At (YYYY-MM-DD) *',
                              labelStyle: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                                fontFamily: 'Roboto',
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: Colors.grey[400]!,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: Color(0xFF0A66C2),
                                ),
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                            ),
                            onTap: () async {
                              final pickedDate = await showDatePicker(
                                context: context,
                                initialDate:
                                    jobToEdit?.expiresAt ??
                                    DateTime.now().add(Duration(days: 30)),
                                firstDate: DateTime.now(),
                                lastDate: DateTime(2100),
                                builder:
                                    (context, child) => Theme(
                                      data: ThemeData.light().copyWith(
                                        primaryColor: const Color(0xFF0A66C2),
                                        colorScheme: const ColorScheme.light(
                                          primary: Color(0xFF0A66C2),
                                        ),
                                        buttonTheme: const ButtonThemeData(
                                          textTheme: ButtonTextTheme.primary,
                                        ),
                                      ),
                                      child: child!,
                                    ),
                              );
                              if (pickedDate != null) {
                                setState(() {
                                  expiresAtController.text = DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(pickedDate);
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).clearSnackBars();
                      },
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF666666),
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0A66C2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        elevation: 2,
                      ),
                      onPressed: () async {
                        if (titleController.text.isEmpty ||
                            descriptionController.text.isEmpty ||
                            locationController.text.isEmpty ||
                            selectedEmploymentType == null ||
                            selectedWorkplaceType == null ||
                            selectedExperienceLevel == null ||
                            industryController.text.isEmpty ||
                            salaryController.text.isEmpty ||
                            expiresAtController.text.isEmpty) {
                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('All fields are required'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        try {
                          final salary = double.tryParse(salaryController.text);
                          final expiresAt = DateTime.tryParse(
                            expiresAtController.text,
                          );
                          if (salary == null || expiresAt == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Invalid salary or expiration date',
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          if (isEditing) {
                            if (jobToEdit == null || jobToEdit!.id == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Invalid job ID'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            final jobData = {
                              'id': jobToEdit!.id,
                              'title': titleController.text,
                              'description': descriptionController.text,
                              'location': locationController.text,
                              'employmentType': selectedEmploymentType,
                              'workplaceType': selectedWorkplaceType,
                              'experienceLevel': selectedExperienceLevel,
                              'industry': industryController.text,
                              'salary': salary,
                              'expiresAt': expiresAt.toIso8601String(),
                            };
                            _logger.i(
                              'Updating job with ID: ${jobToEdit!.id}, data: $jobData',
                            );
                          } else {
                            await ref
                                .read(comProfileProvider.notifier)
                                .postJob(
                                  title: titleController.text,
                                  description: descriptionController.text,
                                  location: locationController.text,
                                  employmentType: selectedEmploymentType!,
                                  workplaceType: selectedWorkplaceType!,
                                  experienceLevel: selectedExperienceLevel!,
                                  industry: industryController.text,
                                  salary: salary,
                                  expiresAt: expiresAt,
                                  token: widget.token,
                                );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Job posted successfully'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          }
                          Navigator.pop(context);
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      },
                      child: Text(
                        isEditing ? 'Update' : 'Post',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ),
                  ],
                ),
          ),
    );

    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    industryController.dispose();
    salaryController.dispose();
    expiresAtController.dispose();
  }

  Widget _buildCompanyAnalytics(ComProfileState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: AnalyticsCard(
        profileViews: 500,
        postImpressions: 7,
        searchAppearances: 10,
        onShowAllAnalyticsPressed: () {
          _logger.i('CompanyProfileScreen: Show all analytics pressed');
        },
      ),
    );
  }

  Widget _buildComSuggestedForYou(BuildContext context, ComProfileState state) {
    final descriptionController = TextEditingController(
      text: state.description,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: DottedBorder(
        color: const Color(0xFF666666),
        strokeWidth: 1,
        borderType: BorderType.RRect,
        radius: const Radius.circular(8),
        dashPattern: const [4, 2],
        child: Container(
          padding: const EdgeInsets.all(16),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Suggested For You',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Write a summary of your company',
                style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  hintText: 'Write your summary here',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFECEFF1)),
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF9FAFB),
                ),
                maxLines: 5,
                style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final newDescription = descriptionController.text;
                  if (newDescription.isNotEmpty) {
                    try {
                      await ref
                          .read(comProfileProvider.notifier)
                          .updateComProfile(
                            name: state.companyName,
                            description: newDescription,
                            token: widget.token,
                          );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Summary saved')),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        _handleApiError(e);
                      }
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Summary cannot be empty')),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A66C2),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'Save Summary',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage(BuildContext context, bool isProfile) async {
    if (!isProfile) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cover photo upload is not supported')),
      );
      return;
    }

    try {
      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (pickedFile != null) {
        final filePath = pickedFile.path;
        final state = ref.read(comProfileProvider);
        await ref
            .read(comProfileProvider.notifier)
            .updateComProfile(
              name: state.companyName,
              token: widget.token,
              logoFilePath: filePath,
            );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile photo updated')),
          );
        }
      }
    } catch (e) {
      _logger.e('CompanyProfileScreen: Image picker error: $e');
      if (context.mounted) {
        _handleApiError(e);
      }
    }
  }

  void _openCompanyEditDialog(BuildContext context, ComProfileState cprofile) {
    showDialog(
      context: context,
      builder:
          (context) => EditComDialog(cprofile: cprofile, token: widget.token),
    );
  }

  void _handleApiError(dynamic e) {
    String errorMessage = 'Operation failed';
    if (e.toString().contains('401') ||
        e.toString().toLowerCase().contains('expired')) {
      errorMessage = 'Session expired. Please log in again.';
      _handleUnauthenticatedState();
    } else {
      errorMessage = e.toString();
    }
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }

  void _handleUnauthenticatedState() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            title: const Text('Session Expired'),
            content: const Text(
              'Your session has expired. Please log in again to continue.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  ref.read(authProvider.notifier).logout();
                  Navigator.pushReplacementNamed(context, AppRoutes.login);
                },
                child: const Text('Log In'),
              ),
            ],
          ),
    );
  }
}
