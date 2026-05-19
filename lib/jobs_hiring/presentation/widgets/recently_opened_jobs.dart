import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/jobs_hiring/data/models/job_model.dart';
import 'package:project/jobs_hiring/presentation/blocs/all_jobs/all_jobs_bloc.dart';
import 'package:project/jobs_hiring/presentation/blocs/all_jobs/all_jobs_state.dart';
import 'package:project/jobs_hiring/presentation/pages/all_jobs_page.dart';
import 'package:project/jobs_hiring/presentation/widgets/JobPostingCard.dart';
import 'package:project/jobs_hiring/presentation/widgets/job_post_card.dart';

class RecentlyPostedJobs extends StatefulWidget {
  final String token;

  const RecentlyPostedJobs({super.key, required this.token});

  @override
  State<RecentlyPostedJobs> createState() => _RecentlyPostedJobsState();
}

class _RecentlyPostedJobsState extends State<RecentlyPostedJobs> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return BlocListener<AllJobsBloc, AllJobsState>(
      listener: (context, state) {
        if (state is AllJobsError && state.message.contains('Unauthorized')) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Session expired. Please log in again.'),
            ),
          );
          Navigator.pushReplacementNamed(context, '/login');
        }
      },
      child: BlocBuilder<AllJobsBloc, AllJobsState>(
        builder: (context, state) {
          List<JobModel> jobs = [];
          if (state is AllJobsLoaded) {
            jobs =
                state.jobs..sort((a, b) {
                  // Handle null createdAt by placing nulls at the end
                  if (a.createdAt == null && b.createdAt == null) return 0;
                  if (a.createdAt == null) return 1;
                  if (b.createdAt == null) return -1;
                  return b.createdAt!.compareTo(a.createdAt!);
                });
            jobs = jobs.take(6).toList();
          }

          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recently Posted Jobs',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    // Show navigation buttons only if there are jobs and more than one page
                    if (jobs.isNotEmpty && (jobs.length / 3).ceil() > 1)
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_back_ios,
                              size: 16,
                              color: Colors.grey,
                            ),
                            onPressed:
                                _currentPage > 0
                                    ? () {
                                      setState(() {
                                        _currentPage--;
                                        _pageController.animateToPage(
                                          _currentPage,
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          curve: Curves.easeInOut,
                                        );
                                      });
                                    }
                                    : null,
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.grey,
                            ),
                            onPressed:
                                _currentPage < (jobs.length / 3).ceil() - 1
                                    ? () {
                                      setState(() {
                                        _currentPage++;
                                        _pageController.animateToPage(
                                          _currentPage,
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          curve: Curves.easeInOut,
                                        );
                                      });
                                    }
                                    : null,
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 200,
                  child:
                      state is AllJobsLoading
                          ? const Center(child: CircularProgressIndicator())
                          : state is AllJobsError
                          ? const Center(
                            child: Text(
                              'Failed to load jobs. Please try again.',
                            ),
                          )
                          : jobs.isEmpty
                          ? const Center(
                            child: Text('No recent jobs available'),
                          )
                          : PageView.builder(
                            controller: _pageController,
                            onPageChanged: (int page) {
                              setState(() {
                                _currentPage = page;
                              });
                            },
                            itemCount: (jobs.length / 3).ceil(),
                            itemBuilder: (context, pageIndex) {
                              final startIndex = pageIndex * 3;
                              final endIndex =
                                  (startIndex + 3) > jobs.length
                                      ? jobs.length
                                      : (startIndex + 3);
                              final pageJobs = jobs.sublist(
                                startIndex,
                                endIndex,
                              );

                              return Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children:
                                    pageJobs.map((job) {
                                      return SizedBox(
                                        width: isMobile ? 150 : 200,
                                        child: JobCard(
                                          job: job,
                                          token: widget.token,
                                        ),
                                      );
                                    }).toList(),
                              );
                            },
                          ),
                ),
                const SizedBox(height: 12),
                // Show pagination dots only if there are jobs and more than one page
                if (jobs.isNotEmpty && (jobs.length / 3).ceil() > 1)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      (jobs.length / 3).ceil(),
                      (index) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: CircleAvatar(
                          radius: 4,
                          backgroundColor:
                              _currentPage == index
                                  ? Colors.black
                                  : Colors.grey[300],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => AllJobsPage(token: widget.token),
                        ),
                      );
                    },
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Show all jobs',
                          style: TextStyle(color: Colors.blue),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward, color: Colors.blue, size: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
