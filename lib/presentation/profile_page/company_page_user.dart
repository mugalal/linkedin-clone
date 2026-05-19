import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:project/core/models/updatecompany_model.dart';

import 'package:project/model/job_action.dart';
import 'package:project/provider/company_provider.dart';
import 'package:project/widgets/company_update_card.dart';
import 'package:project/widgets/people_also_viewed.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';
import 'package:project/jobs_hiring/presentation/widgets/JobPostingCard.dart';
import 'package:project/model/follower.dart';
import 'package:logger/logger.dart';

class CompanyProfilePage extends ConsumerStatefulWidget {
  final String companyId;
  final String token;
  final String userId;

  const CompanyProfilePage({
    required this.companyId,
    required this.token,
    required this.userId,
    super.key,
  });

  @override
  _CompanyProfilePageState createState() => _CompanyProfilePageState();
}

class _CompanyProfilePageState extends ConsumerState<CompanyProfilePage> {
  bool _hasFetchedProfile = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = ref.read(companyViewProvider);
    if (!_hasFetchedProfile &&
        (!state.hasProfile || state.companyId != widget.companyId)) {
      Future(() async {
        await ref
            .read(companyViewProvider.notifier)
            .fetchCompanyProfile(widget.companyId, widget.token);
        if (mounted) {
          setState(() {
            _hasFetchedProfile = true;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(companyViewProvider);
    final logger = Logger();

    logger.i(
      'CompanyProfilePage: build called for companyId: ${widget.companyId}, hasProfile: ${state.hasProfile}',
    );

    if (state.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!state.hasProfile || state.companyId != widget.companyId) {
      return const Scaffold(
        body: Center(child: Text('No company profile found')),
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
            logger.i('CompanyProfilePage: Navigating back');
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            Image.network(
              'https://upload.wikimedia.org/wikipedia/commons/c/ca/LinkedIn_logo_initials.png',
              width: 32,
              errorBuilder: (context, error, stackTrace) {
                logger.e(
                  'CompanyProfilePage: Error loading LinkedIn logo: $error',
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
                enabled: false,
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
                      logger.i('CompanyProfilePage: Navigating to home');
                      Navigator.pushNamed(context, '/home');
                    },
                  ),
                ]
                : [
                  IconButton(
                    icon: const Icon(Icons.people, color: Color(0xFF333333)),
                    onPressed: () {
                      logger.i('CompanyProfilePage: People pressed');
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.work, color: Color(0xFF333333)),
                    onPressed: () {
                      logger.i('CompanyProfilePage: Work pressed');
                    },
                  ),
                ],
      ),
      body:
          MediaQuery.of(context).size.width < 600
              ? _buildMobileLayout(context, state)
              : _buildDesktopLayout(context, state),
    );
  }

  Widget _buildMobileLayout(BuildContext context, CompanyViewState state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildComCoverPhoto(context, state),
          const SizedBox(height: 12),
          _buildCompanyLogo(context, state),
          const SizedBox(height: 32),
          _buildCompanyDetailsCard(context, state),
          const SizedBox(height: 12),
          _buildJobPostings(context, state),
          const SizedBox(height: 12),
          _buildCompanyUpdates(context, state),
          const SizedBox(height: 12),
          _buildSuggestedForYou(context, state),
          const SizedBox(height: 12),
          const PagesAlsoViewedWidget(),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, CompanyViewState state) {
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
                    child: _buildCompanyLogo(context, state),
                  ),
                ),
                const SizedBox(height: 32),
                _buildCompanyDetailsCard(context, state),
                const SizedBox(height: 20),
                _buildJobPostings(context, state),
                const SizedBox(height: 20),
                _buildCompanyUpdates(context, state),
                const SizedBox(height: 20),
                _buildSuggestedForYou(context, state),
                const SizedBox(height: 20),
                const PagesAlsoViewedWidget(),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: Container(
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
                  style: const TextStyle(
                    color: Color(0xFF666666),
                    fontSize: 14,
                  ),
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
                  style: const TextStyle(
                    color: Color(0xFF666666),
                    fontSize: 14,
                  ),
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
                  style: const TextStyle(
                    color: Color(0xFF666666),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildComCoverPhoto(BuildContext context, CompanyViewState state) {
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

  Widget _buildCompanyLogo(BuildContext context, CompanyViewState state) {
    final hasProfileImage = state.logoUrl != null && state.logoUrl!.isNotEmpty;
    final initial = state.companyName.isNotEmpty ? state.companyName[0] : '?';

    return Align(
      alignment: Alignment.centerLeft,
      child: CircleAvatar(
        radius: 60,
        backgroundColor: const Color(0xFFECEFF1),
        backgroundImage: hasProfileImage ? NetworkImage(state.logoUrl!) : null,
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
    );
  }

  Widget _buildCompanyDetailsCard(
    BuildContext context,
    CompanyViewState state,
  ) {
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
          ],
        ),
      ),
    );
  }

  Widget _buildJobPostings(BuildContext context, CompanyViewState state) {
    return Builder(
      builder: (context) {
        return Column(
          children:
              state.jobPostings
                  .map(
                    (job) => JobPostingCard(
                      key: ValueKey(job.id),
                      id: job.id ?? '',
                      title: job.title ?? 'No title',
                      description: job.description ?? 'No description',
                      location: job.location ?? 'No location',
                      employmentType: job.employmentType ?? 'Not specified',
                      salary: job.salary,
                      experienceLevel: job.experienceLevel ?? '',
                      isActive: job.isActive,
                      companyId: job.companyId ?? 'Not specified',
                      companyName: job.companyName ?? state.companyName,
                      createdAt: job.createdAt ?? DateTime.now(),
                      onViewApplications: () {},
                      jobActions: const JobActions(),
                      token: widget.token,
                    ),
                  )
                  .toList(),
        );
      },
    );
  }

  Widget _buildCompanyUpdates(BuildContext context, CompanyViewState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Text(
            'Company Updates',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF333333),
            ),
          ),
        ),
        if (state.companyUpdates.isEmpty)
          const Text(
            'No updates available',
            style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
          ),
        if (state.companyUpdates.isNotEmpty)
          Column(
            children:
                state.companyUpdates
                    .map(
                      (update) => CompanyUpdateCard(
                        update: CompanyUpdateModel(
                          id: update.id,
                          companyId: update.companyId,
                          title: update.title,
                          content: update.content,
                          createdAt: update.createdAt,
                          mediaUrl: update.mediaUrl,
                        ),
                        companyLogoUrl:
                            state.logoUrl ?? 'https://via.placeholder.com/48',
                        companyName: state.companyName,
                        token: widget.token,
                        userId: widget.userId,
                      ),
                    )
                    .toList(),
          ),
      ],
    );
  }

  Widget _buildSuggestedForYou(BuildContext context, CompanyViewState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!, width: 1),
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
            Text(
              state.description.isNotEmpty
                  ? state.description
                  : 'No summary available',
              style: const TextStyle(fontSize: 14, color: Color(0xFF666666)),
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
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not launch website')));
    }
  }
}
