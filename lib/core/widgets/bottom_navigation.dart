import 'package:flutter/material.dart';
import 'package:project/core/services/auth_service.dart';
import '../../features/news_feed/screens/news_feed_screen.dart';
import '../../features/posts/screens/create_post_screen.dart';
import '../../routes/app_routes.dart';

// Reusable Bottom Navigation Bar for NewsFeedScreen and ConnectionsListScreen
class AppBottomNavigationBar extends StatelessWidget {
  final int currentIndex;

  const AppBottomNavigationBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8.0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          IconButton(
            icon: Icon(
              Icons.home,
              color: currentIndex == 0 ? Colors.blue : Colors.grey,
            ),
            onPressed: () {
              if (currentIndex == 0) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const NewsFeedScreen()),
                (route) => false,
              );
            },
          ),
          // IconButton(
          //   icon: Icon(
          //     Icons.people,
          //     color: currentIndex == 1 ? Colors.blue : Colors.grey,
          //   ),
          //   onPressed: () {
          //     if (currentIndex == 1) return;
          //     Navigator.pushAndRemoveUntil(
          //       context,
          //       MaterialPageRoute(
          //         builder: (context) => const ConnectionsListItem(),
          //       ),
          //       (route) => false,
          //     );
          //   },
          // ),
          const SizedBox(width: 48), // Space for the FAB
          IconButton(
            icon: Icon(
              Icons.work,
              color: currentIndex == 2 ? Colors.blue : Colors.grey,
            ),
            onPressed: () {
              _openAuthenticatedRoute(context, AppRoutes.jobs);
            },
          ),
          IconButton(
            icon: Icon(
              Icons.notifications,
              color: currentIndex == 3 ? Colors.blue : Colors.grey,
            ),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.notifications);
            },
          ),
        ],
      ),
    );
  }
}

Future<void> _openAuthenticatedRoute(
  BuildContext context,
  String routeName,
) async {
  final token = await userSessionService.token;
  if (!context.mounted) return;
  if (token == null || token.isEmpty) {
    Navigator.pushNamed(context, AppRoutes.login);
    return;
  }
  Navigator.pushNamed(context, routeName, arguments: {'token': token});
}

// Floating Action Button for creating a post
class CreatePostFab extends StatelessWidget {
  const CreatePostFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CreatePostScreen()),
        );
      },
      child: const Icon(Icons.add),
    );
  }
}
