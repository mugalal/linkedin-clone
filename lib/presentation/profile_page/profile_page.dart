import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:project/features/messaging_comm/presentation/screens/messages_screen.dart';
import 'package:project/features/profilepage/models/certification_model.dart';
import 'package:project/features/profilepage/models/experience_model.dart';
import 'package:project/presentation/profile_page/blocked.dart';
import 'package:project/features/auth/domain/auth_provider.dart' as auth;
import 'package:project/presentation/profile_page/networks.dart';
import 'package:project/provider/profile_provider.dart';
import 'package:project/widgets/analytics.dart';
import 'package:project/widgets/edit_profile_dialog.dart';
import 'package:project/widgets/activity.dart';
import 'package:project/widgets/experience_form.dart';
import 'package:project/widgets/education_form.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:project/provider/connection_prov.dart' as conn;
import 'dart:io';
import 'package:universal_html/html.dart' as html;

class ProfilePage extends ConsumerWidget {
  final String userId;

  const ProfilePage({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileProvider);
    final profileNotifier = ref.read(profileProvider.notifier);
    final isMobile = MediaQuery.of(context).size.width < 600;
    final authUser = ref.watch(auth.userProvider); // Watch auth user
    // Initialize profile with auth user data if available
    if (authUser != null && profileState.userId.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        profileNotifier.updateProfile(
          userName: '${authUser.firstName} ${authUser.lastName}'.trim(),
          email: authUser.email,
        );
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (profileState.userId.isEmpty && authUser != null) {
        try {
          await profileNotifier.createDefaultProfile(
            email: authUser.email,
            firstName: authUser.firstName, // Ensure this is from authUser
            lastName: authUser.lastName, // Ensure this is from authUser
            userName:
                authUser.userName ??
                '${authUser.firstName}_${authUser.lastName}'
                    .toLowerCase()
                    .replaceAll(' ', '_'),
          );
          await profileNotifier
              .fetchProfile(); // Fetch to ensure backend data is loaded
        } catch (e) {
          debugPrint('Error initializing profile: $e');
        }
      } else if (profileState.userId.isNotEmpty &&
          (profileState.firstName.isEmpty || profileState.lastName.isEmpty)) {
        await profileNotifier.fetchProfile(); // Re-fetch if name is missing
      }
    });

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
        actions:
            isMobile
                ? [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: IconButton(
                      icon: const Icon(
                        Icons.settings,
                        color: Color(0xFF666666),
                      ),
                      onPressed: () {
                        final currentUserId = ref.read(auth.userIdProvider);
                        if (currentUserId != null) {
                          _openProfileSettings(
                            context,
                            profileNotifier,
                            currentUserId,
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please log in to access settings'),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  _buildAppBarAction(Icons.people, 'My Network', () {
                    final currentUserId = ref.read(auth.userIdProvider);
                    if (currentUserId == null || currentUserId.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please log in to view your network'),
                        ),
                      );
                      return;
                    }
                    Navigator.pushNamed(
                      context,
                      '/connections-list-screen',
                      arguments: {
                        'userId': currentUserId,
                        'showHeader': true,
                        'showConnections': true,
                      },
                    );
                  }),

                  _buildAppBarAction(Icons.work, 'Jobs', () {}),
                  _buildAppBarAction(Icons.message, 'Messaging', () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MessagesScreen()),
                    );
                  }),
                  _buildAppBarAction(
                    Icons.notifications,
                    'Notifications',
                    () {},
                  ),
                  _buildAppBarAction(Icons.settings, 'Settings', () {
                    final currentUserId = ref.read(auth.userIdProvider);
                    if (currentUserId != null) {
                      _openProfileSettings(
                        context,
                        profileNotifier,
                        currentUserId,
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please log in to access settings'),
                        ),
                      );
                    }
                  }),
                ]
                : [
                  _buildAppBarAction(Icons.home, 'Home', () {}),
                  _buildAppBarAction(Icons.people, 'My Network', () {
                    final currentUserId = ref.read(auth.userIdProvider);
                    if (currentUserId == null || currentUserId.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please log in to view your network'),
                        ),
                      );
                      return;
                    }
                    Navigator.pushNamed(
                      context,
                      '/connections-list-screen',
                      arguments: {
                        'userId': currentUserId,
                        'showHeader': true,
                        'showConnections': true,
                      },
                    );
                  }),
                  _buildAppBarAction(Icons.work, 'Jobs', () {}),
                  _buildAppBarAction(Icons.message, 'Messaging', () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MessagesScreen()),
                    );
                  }),
                  _buildAppBarAction(
                    Icons.notifications,
                    'Notifications',
                    () {},
                  ),
                  _buildAppBarAction(Icons.settings, 'Settings', () {
                    final currentUserId = ref.read(auth.userIdProvider);
                    if (currentUserId != null) {
                      _openProfileSettings(
                        context,
                        profileNotifier,
                        currentUserId,
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please log in to access settings'),
                        ),
                      );
                    }
                  }),
                ],
      ),
      body:
          isMobile
              ? SingleChildScrollView(
                child: _buildMobileProfile(
                  context,
                  profileState,
                  profileNotifier,
                  ref,
                ),
              )
              : _buildDesktopProfile(
                context,
                profileState,
                profileNotifier,
                ref,
              ),
    );
  }

  Widget _buildAppBarAction(
    IconData icon,
    String label,
    VoidCallback onPressed,
  ) {
    return InkWell(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFF666666), size: 20),
            Text(
              label,
              style: const TextStyle(color: Color(0xFF666666), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileProfile(
    BuildContext context,
    ProfileState profile,
    ProfileNotifier notifier,
    WidgetRef ref, // Add ref to access authUser
  ) {
    return Container(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            _buildHeaderSection(context, profile, notifier),
            const SizedBox(height: 16),
            _buildProfileDetailsCard(context, profile, notifier, ref),
            const SizedBox(height: 16),
            _buildActionButtons(context, profile, notifier),
            const SizedBox(height: 16),
            _buildProfileStrengthIndicator(profile),
            const SizedBox(height: 16),
            if (profile.profileVisibility == 'Public' ||
                profile.profileVisibility == 'Connections Only') ...[
              _buildResumeUpload(context, notifier, profile),
              const SizedBox(height: 16),
              _buildCertificationsSection(context, profile, notifier),
              const SizedBox(height: 16),
              _buildSuggestedForYou(context, profile, notifier),
              const SizedBox(height: 16),
              _buildAnalytics(profile),
              const SizedBox(height: 16),
              _buildActivity(),
              const SizedBox(height: 16),
              _buildExperienceSection(context, profile, notifier),
              const SizedBox(height: 16),
              _buildEducationSection(context, profile, notifier),
              const SizedBox(height: 16),
              _buildSkillsSection(context, profile, notifier),
            ] else if (profile.profileVisibility == 'Private')
              const Center(
                child: Text(
                  'This profile is private',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopProfile(
    BuildContext context,
    ProfileState profile,
    ProfileNotifier notifier,
    WidgetRef ref, // Add ref to access authUser
  ) {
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
                  _buildHeaderSection(context, profile, notifier),
                  const SizedBox(height: 16),
                  _buildProfileDetailsCard(context, profile, notifier, ref),
                  const SizedBox(height: 24),
                  _buildActionButtons(context, profile, notifier),
                  const SizedBox(height: 24),
                  _buildProfileStrengthIndicator(profile),
                  const SizedBox(height: 24),
                  if (profile.profileVisibility == 'Public' ||
                      profile.profileVisibility == 'Connections Only') ...[
                    _buildResumeUpload(context, notifier, profile),
                    const SizedBox(height: 24),
                    _buildCertificationsSection(context, profile, notifier),
                    const SizedBox(height: 24),
                    _buildSuggestedForYou(context, profile, notifier),
                    const SizedBox(height: 24),
                    _buildAnalytics(profile),
                    const SizedBox(height: 24),
                    _buildActivity(),
                    const SizedBox(height: 24),
                    _buildExperienceSection(context, profile, notifier),
                    const SizedBox(height: 24),
                    _buildEducationSection(context, notifier.state, notifier),
                    const SizedBox(height: 24),
                    _buildSkillsSection(context, profile, notifier),
                  ] else if (profile.profileVisibility == 'Private')
                    const Center(
                      child: Text(
                        'This profile is private',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ),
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
                    'www.linkedin.com/in/${('${profile.firstName} ${profile.lastName}').toLowerCase().replaceAll(' ', '-')}',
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
                    '${profile.profileVisits ?? 0} viewers',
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

  Widget _buildHeaderSection(
    BuildContext context,
    ProfileState profile,
    ProfileNotifier notifier,
  ) {
    final hasCoverImage =
        kIsWeb
            ? profile.coverImageBytes != null
            : (profile.coverImagePath?.isNotEmpty ?? false);
    final hasProfileImage =
        kIsWeb
            ? profile.profileImageBytes != null
            : (profile.profileImagePath?.isNotEmpty ?? false);
    final initial =
        (profile.firstName.isNotEmpty)
            ? profile.firstName[0].toUpperCase()
            : '?';

    print(
      'Building header (web): hasProfileImage: $hasProfileImage, profileImageBytes length: ${profile.profileImageBytes?.length}',
    );
    if (!kIsWeb && profile.profileImagePath != null) {
      print(
        'Building header (mobile): hasProfileImage: $hasProfileImage, profileImagePath: ${profile.profileImagePath}',
      );
      print('File exists: ${File(profile.profileImagePath!).existsSync()}');
    }

    return SizedBox(
      width: double.infinity,
      height: 260,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Cover Image
          GestureDetector(
            onTap: () => _pickImage(context, notifier, false),
            child: Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: const Color(0xFFE8E8E8),
                borderRadius: BorderRadius.circular(4),
                image:
                    hasCoverImage
                        ? DecorationImage(
                          image:
                              kIsWeb
                                  ? MemoryImage(profile.coverImageBytes!)
                                  : FileImage(File(profile.coverImagePath!))
                                      as ImageProvider,
                          fit: BoxFit.cover,
                        )
                        : null,
              ),
              child: Stack(
                children: [
                  if (!hasCoverImage)
                    const Center(
                      child: Text(
                        'Add a cover photo',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: const Icon(Icons.edit, color: Color(0xFF0077B5)),
                        onPressed: () => _pickImage(context, notifier, false),
                      ),
                    ),
                  ),
                  if (hasCoverImage)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: CircleAvatar(
                        backgroundColor: Colors.black54,
                        child: IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: 16,
                          ),
                          onPressed:
                              () => _confirmDelete(
                                context,
                                notifier,
                                isProfilePhoto: false,
                              ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // Profile Picture
          Positioned(
            bottom: 8,
            left: 16,
            child: GestureDetector(
              onTap: () => _pickImage(context, notifier, true),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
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
                              ? (kIsWeb
                                  ? MemoryImage(profile.profileImageBytes!)
                                  : FileImage(File(profile.profileImagePath!)))
                              : null,
                      onBackgroundImageError:
                          hasProfileImage
                              ? (exception, stackTrace) {
                                print(
                                  'Error loading profile picture: $exception',
                                );
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  notifier.deleteProfilePicture();
                                });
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
                  if (hasProfileImage)
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.white,
                        child: IconButton(
                          icon: const Icon(
                            Icons.edit,
                            color: Color(0xFF0077B5),
                            size: 16,
                          ),
                          onPressed: () => _pickImage(context, notifier, true),
                        ),
                      ),
                    ),
                  if (hasProfileImage)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.black54,
                        child: IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: 12,
                          ),
                          onPressed:
                              () => _confirmDelete(
                                context,
                                notifier,
                                isProfilePhoto: true,
                              ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileDetailsCard(
    BuildContext context,
    ProfileState profile,
    ProfileNotifier notifier,
    WidgetRef ref, // Add ref to access authUser
  ) {
    // Get authUser from the authProvider
    final authUser = ref.watch(auth.userProvider);

    // Use authUser as a fallback if profile name is empty
    final displayFirstName =
        authUser?.firstName?.isNotEmpty ?? false
            ? authUser!.firstName!
            : profile.firstName.isNotEmpty
            ? profile.firstName
            : authUser?.email?.split('@').first ??
                'user'; // Fallback to email prefix if no username

    final displayLastName =
        profile.lastName.isNotEmpty
            ? profile.lastName
            : (authUser?.lastName?.isNotEmpty ?? false)
            ? authUser!.lastName!
            : 'Name';
    final displayfullName =
        '${displayFirstName} ${displayLastName}'; // Combine first and last name
    final displayUserName =
        profile.userName.isNotEmpty
            ? profile.userName
            : (authUser?.userName?.isNotEmpty ?? false)
            ? authUser!.userName!
            : authUser?.email?.split('@').first ?? 'user';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Display full name (signed-up name) prominently
                      Text(
                        displayFirstName,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold, // added bold style
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile.email ?? authUser?.email ?? 'No email provided',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed:
                      () => _openEditProfileDialog(context, profile, notifier),
                ),
              ],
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
                  profile.location.isNotEmpty
                      ? profile.location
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
              profile.bio.isNotEmpty
                  ? profile.bio
                  : 'Add an about section to tell people about yourself.',
              style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
            ),
            const SizedBox(height: 16),
            _buildSectionTitle('Work Experience'),
            const SizedBox(height: 8),
            if (profile.workExperience?.isNotEmpty ?? false)
              ...profile.workExperience!.map(
                (exp) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    '${exp['position'] ?? 'Unknown Position'} at ${exp['companyName'] ?? 'Unknown Company'}\n${exp['startDate'] ?? ''} - ${exp['endDate'] ?? 'Present'}\n${exp['description'] ?? ''}',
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
            if (profile.education?.isNotEmpty ?? false)
              ...profile.education!.map(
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
                      if (edu['skills'] != null &&
                          (edu['skills'] as List).isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Wrap(
                            spacing: 4,
                            children:
                                (edu['skills'] as List)
                                    .map(
                                      (skill) => Chip(
                                        label: Text(skill.toString()),
                                        backgroundColor: const Color(
                                          0xFFF3F6F8,
                                        ),
                                        labelStyle: const TextStyle(
                                          fontSize: 12,
                                        ),
                                      ),
                                    )
                                    .toList(),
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
            Wrap(
              spacing: 8,
              children:
                  (profile.skills.isNotEmpty)
                      ? profile.skills
                          .map(
                            (skill) => Chip(
                              label: Text(
                                skill['name']?.toString() ?? 'Unknown Skill',
                              ),
                              backgroundColor: const Color(0xFFF3F6F8),
                              labelStyle: const TextStyle(
                                color: Color(0xFF666666),
                              ),
                            ),
                          )
                          .toList()
                      : [
                        const Text(
                          'No skills added.',
                          style: TextStyle(color: Color(0xFF666666)),
                        ),
                      ],
            ),
            const SizedBox(height: 16),
            _buildSectionTitle('Industry'),
            const SizedBox(height: 8),
            Text(
              profile.industry.isNotEmpty
                  ? profile.industry
                  : 'No industry provided',
              style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
            ),
          ],
        ),
      ),
    );
  }

  void _openEditProfileDialog(
    BuildContext context,
    ProfileState profile,
    ProfileNotifier notifier,
  ) {
    final _formKey = GlobalKey<FormState>();
    String firstName = profile.firstName;
    String lastName = profile.lastName;
    String userName = profile.userName;
    String bio = profile.bio ?? '';
    String location = profile.location;
    String industry = profile.industry;
    String workExperience =
        profile.workExperience
            ?.map((exp) {
              return '${exp['position'] ?? 'Unknown Position'} at ${exp['companyName'] ?? 'Unknown Company'}\n${exp['startDate'] ?? ''} - ${exp['endDate'] ?? 'Present'}\n${exp['description'] ?? ''}';
            })
            .join('\n\n') ??
        '';
    String education =
        profile.education
            ?.map((edu) {
              return '${edu['degree'] ?? 'No Degree'}, ${edu['school'] ?? 'No School'}\n${edu['startDate'] ?? ''} - ${edu['endDate'] ?? 'Present'}\n${edu['description'] ?? ''}';
            })
            .join('\n\n') ??
        '';
    List<String> skills =
        profile.skills.map((skill) => skill['name']?.toString() ?? '').toList();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: userName,
                    decoration: InputDecoration(labelText: 'Username'),
                    onChanged: (value) => userName = value,
                  ),
                  TextFormField(
                    initialValue: firstName,
                    decoration: const InputDecoration(labelText: 'First Name'),
                    onChanged: (value) => firstName = value,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your first name';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    initialValue: lastName,
                    decoration: const InputDecoration(labelText: 'Last Name'),
                    onChanged: (value) => lastName = value,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your last name';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    initialValue: bio,
                    decoration: const InputDecoration(labelText: 'Bio'),
                    onChanged: (value) => bio = value,
                    maxLines: 3,
                  ),
                  TextFormField(
                    initialValue: location,
                    decoration: const InputDecoration(labelText: 'Location'),
                    onChanged: (value) => location = value,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your location';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    initialValue: industry,
                    decoration: const InputDecoration(labelText: 'Industry'),
                    onChanged: (value) => industry = value,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your industry';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    initialValue: workExperience,
                    decoration: const InputDecoration(
                      labelText: 'Work Experience',
                    ),
                    onChanged: (value) => workExperience = value,
                    maxLines: 5,
                  ),
                  TextFormField(
                    initialValue: education,
                    decoration: const InputDecoration(labelText: 'Education'),
                    onChanged: (value) => education = value,
                    maxLines: 5,
                  ),
                  TextFormField(
                    initialValue: skills.join(', '),
                    decoration: const InputDecoration(
                      labelText: 'Skills (comma-separated)',
                    ),
                    onChanged:
                        (value) =>
                            skills =
                                value.split(',').map((s) => s.trim()).toList(),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  try {
                    List<Map<String, dynamic>> parsedWorkExperience =
                        workExperience.isNotEmpty
                            ? workExperience.split('\n\n').map((exp) {
                              final lines = exp.split('\n');
                              return {
                                'position': lines[0].split(' at ')[0],
                                'companyName':
                                    lines[0].split(' at ').length > 1
                                        ? lines[0].split(' at ')[1]
                                        : '',
                                'startDate':
                                    lines.length > 1
                                        ? lines[1].split(' - ')[0]
                                        : '',
                                'endDate':
                                    lines.length > 1
                                        ? (lines[1].split(' - ').length > 1
                                            ? lines[1].split(' - ')[1]
                                            : 'Present')
                                        : 'Present',
                                'description': lines.length > 2 ? lines[2] : '',
                              };
                            }).toList()
                            : [];

                    List<Map<String, dynamic>> parsedEducation =
                        education.isNotEmpty
                            ? education.split('\n\n').map((edu) {
                              final lines = edu.split('\n');
                              return {
                                'degree': lines[0].split(', ')[0],
                                'school':
                                    lines[0].split(', ').length > 1
                                        ? lines[0].split(', ')[1]
                                        : '',
                                'startDate':
                                    lines.length > 1
                                        ? lines[1].split(' - ')[0]
                                        : '',
                                'endDate':
                                    lines.length > 1
                                        ? (lines[1].split(' - ').length > 1
                                            ? lines[1].split(' - ')[1]
                                            : 'Present')
                                        : 'Present',
                                'description': lines.length > 2 ? lines[2] : '',
                              };
                            }).toList()
                            : [];

                    List<Map<String, dynamic>> parsedSkills =
                        skills.isNotEmpty
                            ? skills.map((skill) => {'name': skill}).toList()
                            : [];

                    await notifier.updateProfile(
                      userName: userName,
                      firstName: firstName,
                      lastName: lastName,
                      bio: bio,
                      location: location,
                      industry: industry,
                      workExperience: parsedWorkExperience,
                      skills: parsedSkills,
                    );

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Profile updated successfully'),
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to update profile: $e')),
                    );
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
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
  ProfileState profile,
  ProfileNotifier notifier,
) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF0077B5),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        onPressed: () {},
        child: const Text('Open to', style: TextStyle(fontSize: 16)),
      ),
      const SizedBox(width: 8),
      OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFF0077B5)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        onPressed: () {},
        child: const Text(
          'Add section',
          style: TextStyle(color: Color(0xFF0077B5), fontSize: 16),
        ),
      ),
      const SizedBox(width: 8),
      OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFF666666)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        onPressed: () {},
        child: const Text(
          'More',
          style: TextStyle(color: Color(0xFF666666), fontSize: 16),
        ),
      ),
    ],
  );
}

//   Future<void> _handleRequestAction(
//   BuildContext context,
//   WidgetRef ref,
//   Map<String, dynamic> request,
//   bool accept,
//   String toUserId,
//   String requestId,
// ) async {
//   try {
//     final notifier = ref.read(conn.connectionProvider.notifier);
//     if (accept) {
//       // Pass the correct arguments to the acceptRequest method
//       await notifier.acceptRequest(
//         request['from'], // fromUserId
//                  // toUserId
//              // requestId
//       );
//     } else {
//       // Call cancelRequest with appropriate arguments
//       await notifier.cancelRequest(request['id'], // fromUserId
//         toUserId,         // toUserId
//         );
//     }
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Request ${accept ? 'accepted' : 'rejected'}')),
//     );
//   } catch (e) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Failed to ${accept ? 'accept' : 'reject'} request: $e')),
//     );
//   }
// }

Widget _buildProfileStrengthIndicator(ProfileState profile) {
  final completeness = _calculateProfileCompleteness(profile);
  return Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Profile Strength',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0077B5),
            ),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: completeness,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0077B5)),
          ),
          const SizedBox(height: 8),
          Text(
            completeness < 0.3
                ? 'Beginner: Add more details to your profile.'
                : completeness < 0.7
                ? 'Intermediate: Almost there! Add skills and experience.'
                : 'All-Star: Your profile is complete!',
            style: const TextStyle(color: Color(0xFF666666)),
          ),
        ],
      ),
    ),
  );
}

double _calculateProfileCompleteness(ProfileState profile) {
  int totalFields = 6;
  int filledFields = 0;
  if (profile.firstName.isNotEmpty) filledFields++;
  if (profile.email?.isNotEmpty ?? false) filledFields++;
  if (profile.location.isNotEmpty) filledFields++;
  if (profile.workExperience?.isNotEmpty ?? false) filledFields++;
  if (profile.education?.isNotEmpty ?? false) filledFields++;
  if (profile.skills.isNotEmpty) filledFields++;
  return filledFields / totalFields;
}

Widget _buildResumeUpload(
  BuildContext context,
  ProfileNotifier notifier,
  ProfileState profile,
) {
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
          if (profile.resumePath != null || profile.resumeBytes != null) ...[
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: Text(
                profile.resumeName ??
                    (kIsWeb
                        ? 'Resume.pdf'
                        : profile.resumePath?.split('/').last ?? 'Resume.pdf'),
                style: const TextStyle(color: Color(0xFF666666)),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _confirmDeleteResume(context, notifier),
              ),
              onTap: () => _viewResume(context, profile),
            ),
            const SizedBox(height: 12),
          ],
          ElevatedButton.icon(
            icon: const Icon(Icons.upload, size: 18),
            label: Text(
              (profile.resumePath != null || profile.resumeBytes != null)
                  ? 'Replace Resume'
                  : 'Upload Resume',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0077B5),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            onPressed: () => _pickResume(context, notifier),
          ),
          const SizedBox(height: 8),
          const Text(
            'Supported format: .pdf (max 5MB)',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

Widget _buildCertificationsSection(
  BuildContext context,
  ProfileState profile,
  ProfileNotifier notifier,
) {
  return Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Certifications',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0077B5),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add, color: Color(0xFF0077B5)),
                onPressed: () => _showAddCertificationDialog(context, notifier),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (profile.certifications.isEmpty)
            const Text(
              'No certifications added yet',
              style: TextStyle(color: Color(0xFF666666)),
            )
          else
            Column(
              children:
                  profile.certifications
                      .map(
                        (cert) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cert.name,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF0077B5),
                                      ),
                                    ),
                                    Text(
                                      '${cert.issuedBy}\nIssued: ${cert.issueDate}${cert.expirationDate != null ? ' • Expires: ${cert.expirationDate}' : ''}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF666666),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed:
                                    () => _confirmDeleteCertification(
                                      context,
                                      notifier,
                                      cert.id, // Now accepts String?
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

Future<void> _confirmDeleteCertification(
  BuildContext context,
  ProfileNotifier notifier,
  String? certId, // Changed to String? to match cert.id type
) async {
  // Simulate a timing issue by delaying the delete operation
  await Future.delayed(const Duration(seconds: 2));

  // Introduce a race condition by simulating another operation (e.g., fetching certifications)
  Future<void> simulateConcurrentOperation() async {
    await Future.delayed(const Duration(milliseconds: 500));
    throw Exception(
      'Concurrent operation failed: Certifications are being updated',
    );
  }

  try {
    // Simulate a concurrent operation that might fail
    await Future.wait([
      simulateConcurrentOperation(),
      Future(() async {
        if (certId == null) {
          throw Exception('Invalid certification ID: ID is null');
        }
        // Simulate a failure for certain IDs (e.g., if ID starts with "temp")
        if (certId.startsWith('temp')) {
          throw Exception('Cannot delete temporary certification: $certId');
        }
        await notifier.deleteCertification(certId);
      }),
    ]);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Certification deleted successfully')),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to delete certification: $e')),
    );
    rethrow; // Ensure the exception is thrown as requested
  }
}

Widget _buildSuggestedForYou(
  BuildContext context,
  ProfileState profile,
  ProfileNotifier notifier,
) {
  return Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Suggested for you',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0077B5),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Add a summary to tell people about yourself',
            style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: TextEditingController(text: profile.bio),
            decoration: InputDecoration(
              hintText: 'Write your summary here',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            maxLines: 5,
            onChanged: (value) => notifier.updateProfile(bio: value),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              if (profile.bio.isNotEmpty) {
                notifier.updateProfile(bio: profile.bio);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Summary saved')));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0077B5),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: const Text('Save Summary'),
          ),
        ],
      ),
    ),
  );
}

Widget _buildExperienceSection(
  BuildContext context,
  ProfileState profile,
  ProfileNotifier notifier,
) {
  return Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Experience',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0077B5),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add, color: Color(0xFF0077B5)),
                onPressed: () => showAddExperienceForm(context, notifier),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (profile.workExperience?.isEmpty ?? true)
            const Text(
              'No experience added yet',
              style: TextStyle(color: Color(0xFF666666)),
            )
          else
            Column(
              children:
                  profile.workExperience!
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
                                '${exp['duration'] ?? ''}\n${exp['description'] ?? ''}',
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

Widget _buildEducationSection(
  BuildContext context,
  ProfileState profile,
  ProfileNotifier notifier,
) {
  return Padding(
    padding: const EdgeInsets.all(16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Education',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => showAddEducationForm(context, notifier),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (profile.education?.isEmpty ?? true)
          const Text('No education added yet')
        else
          ...profile.education!.map(
            (edu) => EducationCard(
              education: edu,
              onEdit: () => showEditEducationForm(context, notifier, edu),
              onDelete: () async {
                try {
                  await notifier.deleteEducation(edu['id']);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Education deleted successfully'),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to delete education: $e')),
                  );
                }
              },
            ),
          ),
      ],
    ),
  );
}

Widget _buildSkillsSection(
  BuildContext context,
  ProfileState profile,
  ProfileNotifier notifier,
) {
  final TextEditingController skillController = TextEditingController();
  final ValueNotifier<bool> isLoading = ValueNotifier(false);
  final ValueNotifier<String?> selectedSkill = ValueNotifier(null);

  return Consumer(
    builder: (context, ref, child) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Skills',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (profile.profileVisibility != 'Private')
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder:
                            (context) => AlertDialog(
                              title: const Text('Add Skill'),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ValueListenableBuilder<String?>(
                                    valueListenable: selectedSkill,
                                    builder: (context, value, child) {
                                      return DropdownButton<String>(
                                        hint: const Text(
                                          'Select a suggested skill',
                                        ),
                                        value: value,
                                        isExpanded: true,
                                        items:
                                            ProfileNotifier.suggestedSkills
                                                .map(
                                                  (skill) => DropdownMenuItem(
                                                    value: skill,
                                                    child: Text(skill),
                                                  ),
                                                )
                                                .toList(),
                                        onChanged: (newValue) {
                                          selectedSkill.value = newValue;
                                          skillController.text = newValue ?? '';
                                        },
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: skillController,
                                    decoration: const InputDecoration(
                                      labelText: 'Or enter a skill',
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancel'),
                                ),
                                ValueListenableBuilder<bool>(
                                  valueListenable: isLoading,
                                  builder: (context, loading, child) {
                                    return ElevatedButton(
                                      onPressed:
                                          loading
                                              ? null
                                              : () async {
                                                final skill =
                                                    skillController.text.trim();
                                                if (skill.isEmpty) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'Please enter a skill',
                                                      ),
                                                    ),
                                                  );
                                                  return;
                                                }
                                                isLoading.value = true;
                                                try {
                                                  await notifier.addSkill(
                                                    skill,
                                                  );
                                                  Navigator.pop(context);
                                                  skillController.clear();
                                                  selectedSkill.value = null;
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Skill "$skill" added',
                                                      ),
                                                    ),
                                                  );
                                                } catch (_) {
                                                  // Handle specific cases without showing raw exception
                                                  if (profile.skills.any(
                                                    (s) =>
                                                        s['skill']
                                                            .toLowerCase() ==
                                                        skill.toLowerCase(),
                                                  )) {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                          'Skill "$skill" already exists',
                                                        ),
                                                      ),
                                                    );
                                                  } else {
                                                    ScaffoldMessenger.of(
                                                      context,
                                                    ).showSnackBar(
                                                      const SnackBar(
                                                        content: Text(
                                                          'Failed to add skill. Please try again.',
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                } finally {
                                                  isLoading.value = false;
                                                }
                                              },
                                      child:
                                          loading
                                              ? const CircularProgressIndicator()
                                              : const Text('Add'),
                                    );
                                  },
                                ),
                              ],
                            ),
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              runSpacing: 8.0,
              children:
                  profile.skills.isEmpty
                      ? [const Text('No skills added')]
                      : profile.skills.map((skill) {
                        return Chip(
                          label: Text(skill['skill']),
                          deleteIcon:
                              profile.profileVisibility == 'Private'
                                  ? null
                                  : const Icon(Icons.close, size: 18),
                          onDeleted:
                              profile.profileVisibility == 'Private'
                                  ? null
                                  : () async {
                                    isLoading.value = true;
                                    try {
                                      await notifier.deleteSkill(skill['id']);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Skill "${skill['skill']}" deleted',
                                          ),
                                        ),
                                      );
                                    } catch (_) {
                                      // Avoid showing raw exception
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Failed to delete skill. Please try again.',
                                          ),
                                        ),
                                      );
                                    } finally {
                                      isLoading.value = false;
                                    }
                                  },
                        );
                      }).toList(),
            ),
          ],
        ),
      );
    },
  );
}

Widget _buildAnalytics(ProfileState profile) {
  return Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: AnalyticsCard(
        profileViews: profile.profileVisits ?? 500,
        postImpressions: 7,
        searchAppearances: 10,
        onShowAllAnalyticsPressed: () => print('Show all analytics pressed'),
      ),
    ),
  );
}

Widget _buildActivity() {
  return Card(
    elevation: 2,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Activity(
        followers: 2,
        onCreatePostPressed: () => print('Lua post button pressed'),
        onShowAllActivityPressed: () => print('Show all activity pressed'),
      ),
    ),
  );
}

// Future<void> _confirmDeleteCertification(
//   BuildContext context,
//   ProfileNotifier notifier,
//   String certificationId,
// ) async {
//   final bool? confirm = await showDialog<bool>(
//     context: context,
//     builder:
//         (context) => AlertDialog(
//           title: const Text('Delete Certification'),
//           content: const Text(
//             'Are you sure you want to delete this certification?',
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(false),
//               child: const Text('Cancel'),
//             ),
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(true),
//               child: const Text('Delete', style: TextStyle(color: Colors.red)),
//             ),
//           ],
//         ),
//   );

//   if (confirm == true) {
//     try {
//       await notifier.deleteCertification(certificationId);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('Certification deleted')));
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Error: $e')));
//     }
//   }
// }

Future<void> _showAddCertificationDialog(
  BuildContext context,
  ProfileNotifier notifier,
) async {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _issuedByController = TextEditingController();
  final _issueDateController = TextEditingController();
  final _expirationDateController = TextEditingController();
  DateTime? _issueDate;
  DateTime? _expirationDate;

  Future<void> _selectDate(BuildContext context, bool isIssueDate) async {
    final initialDate =
        isIssueDate ? DateTime.now() : (_issueDate ?? DateTime.now());
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      if (isIssueDate) {
        _issueDate = pickedDate;
        _issueDateController.text = "${pickedDate.toLocal()}".split(' ')[0];
      } else {
        _expirationDate = pickedDate;
        _expirationDateController.text =
            "${pickedDate.toLocal()}".split(' ')[0];
      }
    }
  }

  await showDialog(
    context: context,
    builder:
        (context) => AlertDialog(
          title: const Text('Add Certification'),
          content: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Certification Name*',
                      border: OutlineInputBorder(),
                    ),
                    validator:
                        (value) => value!.isEmpty ? 'Required field' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _issuedByController,
                    decoration: const InputDecoration(
                      labelText: 'Issuing Organization*',
                      border: OutlineInputBorder(),
                    ),
                    validator:
                        (value) => value!.isEmpty ? 'Required field' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _issueDateController,
                    decoration: InputDecoration(
                      labelText: 'Issue Date*',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () => _selectDate(context, true),
                      ),
                    ),
                    readOnly: true,
                    validator:
                        (value) => value!.isEmpty ? 'Please select date' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _expirationDateController,
                    decoration: InputDecoration(
                      labelText: 'Expiration Date',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () => _selectDate(context, false),
                      ),
                    ),
                    readOnly: true,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  try {
                    final certification = CertificationModel(
                      name: _nameController.text.trim(),
                      issuedBy: _issuedByController.text.trim(),
                      issueDate: _issueDate!,
                      expirationDate: _expirationDate,
                    );

                    await notifier.addCertification(certification);

                    if (context.mounted) {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Certification added successfully!'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  } on FormatException catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Date format error: ${e.message}'),
                      ),
                    );
                  } on Exception catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Error: ${e.toString().replaceAll('Exception: ', '')}',
                        ),
                      ),
                    );
                  }
                }
              },
              child: const Text('SAVE'),
            ),
          ],
        ),
  );

  // Clean up controllers
  _nameController.dispose();
  _issuedByController.dispose();
  _issueDateController.dispose();
  _expirationDateController.dispose();
}

void showAddExperienceForm(BuildContext context, ProfileNotifier notifier) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: SingleChildScrollView(
          child: ExperienceForm(
            onSave: (
              position,
              companyName,
              startDate,
              endDate,
              description,
              currentJob,
              skills,
              location,
            ) async {
              final data = {
                'position': position,
                'companyName': companyName,
                'startDate': startDate,
                'endDate': endDate,
                'description': description,
                'location': location,
                'currentJob': currentJob,
                'skills': skills,
              };
              try {
                // Assuming notifier.addExperience can handle the raw map
                await notifier.addExperience(data);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Experience added successfully'),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to add experience: $e')),
                );
              }
            },
          ),
        ),
      );
    },
  );
}

void showEditExperienceForm(
  BuildContext context,
  ProfileNotifier notifier,
  ExperienceModel experience,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: SingleChildScrollView(
          child: ExperienceForm(
            existingExperience: experience.toJson(),
            onSave: (
              position,
              companyName,
              startDate,
              endDate,
              description,
              currentJob,
              skills,
              location,
            ) async {
              final updatedData = {
                'position': position,
                'companyName': companyName,
                'startDate': startDate,
                'endDate': endDate,
                'description': description,
                'location': location,
                'currentJob': currentJob,
                'skills': skills,
              };
              try {
                await notifier.updateExperience(
                  experience.id!,
                  updatedData,
                ); // Changed from existingExperience.id to experience.id
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Experience updated successfully'),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to update experience: $e')),
                );
              }
            },
          ),
        ),
      );
    },
  );
}

void _showEditEducationForm(
  BuildContext context,
  ProfileNotifier notifier,
  Map<String, dynamic> education,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: SingleChildScrollView(
          child: EducationForm(
            onSave: (
              String school,
              String degree,
              String startDate,
              String? endDate,
              List<String> skills,
            ) {
              final updatedEducation = {
                ...education,
                'school': school,
                'degree': degree,
                'startDate': startDate,
                'endDate': endDate,
                'skills': skills,
              };
              notifier.updateEducation(education['id'], updatedEducation);
              Navigator.pop(context);
            },
          ),
        ),
      );
    },
  );
}

void _showAddSkillsForm(BuildContext context, ProfileNotifier notifier) {
  final TextEditingController skillController = TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Add New Skill',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0077B5),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: skillController,
                decoration: InputDecoration(
                  labelText: 'Enter skill name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onSubmitted: (value) => _addSkill(value, notifier, context),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: Color(0xFF666666)),
                    ),
                  ),
                  ElevatedButton(
                    onPressed:
                        () =>
                            _addSkill(skillController.text, notifier, context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0077B5),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: const Text('Add Skill'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Suggested Skills',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0077B5),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children:
                    ProfileNotifier.suggestedSkills
                        .where(
                          (skill) =>
                              !notifier.state.skills.any(
                                (s) =>
                                    s['skill']?.toString().toLowerCase() ==
                                    skill.toLowerCase(),
                              ),
                        )
                        .map(
                          (skill) => ActionChip(
                            label: Text(skill),
                            backgroundColor: const Color(0xFFF3F6F8),
                            onPressed:
                                () => _addSkill(skill, notifier, context),
                          ),
                        )
                        .toList(),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      );
    },
  );
}

void _addSkill(String skill, ProfileNotifier notifier, BuildContext context) {
  final trimmedSkill = skill.trim();
  if (trimmedSkill.isEmpty) return;

  final lowerSkill = trimmedSkill.toLowerCase();
  final skillExists = notifier.state.skills.any(
    (s) => s['skill']?.toString().toLowerCase() == lowerSkill,
  );

  if (!skillExists) {
    notifier
        .addSkill(trimmedSkill)
        .then((_) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Skill "$trimmedSkill" added')),
          );
        })
        .catchError((e) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Failed to add skill: $e')));
        });
  } else {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('This skill already exists')));
  }
}

Future<void> _confirmDelete(
  BuildContext context,
  ProfileNotifier notifier, {
  required bool isProfilePhoto,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder:
        (context) => AlertDialog(
          title: const Text('Confirm Delete'),
          content: Text(
            'Are you sure you want to delete your ${isProfilePhoto ? "profile" : "cover"} photo?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
  );

  if (confirmed == true) {
    try {
      if (isProfilePhoto) {
        await notifier.deleteProfilePicture();
      } else {
        // Handle cover photo deletion
        notifier.state = notifier.state.copyWith(
          coverImagePath: null,
          coverImageBytes: null,
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image deleted successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete image: $e')));
    }
  }
}

Future<void> _confirmDeleteResume(
  BuildContext context,
  ProfileNotifier notifier,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder:
        (context) => AlertDialog(
          title: const Text('Confirm Delete'),
          content: const Text('Are you sure you want to delete your resume?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
  );

  if (confirmed == true) {
    try {
      await notifier.deleteResume();
      notifier.state.copyWith(
        resumePath: null,
        resumeBytes: null,
        resumeName: null,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Resume deleted')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete resume: ${e.toString()}')),
        );
      }
    }
  }
}

Future<void> _pickImage(
  BuildContext context,
  ProfileNotifier notifier,
  bool isProfilePhoto,
) async {
  try {
    // Check if the context is still mounted before showing dialogs
    bool isContextValid() {
      return Navigator.of(context, rootNavigator: true).mounted;
    }

    if (!kIsWeb) {
      if (Platform.isAndroid) {
        // Handle Android permissions
        if (await Permission.photos.isGranted) {
          // Permission already granted
        } else {
          final status = await Permission.photos.request();
          if (!status.isGranted) {
            print('Photos permission denied');
            if (isContextValid()) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Photo library access is required to select images',
                  ),
                ),
              );
            }
            return;
          }
        }
      } else if (Platform.isIOS) {
        // Handle iOS permissions
        final status = await Permission.photos.status;
        if (status.isDenied) {
          final newStatus = await Permission.photos.request();
          if (!newStatus.isGranted) {
            print('Photos permission denied');
            if (isContextValid()) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Photo library access is required to select images',
                  ),
                ),
              );
            }
            return;
          }
        } else if (status.isPermanentlyDenied) {
          // Guide user to app settings
          print('Photos permission permanently denied');
          if (isContextValid()) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  'Photo access is permanently denied. Please enable it in app settings.',
                ),
                action: SnackBarAction(
                  label: 'Settings',
                  onPressed: () => openAppSettings(),
                ),
              ),
            );
          }
          return;
        }
      }
    }

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      final fileName = pickedFile.name;

      print('Picked image: $fileName, bytes length: ${bytes.length}');

      if (isProfilePhoto) {
        await notifier.uploadProfilePicture(bytes, fileName);
      } else {
        if (kIsWeb) {
          notifier.state = notifier.state.copyWith(
            coverImageBytes: bytes,
            coverImagePath: null,
          );
          print(
            'Cover image updated (web): bytes length: ${notifier.state.coverImageBytes?.length}',
          );
        } else {
          final tempDir = await getTemporaryDirectory();
          final file = File('${tempDir.path}/$fileName');
          await file.writeAsBytes(bytes);
          notifier.state = notifier.state.copyWith(
            coverImagePath: file.path,
            coverImageBytes: null,
          );
          print(
            'Cover image updated (mobile): path: ${notifier.state.coverImagePath}',
          );
        }
      }

      if (isContextValid()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image updated successfully')),
        );
      }
    } else {
      print('No image picked');
    }
  } catch (e) {
    print('Error picking image: $e');
  }
}

Future<void> _pickResume(BuildContext context, ProfileNotifier notifier) async {
  try {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );

    if (result != null) {
      final file = result.files.single;

      if (file.size > 5 * 1024 * 1024) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File size must be less than 5MB')),
        );
        return;
      }

      await notifier.uploadResume(file.bytes!, file.name);
      notifier.state.copyWith(
        resumeBytes: file.bytes,
        resumePath: file.path,
        resumeName: file.name,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Resume uploaded successfully')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error uploading resume: ${e.toString()}')),
    );
  }
}

Future<void> _viewResume(BuildContext context, ProfileState state) async {
  try {
    if (state.resumeBytes == null && state.resumePath == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No resume available')));
      return;
    }

    if (kIsWeb) {
      final blob = html.Blob([state.resumeBytes!]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', state.resumeName ?? 'resume.pdf')
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      if (state.resumePath != null) {
        await OpenFile.open(state.resumePath!);
      } else if (state.resumeBytes != null) {
        final tempDir = await getTemporaryDirectory();
        final tempFile = File(
          '${tempDir.path}/${state.resumeName ?? 'resume.pdf'}',
        );
        await tempFile.writeAsBytes(state.resumeBytes!);
        await OpenFile.open(tempFile.path);
      }
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error opening resume: ${e.toString()}')),
    );
  }
}

void _openProfileSettings(
  BuildContext context,
  ProfileNotifier profileNotifier,
  String currentUserId,
) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Consumer(
        builder: (context, ref, child) {
          return AlertDialog(
            title: const Text('Profile Settings'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Privacy Settings Section
                const Text(
                  'Privacy Settings:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                DropdownButton<String>(
                  value: profileNotifier.state.profileVisibility,
                  onChanged: (String? newValue) async {
                    try {
                      await profileNotifier.updateVisibility(newValue!);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Privacy set to $newValue'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                        Navigator.of(context).pop();
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Failed to update privacy: ${e.toString()}',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    }
                  },
                  items:
                      <String>[
                        'Public',
                        'Private',
                        'Connections Only',
                      ].map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                ),
                const SizedBox(height: 16),

                // Connection Requests Section
                const Text(
                  'Connection Settings:',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      bool newValue =
                          !profileNotifier.state.allowConnectionRequests;
                      await profileNotifier.updateConnectionRequestSettings(
                        newValue,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              newValue
                                  ? 'Connection requests enabled'
                                  : 'Connection requests disabled',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Failed to update setting: ${e.toString()}',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        profileNotifier.state.allowConnectionRequests
                            ? Colors.red[400]
                            : Colors.green[400],
                  ),
                  child: Text(
                    profileNotifier.state.allowConnectionRequests
                        ? 'Disable Connection Requests'
                        : 'Enable Connection Requests',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    },
  );
}
