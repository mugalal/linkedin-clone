// ignore_for_file: unused_import
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/sizes.dart';
import '../../posts/widgets/post_card.dart';
import '../../posts/models/post.dart';
import '../../posts/providers/post_provider.dart';
import 'package:logger/logger.dart';
import '../../search/utils/post_search_delegate.dart';
import '../../../core/widgets/bottom_navigation.dart';
import 'package:project/features/auth/domain/auth_provider.dart' as auth;
import '../../../provider/profile_provider.dart';
import '../../../provider/comProf_provider.dart';
import '../../../routes/app_routes.dart';

class NewsFeedScreen extends ConsumerStatefulWidget {
  const NewsFeedScreen({super.key});

  @override
  ConsumerState<NewsFeedScreen> createState() => _NewsFeedScreenState();
}

class _NewsFeedScreenState extends ConsumerState<NewsFeedScreen> {
  late Future<void> _loadPostsFuture;
  final TextEditingController _searchController = TextEditingController();
  final Logger _logger = Logger();
  bool _isRefreshing = false;
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    _logger.i('NewsFeedScreen: initState called');
    _loadPostsFuture = _loadPosts();
  }

  Future<void> _loadPosts() async {
    try {
      _loadPostsFuture = ref.read(postProvider.notifier).fetchPosts();
    } catch (e) {
      _logger.e('NewsFeedScreen: Error initializing posts: $e');
      if (mounted) {
        _scaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(content: Text('Failed to load posts: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _logger.i('NewsFeedScreen: dispose called');
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _logger.i('NewsFeedScreen: build called');
    final List<Post> posts = ref.watch(postProvider).posts;
    final authState = ref.watch(auth.authProvider);
    auth.User? loggedInUser = authState.user;

    if (loggedInUser == null || !loggedInUser.isLoggedIn) {
      _logger.w('NewsFeedScreen: No logged-in user, using fallback user');
      loggedInUser = auth.User(
        id: 'user_1',
        email: 'user_1@example.com',
        userName: 'User One',
        firstName: 'User',
        lastName: 'One',
        isLoggedIn: true,
      );
    }

    final profile = ref.watch(profileProvider);

    return Scaffold(
      key: _scaffoldMessengerKey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingSmall),
          child: GestureDetector(
            onTap: () {
              _logger.i(
                'NewsFeedScreen: Navigating to profile with userId: ${loggedInUser!.email}',
              );
              Navigator.pushNamed(
                context,
                AppRoutes.profile,
                arguments: loggedInUser!.email,
              );
            },
            child: CircleAvatar(
              backgroundImage:
                  profile.profileImagePath != null
                      ? NetworkImage(profile.profileImagePath!)
                      : const NetworkImage('https://picsum.photos/150'),
              radius: 16,
              child:
                  profile.profileImagePath == null
                      ? const Icon(Icons.person, color: Colors.white)
                      : null,
              onBackgroundImageError: (exception, stackTrace) {
                _logger.e(
                  'NewsFeedScreen: Error loading profile image: $exception',
                );
              },
            ),
          ),
        ),
        title: GestureDetector(
          onTap: () {
            _logger.i('NewsFeedScreen: Opening search delegate');
            showSearch(context: context, delegate: PostSearchDelegate());
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingMedium,
              vertical: AppSizes.paddingSmall,
            ),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: Colors.grey),
                const SizedBox(width: AppSizes.spacingSmall),
                Expanded(
                  child: Text(
                    'Search',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: () {
              _logger.i('NewsFeedScreen: Navigating to SavedPostsScreen');
              Navigator.pushNamed(context, AppRoutes.savedPosts);
            },
          ),
          IconButton(
            icon: const Icon(Icons.message),
            onPressed: () {
              _logger.i('NewsFeedScreen: Navigating to MessagesScreen');
              Navigator.pushNamed(context, AppRoutes.messages);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSizes.paddingMedium),
            child: GestureDetector(
              onTap: () {
                _logger.i('NewsFeedScreen: Navigating to CreatePostScreen');
                Navigator.pushNamed(
                  context,
                  AppRoutes.createPost,
                  arguments: _scaffoldMessengerKey.currentState,
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingMedium,
                  vertical: AppSizes.paddingSmall,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.edit, color: Colors.grey),
                    SizedBox(width: AppSizes.spacingMedium),
                    Text(
                      'What do you want to talk about today?',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder(
              future: _loadPostsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting ||
                    _isRefreshing) {
                  _logger.i('NewsFeedScreen: FutureBuilder: Loading posts');
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  _logger.e(
                    'NewsFeedScreen: FutureBuilder: Error loading posts: ${snapshot.error}',
                  );
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Failed to load posts: ${snapshot.error}'),
                        const SizedBox(height: AppSizes.spacingMedium),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _loadPostsFuture = _loadPosts();
                            });
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                } else {
                  _logger.i(
                    'NewsFeedScreen: FutureBuilder: Posts loaded, count: ${posts.length}',
                  );
                  return RefreshIndicator(
                    onRefresh: () async {
                      _logger.i('NewsFeedScreen: Refreshing posts');
                      setState(() {
                        _isRefreshing = true;
                      });
                      //await ref.read(postProvider.notifier).refreshPosts();
                      setState(() {
                        _isRefreshing = false;
                      });
                    },
                    child:
                        posts.isEmpty
                            ? const Center(child: Text('No posts available'))
                            : ListView.builder(
                              itemCount: posts.length,
                              itemBuilder: (context, index) {
                                final post = posts[index];
                                return PostCard(
                                  post: post,
                                  currentUserId: "user_1",
                                  previewComments: [],
                                );
                              },
                            ),
                  );
                }
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavigationBar(currentIndex: 0),
      floatingActionButton: CreatePostFab(
        scaffoldMessengerState: _scaffoldMessengerKey.currentState,
        loggedInUser: loggedInUser,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}

class CreatePostFab extends ConsumerWidget {
  final ScaffoldMessengerState? scaffoldMessengerState;
  final auth.User loggedInUser;

  const CreatePostFab({
    super.key,
    this.scaffoldMessengerState,
    required this.loggedInUser,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comProfile = ref.watch(comProfileProvider);

    return FloatingActionButton(
      onPressed: () {
        showModalBottomSheet(
          context: context,
          builder: (BuildContext context) {
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.edit),
                    title: const Text('Create a Post'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(
                        context,
                        AppRoutes.createPost,
                        arguments: scaffoldMessengerState,
                      );
                    },
                  ),
                  if (!comProfile.hasProfile)
                    ListTile(
                      leading: const Icon(Icons.business),
                      title: const Text('Create a Company Profile'),
                      onTap: () async {
                        Navigator.pop(context);
                        final result = await Navigator.pushNamed(
                          context,
                          AppRoutes.createCompanyProfile,
                          arguments: {'userId': loggedInUser.id},
                        );
                        if (result == true && context.mounted) {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.companyProfile,
                            arguments: {'userId': loggedInUser.id},
                          );
                        }
                      },
                    ),
                  if (comProfile.hasProfile)
                    ListTile(
                      leading: const Icon(Icons.business),
                      title: const Text('View Company Profile'),
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.pushNamed(
                          context,
                          AppRoutes.companyProfile,
                          arguments: {'userId': loggedInUser.id},
                        );
                      },
                    ),
                ],
              ),
            );
          },
        );
      },
      child: const Icon(Icons.add),
    );
  }
}
