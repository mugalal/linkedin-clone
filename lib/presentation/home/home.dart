// import 'package:awesome_notifications/awesome_notifications.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:project/core/services/auth_service.dart';
// import 'package:project/core/services/notifications/notidication_controller.dart';
// import 'package:project/core/services/notifications/notification_storage_helper.dart';
// import 'package:project/features/auth/domain/auth_provider.dart';
// import 'package:project/features/notifications/screens/notifications_screen.dart';
// import 'package:project/features/posts/screens/home_screen.dart';
// import 'package:project/presentation/home/widgets/home_body.dart';
// import 'package:project/routes/app_routes.dart';

// class HomeScreen extends ConsumerStatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   ConsumerState<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends ConsumerState<HomeScreen> {
//   int _selectedIndex = 0;
//   String? _token;

//   void _onItemTapped(int index) async {
//     if (_selectedIndex == 3) {
//       NotificationStorage.markAllAsRead();
//     }
//     if (index == 2) {
//       Navigator.pushNamed(context, AppRoutes.createPost);
//       return;
//     }
//     if (index == 4) { // Jobs tab
//       if (_token == null || _token!.isEmpty) {
//         // Fetch the token if it hasn't been fetched yet
//         final fetchedToken = await userSessionService.token;
//         if (fetchedToken == null || fetchedToken.isEmpty) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text('Authentication token not found. Please log in again.')),
//           );
//           ref.read(authProvider.notifier).logout();
//           Navigator.of(context).pushReplacementNamed(AppRoutes.login);
//           return;
//         }
//         setState(() {
//           _token = fetchedToken;
//         });
//       }
//       Navigator.pushNamed(
//         context,
//         AppRoutes.jobs,
//         arguments: {'token': _token},
//       );
//       return;
//     }
//     setState(() {
//       _selectedIndex = index;
//     });
//   }

//   final List<Widget> _screens = [
//     const HomeBody(),
//     Container(),
//     Container(),
//     const NotificationsScreen(),
//     Container(),
//   ];

//   @override
//   void initState() {
//     setupNotifications();
//     _fetchToken();
//     super.initState();
//   }

//   void setupNotifications() {
//     AwesomeNotifications().setListeners(
//       onActionReceivedMethod: NotificationController.onActionReceivedMethod,
//       onNotificationCreatedMethod: NotificationController.onNotificationCreatedMethod,
//       onNotificationDisplayedMethod: NotificationController.onNotificationDisplayedMethod,
//       onDismissActionReceivedMethod: NotificationController.onDismissActionReceivedMethod,
//     );
//   }

//   Future<void> _fetchToken() async {
//     try {
//       final token = await userSessionService.token;
//       setState(() {
//         _token = token;
//       });
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Failed to fetch authentication token')),
//       );
//       ref.read(authProvider.notifier).logout();
//       Navigator.of(context).pushReplacementNamed(AppRoutes.login);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final authState = ref.watch(authProvider);
//     final loggedInUser = authState.user;

//     if (loggedInUser == null) {
//       Future.microtask(() {
//         Navigator.pushReplacementNamed(context, '/login');
//       });
//       return const SizedBox.shrink();
//     }

//     return Scaffold(
//       body: _screens[_selectedIndex],
//       bottomNavigationBar: BottomNavigationBar(
//         type: BottomNavigationBarType.fixed,
//         currentIndex: _selectedIndex,
//         selectedItemColor: Colors.black,
//         unselectedItemColor: Colors.grey[600],
//         selectedFontSize: 12,
//         unselectedFontSize: 12,
//         items: const [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
//           BottomNavigationBarItem(icon: Icon(Icons.group), label: 'My Network'),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.add_box_outlined),
//             label: 'Post',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.notifications_outlined),
//             label: 'Notifications',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.work_outline),
//             label: 'Jobs',
//           ),
//         ],
//         onTap: _onItemTapped,
//       ),
//     );
//   }
// }
