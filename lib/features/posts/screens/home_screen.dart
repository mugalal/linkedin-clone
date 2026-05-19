import 'dart:convert';
import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:project/core/models/updatecompany_model.dart'
    show CompanyUpdateModel;

import 'package:project/core/services/auth_service.dart';
import 'package:project/core/services/notifications/notification_controller.dart';
import 'package:project/core/services/notifications/notification_helper.dart';
import 'package:project/core/services/notifications/notification_storage_helper.dart';
import 'package:project/features/notifications/screens/notifications_screen.dart';
import 'package:project/features/auth/domain/auth_provider.dart';
import 'package:project/features/auth/presentation/settings_page.dart';
import 'package:project/features/search/utils/post_search_delegate.dart';
import 'package:project/routes/app_routes.dart';
import 'package:project/features/posts/widgets/post_card.dart';
import 'package:project/features/posts/providers/post_provider.dart';
import 'package:project/features/posts/models/comment.dart';
import 'package:project/provider/comProf_provider.dart';
import 'package:project/widgets/company_update_card.dart';

class Search extends StatelessWidget {
  final Function() onSearch;

  const Search({super.key, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onSearch,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Row(
          children: [
            Icon(Icons.search, color: Colors.grey[600], size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Search',
                style: TextStyle(color: Colors.grey[600], fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  int _selectedTabIndex = 0; // 0 for "Feed", 1 for "My Posts"
  final Logger logger = Logger();
  late Future<void> _loadPostsFuture = Future.value();
  bool _isRefreshing = false;
  String? _token;
  Map<String, List<Comment>> _postComments = {};
  DateTime? _lastFetchTime;
  int unreadCount = 0;
  bool _isNavBarVisible = true; // Control visibility of BottomNavigationBar
  late AnimationController _animationController;
  late Animation<double> _animation;

  void _onItemTapped(int index, BuildContext context) {
    if (_selectedIndex == 3) {
      setState(() {
        NotificationStorage.markAllAsRead();
        unreadCount = 0;
      });
    }

    if (index == 2) {
      Navigator.pushNamed(context, AppRoutes.createPost);
      return;
    }
    if (index == 4) {
      if (_token == null || _token!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Authentication token not found. Please log in again.',
            ),
          ),
        );
        ref.read(authProvider.notifier).logout();
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
        return;
      }
      Navigator.pushNamed(
        context,
        AppRoutes.jobs,
        arguments: {'token': _token},
      );
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onTabTapped(int index) {
    setState(() {
      _selectedTabIndex = index;
    });
    _loadPostsFuture = _loadPostsAndComments(forceRefresh: true);
  }

  void _toggleNavBar() {
    setState(() {
      _isNavBarVisible = !_isNavBarVisible;
    });
    if (_isNavBarVisible) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  final List<Widget> _screens = [
    Container(),
    Container(),
    Container(),
    const NotificationsScreen(),
    Container(),
  ];

  Future<void> fetchUnreadCount() async {
    try {
      final response = await http.get(
        Uri.parse('${dotenv.env['API_URL']}/api/notifications/me/unread-count'),
        headers: {'Authorization': 'Bearer $_token'},
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          unreadCount = data['unreadCount'] ?? 0;
        });
      } else {
        logger.e('Failed to fetch unread count: ${response.statusCode}');
      }
    } catch (e) {
      logger.e('Error fetching unread count: $e');
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _isRefreshing = true;
    });

    if (_selectedTabIndex == 0) {
      await ref.read(postProvider.notifier).fetchPosts();
    } else {
      await ref.read(postProvider.notifier).fetchUserPosts();
    }
    await ref.read(postProvider.notifier).fetchCompanyUpdates();

    setState(() {
      fetchUnreadCount();
      _isRefreshing = false;
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchUnreadCount();
    });
    AwesomeNotifications().setListeners(
      onActionReceivedMethod: NotificationController.onActionReceivedMethod,
      onNotificationCreatedMethod:
          NotificationController.onNotificationCreatedMethod,
      onNotificationDisplayedMethod:
          NotificationController.onNotificationDisplayedMethod,
      onDismissActionReceivedMethod:
          NotificationController.onDismissActionReceivedMethod,
    );
    logger.i('HomeScreen: initState called');

    // Initialize animation for BottomNavigationBar
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authState = ref.read(authProvider);
      if (!authState.isAuthenticated) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
        return;
      }
      try {
        _token = await userSessionService.token;
        if (_token == null || _token!.isEmpty) {
          logger.w('HomeScreen: Token is null or empty, redirecting to login');
          ref.read(authProvider.notifier).logout();
          Navigator.of(context).pushReplacementNamed(AppRoutes.login);
          return;
        }
        _loadPostsFuture = _loadPostsAndComments();
      } catch (e) {
        logger.e('HomeScreen: Error initializing posts: $e');
        if (e.toString().contains('401') ||
            e.toString().contains('Invalid token')) {
          ref.read(authProvider.notifier).logout();
          Navigator.of(context).pushReplacementNamed(AppRoutes.login);
        }
        rethrow;
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadPostsAndComments({bool forceRefresh = false}) async {
    if (_selectedTabIndex == 0) {
      await ref.read(postProvider.notifier).fetchPosts();
    } else {
      await ref.read(postProvider.notifier).fetchUserPosts();
    }
    await ref
        .read(postProvider.notifier)
        .fetchCompanyUpdates(); // Fetch company updates
    final postState = ref.read(postProvider);
    for (var post in postState.posts) {
      try {
        final comments = await ref
            .read(postProvider.notifier)
            .fetchComments(post.id);
        if (mounted) {
          setState(() {
            _postComments[post.id] = comments;
          });
        }
      } catch (e) {
        logger.e('HomeScreen: Error fetching comments for post ${post.id}: $e');
      }
    }
    setState(() {
      _lastFetchTime = DateTime.now();
    });
  }

  Widget _buildLoginPrompt(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 80),
            Text(
              'Welcome to LinkedIn',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0A66C2), // LinkedIn blue
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Connect with your professional network',
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0A66C2),
                foregroundColor: Colors.white,
                minimumSize: const Size(200, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              onPressed: () {
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              },
              child: const Text(
                'Sign In',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF0A66C2),
                minimumSize: const Size(200, 50),
                side: const BorderSide(color: Color(0xFF0A66C2)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              onPressed: () {
                Navigator.pushReplacementNamed(context, AppRoutes.signUp);
              },
              child: const Text(
                'Join Now',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildPostOption(IconData icon, String label, Color color) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: Colors.grey[800],
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent(BuildContext context, User user) {
    final comProfile = ref.watch(comProfileProvider);
    final postState = ref.watch(postProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Row(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsPage(),
                    settings: RouteSettings(
                      arguments: {'username': user.email, 'email': user.email},
                    ),
                  ),
                );
              },
              child: CircleAvatar(
                backgroundColor: Colors.grey[300],
                radius: 18,
                child: Text(
                  user.email.isNotEmpty ? user.email[0].toUpperCase() : '?',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 40,
                child: Search(
                  onSearch: () {
                    showSearch(
                      context: context,
                      delegate: PostSearchDelegate(),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(
                Icons.bookmark_border,
                color: Colors.grey[700],
                size: 24,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.savedPosts);
              },
            ),
            IconButton(
              icon: Icon(
                Icons.person_outline,
                color: Colors.grey[700],
                size: 24,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.profile,
                  arguments: user.id,
                );
              },
            ),
            IconButton(
              icon: Icon(
                Icons.chat_outlined,
                color: Colors.grey[700],
                size: 24,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                NotificationHelper().mockMessageNotifications();
              },
            ),
          ],
        ),
        actions: [],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _toggleNavBar,
        backgroundColor: const Color(0xFF0A66C2),
        child: Icon(
          _isNavBarVisible ? Icons.arrow_downward : Icons.arrow_upward,
          color: Colors.white,
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          logger.i('HomeScreen: Refreshing posts');
          _refreshData();
          setState(() {
            _isRefreshing = true;
          });
          try {
            await _loadPostsAndComments(forceRefresh: true);
          } catch (e) {
            if (e.toString().contains('401') ||
                e.toString().contains('Invalid token')) {
              ref.read(authProvider.notifier).logout();
              Navigator.of(context).pushReplacementNamed(AppRoutes.login);
            }
          }
          setState(() {
            _isRefreshing = false;
          });
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Tab Bar for "Feed" and "My Posts"
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildTabButton('Feed', 0),
                    const SizedBox(width: 16),
                    _buildTabButton('My Posts', 1),
                  ],
                ),
              ),
              Card(
                elevation: 1,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.grey[300],
                            radius: 24,
                            child: Text(
                              user.email.isNotEmpty
                                  ? user.email[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                logger.i(
                                  'HomeScreen: Navigating to CreatePostScreen',
                                );
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.createPost,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey[400]!),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Text(
                                  'Start a post',
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildPostOption(
                            Icons.image,
                            'Photo',
                            const Color(0xFF0A66C2),
                          ),
                          _buildPostOption(
                            Icons.videocam,
                            'Video',
                            Colors.green[700]!,
                          ),
                          _buildPostOption(
                            Icons.event,
                            'Event',
                            Colors.orange[700]!,
                          ),
                          _buildPostOption(
                            Icons.article,
                            'Article',
                            Colors.pink[700]!,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(height: 8, color: Colors.grey[200]),
              const SizedBox(height: 8),
              if (postState.isLoading || _isRefreshing)
                const Center(child: CircularProgressIndicator()),
              if (postState.error != null)
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Error: ${postState.error}',
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _loadPostsFuture = _loadPostsAndComments();
                          });
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              if (!postState.isLoading &&
                  postState.error == null &&
                  !_isRefreshing)
                Column(
                  children: [
                    // Display company updates
                    ...postState.updates.map(
                      (update) => Column(
                        children: [
                          CompanyUpdateCard(
                            update: CompanyUpdateModel(
                              id: update.id,
                              companyId: update.companyId,
                              title: update.title,
                              content: update.content,
                              createdAt: DateTime.parse(update.createdAt),
                              mediaUrl: null,
                            ),
                            companyLogoUrl: 'https://via.placeholder.com/48',
                            companyName: 'Company Name',
                            token: _token,
                            userId: user.id,
                          ),
                          const SizedBox(height: 8),
                          Container(height: 8, color: Colors.grey[200]),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                    if (postState.posts.isEmpty && postState.updates.isEmpty)
                      Center(
                        child: Text(
                          _selectedTabIndex == 0
                              ? 'Follow users to see posts in your feed.'
                              : 'You haven\'t created any posts yet.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    // Display posts
                    ...postState.posts.map((post) {
                      return Column(
                        children: [
                          PostCard(
                            post: post,
                            currentUserId: user.id,
                            previewComments: _postComments[post.id] ?? [],
                          ),
                          const SizedBox(height: 8),
                          Container(height: 8, color: Colors.grey[200]),
                          const SizedBox(height: 8),
                        ],
                      );
                    }),
                  ],
                ),
              Card(
                elevation: 1,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.grey[300],
                        radius: 40,
                        child: Text(
                          user.email.isNotEmpty
                              ? user.email[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user.email,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        user.email,
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF0A66C2),
                          elevation: 0,
                          minimumSize: const Size(double.infinity, 40),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                            side: const BorderSide(color: Color(0xFF0A66C2)),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.profile,
                            arguments: user.id,
                          );
                        },
                        child: const Text(
                          'View Personal Profile',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (comProfile.hasProfile)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF0A66C2),
                            elevation: 0,
                            minimumSize: const Size(double.infinity, 40),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                              side: const BorderSide(color: Color(0xFF0A66C2)),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.companyProfile,
                              arguments: {'userId': user.id, 'token': _token},
                            );
                          },
                          child: const Text(
                            'View Company Profile',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      const SizedBox(height: 8),
                      if (!comProfile.hasProfile)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE7F3FF),
                            foregroundColor: const Color(0xFF0A66C2),
                            elevation: 0,
                            minimumSize: const Size(double.infinity, 40),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          onPressed: () async {
                            final result = await Navigator.pushNamed(
                              context,
                              AppRoutes.createCompanyProfile,
                              arguments: {'userId': user.id},
                            );
                            if (result == true && context.mounted) {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.companyProfile,
                                arguments: {'userId': user.id, 'token': _token},
                              );
                            }
                          },
                          child: const Text(
                            'Create Company Profile',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[50],
                          foregroundColor: Colors.red[700],
                          elevation: 0,
                          minimumSize: const Size(double.infinity, 40),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        onPressed: () {
                          ref.read(authProvider.notifier).logout();
                          Navigator.pushReplacementNamed(
                            context,
                            AppRoutes.login,
                          );
                        },
                        child: const Text(
                          'Logout',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    bool isSelected = _selectedTabIndex == index;
    return GestureDetector(
      onTap: () => _onTabTapped(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0A66C2) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF0A66C2) : Colors.grey[300]!,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[800],
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = ref.watch(isAuthenticatedProvider);
    final user = ref.watch(userProvider);

    logger.i('HomeScreen: User authenticated: $isAuthenticated');

    if (!isAuthenticated || user == null) {
      _screens[0] = _buildLoginPrompt(context);
    } else {
      _screens[0] = _buildHomeContent(context, user);
    }

    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(
              0,
              _isNavBarVisible ? 0 : 100 * (1 - _animation.value),
            ),
            child: Opacity(
              opacity: _animation.value,
              child:
                  _isNavBarVisible
                      ? BottomNavigationBar(
                        type: BottomNavigationBarType.fixed,
                        currentIndex: _selectedIndex,
                        selectedItemColor: const Color(0xFF0A66C2),
                        unselectedItemColor: Colors.grey[600],
                        selectedFontSize: 12,
                        unselectedFontSize: 12,
                        backgroundColor: Colors.white,
                        elevation: 8,
                        items: [
                          const BottomNavigationBarItem(
                            icon: Icon(Icons.home),
                            label: 'Home',
                          ),
                          const BottomNavigationBarItem(
                            icon: Icon(Icons.group),
                            label: 'My Network',
                          ),
                          const BottomNavigationBarItem(
                            icon: Icon(Icons.add_box),
                            label: 'Post',
                          ),
                          BottomNavigationBarItem(
                            icon: Stack(
                              children: [
                                const Icon(Icons.notifications),
                                if (unreadCount > 0)
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                      constraints: const BoxConstraints(
                                        minWidth: 16,
                                        minHeight: 16,
                                      ),
                                      child: Text(
                                        '$unreadCount',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            label: 'Notifications',
                          ),
                          const BottomNavigationBarItem(
                            icon: Icon(Icons.work),
                            label: 'Jobs',
                          ),
                        ],
                        onTap: (index) => _onItemTapped(index, context),
                      )
                      : const SizedBox.shrink(),
            ),
          );
        },
      ),
    );
  }
}
