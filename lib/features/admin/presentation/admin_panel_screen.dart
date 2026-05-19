import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/admin_provider.dart';

class AdminPanelScreen extends ConsumerStatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  ConsumerState<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends ConsumerState<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedTimeRange = 'daily';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(adminProvider.notifier).fetchReports();
      ref.read(adminProvider.notifier).fetchJobs();
      ref.read(adminProvider.notifier).fetchFlaggedJobs();
      ref.read(adminProvider.notifier).fetchAnalytics();
      ref
          .read(adminProvider.notifier)
          .fetchPlatformOverview(_selectedTimeRange);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Reports'),
            Tab(text: 'Jobs'),
            Tab(text: 'Analytics'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildReportsTab(adminState),
          _buildJobsTab(adminState),
          _buildAnalyticsTab(adminState),
        ],
      ),
    );
  }

  Widget _buildReportsTab(AdminState state) {
    if (state.isLoadingReports || state.isLoadingAnalytics) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: ${state.error}'),
            ElevatedButton(
              onPressed: () => ref.read(adminProvider.notifier).fetchReports(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Reported Content',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          if (state.reports.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'No reports available.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.reports.length,
              itemBuilder: (context, index) {
                final report = state.reports[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    title: Text('Report ID: ${report.reportId}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Content Type: ${report.contentType}'),
                        Text('Content ID: ${report.contentId}'),
                        Text('Reported By: ${report.reportedBy}'),
                        Text('Status: ${report.status}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.check, color: Colors.green),
                          onPressed:
                              report.status == 'pending'
                                  ? () {
                                    ref
                                        .read(adminProvider.notifier)
                                        .resolveReport(report.reportId);
                                  }
                                  : null,
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            ref
                                .read(adminProvider.notifier)
                                .deleteContent(
                                  report.contentId,
                                  report.contentType,
                                );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Most Reported Content',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          if (state.mostReportedContent.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'No most reported content available.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.mostReportedContent.length,
              itemBuilder: (context, index) {
                final content = state.mostReportedContent[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    title: Text('Content ID: ${content.contentId}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Type: ${content.type}'),
                        Text('Report Count: ${content.reportCount}'),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildJobsTab(AdminState state) {
    if (state.isLoadingJobs || state.isLoadingFlaggedJobs) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: ${state.error}'),
            ElevatedButton(
              onPressed: () => ref.read(adminProvider.notifier).fetchJobs(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'All Job Listings',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          if (state.jobs.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'No job listings available.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.jobs.length,
              itemBuilder: (context, index) {
                final job = state.jobs[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    title: Text('${job.title} at ${job.companyName}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Location: ${job.location}'),
                        Text('Employment Type: ${job.employmentType}'),
                        Text('Workplace Type: ${job.workplaceType}'),
                        Text('Experience Level: ${job.experienceLevel}'),
                        Text('Posted: ${job.postedAt}'),
                        Text('Expires: ${job.expiresAt}'),
                        if (job.status != null) Text('Status: ${job.status}'),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        ref.read(adminProvider.notifier).deleteJob(job.id);
                      },
                    ),
                  ),
                );
              },
            ),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Flagged Job Listings',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          if (state.flaggedJobs.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'No flagged job listings available.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.flaggedJobs.length,
              itemBuilder: (context, index) {
                final job = state.flaggedJobs[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    title: Text('${job.title} at ${job.companyName}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Location: ${job.location}'),
                        Text('Employment Type: ${job.employmentType}'),
                        Text('Status: ${job.status}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.check, color: Colors.green),
                          onPressed: () {
                            ref
                                .read(adminProvider.notifier)
                                .updateJobStatus(job.id, 'Approved');
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () {
                            ref
                                .read(adminProvider.notifier)
                                .updateJobStatus(job.id, 'Rejected');
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            ref.read(adminProvider.notifier).deleteJob(job.id);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab(AdminState state) {
    if (state.isLoadingAnalytics || state.isLoadingPlatformOverview) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: ${state.error}'),
            ElevatedButton(
              onPressed:
                  () => ref
                      .read(adminProvider.notifier)
                      .fetchPlatformOverview(_selectedTimeRange),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Platform Analytics',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Select Time Range:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                DropdownButton<String>(
                  value: _selectedTimeRange,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedTimeRange = value;
                      });
                      ref
                          .read(adminProvider.notifier)
                          .fetchPlatformOverview(value);
                    }
                  },
                  items: const [
                    DropdownMenuItem(value: 'daily', child: Text('Daily')),
                    DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                    DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                  ],
                  underline: Container(
                    height: 2,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ],
            ),
          ),
          if (state.platformOverview == null ||
              (state.platformOverview!.newUsers == 0 &&
                  state.platformOverview!.newJobListings == 0 &&
                  state.platformOverview!.newPosts == 0))
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'No platform overview analytics available.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          else if (state.platformOverview != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Overview for ${_selectedTimeRange[0].toUpperCase() + _selectedTimeRange.substring(1)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey,
                        ),
                      ),
                      const Divider(height: 24),
                      _buildAnalyticsRow(
                        icon: Icons.person_add,
                        label: 'New Users',
                        value: state.platformOverview!.newUsers ?? 0,
                        color: Colors.green,
                      ),
                      const SizedBox(height: 12),
                      _buildAnalyticsRow(
                        icon: Icons.work,
                        label: 'New Job Listings',
                        value: state.platformOverview!.newJobListings,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 12),
                      _buildAnalyticsRow(
                        icon: Icons.post_add,
                        label: 'New Posts',
                        value: state.platformOverview!.newPosts,
                        color: Colors.orange,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Job Statistics',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          if (state.jobStatistics == null ||
              (state.jobStatistics!.totalJobs == 0 &&
                  state.jobStatistics!.approvedJobs == 0 &&
                  state.jobStatistics!.pendingJobs == 0 &&
                  state.jobStatistics!.rejectedJobs == 0 &&
                  state.jobStatistics!.flaggedJobs == 0))
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'No job statistics available.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          else if (state.jobStatistics != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Job Statistics',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey,
                        ),
                      ),
                      const Divider(height: 24),
                      _buildAnalyticsRow(
                        icon: Icons.work_outline,
                        label: 'Total Jobs',
                        value: state.jobStatistics!.totalJobs,
                        color: Colors.purple,
                      ),
                      const SizedBox(height: 12),
                      _buildAnalyticsRow(
                        icon: Icons.check_circle,
                        label: 'Approved Jobs',
                        value: state.jobStatistics!.approvedJobs,
                        color: Colors.green,
                      ),
                      const SizedBox(height: 12),
                      _buildAnalyticsRow(
                        icon: Icons.pending,
                        label: 'Pending Jobs',
                        value: state.jobStatistics!.pendingJobs,
                        color: Colors.yellow[700]!,
                      ),
                      const SizedBox(height: 12),
                      _buildAnalyticsRow(
                        icon: Icons.cancel,
                        label: 'Rejected Jobs',
                        value: state.jobStatistics!.rejectedJobs,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      _buildAnalyticsRow(
                        icon: Icons.flag,
                        label: 'Flagged Jobs',
                        value: state.jobStatistics!.flaggedJobs,
                        color: Colors.orange,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'User Statistics',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          if (state.userStatistics == null ||
              (state.userStatistics!.totalUsers == 0 &&
                  state.userStatistics!.activeUsers == 0 &&
                  state.userStatistics!.suspendedUsers == 0))
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'No user statistics available.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          else if (state.userStatistics != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'User Statistics',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey,
                        ),
                      ),
                      const Divider(height: 24),
                      _buildAnalyticsRow(
                        icon: Icons.people,
                        label: 'Total Users',
                        value: state.userStatistics!.totalUsers,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 12),
                      _buildAnalyticsRow(
                        icon: Icons.person,
                        label: 'Active Users',
                        value: state.userStatistics!.activeUsers,
                        color: Colors.green,
                      ),
                      const SizedBox(height: 12),
                      _buildAnalyticsRow(
                        icon: Icons.block,
                        label: 'Suspended Users',
                        value: state.userStatistics!.suspendedUsers,
                        color: Colors.red,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsRow({
    required IconData icon,
    required String label,
    required int value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$value',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
