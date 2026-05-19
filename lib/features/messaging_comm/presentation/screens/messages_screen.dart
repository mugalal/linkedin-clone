import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project/features/messaging_comm/data/models/conversation.dart';
import 'package:project/features/messaging_comm/presentation/screens/chat_screen.dart';
import 'package:project/features/messaging_comm/presentation/screens/new_conversation_screen.dart';
import 'package:project/features/messaging_comm/provider/messaging_provider.dart';

import 'dart:async';
import 'package:project/core/services/compuser.dart';
import 'package:project/core/services/auth_service.dart';
import 'dart:developer' as dev;

class MessagesScreen extends ConsumerStatefulWidget {
  const MessagesScreen({super.key});

  @override
  ConsumerState<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends ConsumerState<MessagesScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Conversation> _filteredConversations = [];
  List<Map<String, dynamic>> _searchResults = [];
  String? _selectedFolderId;
  Timer? _debounce;
  final bool _isInitialized = false;
  String? _errorMessage;
  StreamSubscription? _messageSubscription;
  StreamSubscription? _newConversationSubscription;
  late ApiService _apiService;
  late StreamSubscription<int> _unseenCountSubscription;
  Map<String, int> _unreadCounts = {};

  @override
  void initState() {
    super.initState();
    _selectedFolderId = null;
    _apiService = ref.read(apiServiceProvider);
    _unseenCountSubscription = _apiService.onUnseenCount.listen((count) async {
      final userId = await userSessionService.userId;
      if (userId != null && mounted) {
        setState(() {
          _unreadCounts[userId] = count;
        });
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(folderNotifierProvider.notifier).fetchFolders();
      try {
        final conversations =
            await ref
                .read(messagingNotifierProvider.notifier)
                .fetchConversations();
        ref.read(conversationsProviderState.notifier).state = conversations;

        // Set up socket listener for unread count updates
        final apiService = ref.read(apiServiceProvider);
        apiService.onUnseenCount.listen((count) async {
          final userId = await userSessionService.userId;
          if (userId != null && mounted) {
            setState(() {
              // Update the unread count in the conversations list
              final updatedConversations =
                  conversations.map((conv) {
                    if (conv.connectionId == userId) {
                      return conv.copyWith(unreadCount: count);
                    }
                    return conv;
                  }).toList();
              ref.read(conversationsProviderState.notifier).state =
                  updatedConversations;
            });
          }
        });

        // Request initial unread count
        apiService.getUnseenCount();
      } catch (e) {
        setState(() {
          _errorMessage = 'Failed to fetch conversations: $e';
        });
      }

      try {
        final token = await userSessionService.token;
        final userId = await userSessionService.userId;
        if (token != null && userId != null) {
          final apiService = ref.read(apiServiceProvider);
          apiService.connect(token, userId);

          // Set up the message subscription here
          _messageSubscription = apiService.onNewMessage.listen((
            message,
          ) async {
            dev.log(
              'New message received, refreshing conversations',
              name: 'MessagesScreen',
            );
            try {
              final updatedConversations =
                  await ref
                      .read(messagingNotifierProvider.notifier)
                      .fetchConversations();
              ref.read(conversationsProviderState.notifier).state =
                  updatedConversations;
            } catch (e) {
              if (mounted) {
                setState(() {
                  _errorMessage = 'Failed to refresh conversations: $e';
                });
              }
            }
          });
          // Set up the new conversation subscription
          _newConversationSubscription = apiService.onNewMessage.listen((
            message,
          ) async {
            dev.log('New conversation event received', name: 'MessagesScreen');
            try {
              final updatedConversations =
                  await ref
                      .read(messagingNotifierProvider.notifier)
                      .fetchConversations();
              ref.read(conversationsProviderState.notifier).state =
                  updatedConversations;
            } catch (e) {
              if (mounted) {
                setState(() {
                  _errorMessage = 'Failed to refresh conversations: $e';
                });
              }
            }
          });
        } else {
          throw Exception('Token or userId is null. Please log in again.');
        }
      } catch (e) {
        print('Error initializing ApiService: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Session expired. Please log in again: $e')),
        );
        Navigator.pushReplacementNamed(context, '/login');
      }
    });
  }

  @override
  void dispose() {
    _messageSubscription?.cancel();
    _debounce?.cancel();
    _searchController.dispose();
    _unseenCountSubscription.cancel();
    super.dispose();
  }

  Future<void> _searchUsers(String query) async {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (query.isEmpty) {
        setState(() {
          _searchResults = [];
          _filteredConversations = [];
        });
        return;
      }
      try {
        final userId = await userSessionService.userId;
        if (userId == null) {
          throw Exception('User ID is null. Please log in again.');
        }
        final conversations = ref.read(
          conversationsProvider(_selectedFolderId),
        );
        final results = await ref
            .read(apiServiceProvider)
            .searchUsers(query, userId);
        setState(() {
          _searchResults = results;
          _filteredConversations =
              conversations
                  .where(
                    (conversation) => conversation.connectionName
                        .toLowerCase()
                        .contains(query.toLowerCase()),
                  )
                  .toList();
        });
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to search users: $e')));
      }
    });
  }

  void _addNewFolder() {
    showDialog(
      context: context,
      builder: (context) {
        final TextEditingController folderNameController =
            TextEditingController();
        return AlertDialog(
          title: Text('Add New Folder', style: GoogleFonts.roboto()),
          content: TextField(
            controller: folderNameController,
            decoration: InputDecoration(
              hintText: 'Folder name',
              hintStyle: GoogleFonts.roboto(color: Colors.grey),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: GoogleFonts.roboto()),
            ),
            TextButton(
              onPressed: () {
                if (folderNameController.text.isNotEmpty) {
                  ref
                      .read(folderNotifierProvider.notifier)
                      .addFolder(folderNameController.text);
                  if (mounted) {
                    Navigator.pop(context);
                  }
                }
              },
              child: Text('Add', style: GoogleFonts.roboto()),
            ),
          ],
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);
    if (difference.inDays >= 7) {
      return '${time.month}/${time.day}/${time.year % 100}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else {
      return '${difference.inMinutes}m';
    }
  }

  Future<void> _showMoveToFolderDialog(Conversation conversation) async {
    await showDialog(
      context: context,
      builder: (context) {
        final folders = ref.watch(folderNotifierProvider);
        return AlertDialog(
          title: Text('Move to Folder', style: GoogleFonts.roboto()),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...folders.map(
                  (folder) => ListTile(
                    title: Text(folder.name, style: GoogleFonts.roboto()),
                    onTap: () async {
                      await ref
                          .read(folderNotifierProvider.notifier)
                          .moveConversationToFolder(
                            conversation.connectionId,
                            folder.id,
                          );
                      if (mounted) {
                        Navigator.pop(context);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: GoogleFonts.roboto()),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final paddingHorizontal = isMobile ? 16.0 : 32.0;
    final avatarRadius = isMobile ? 24.0 : 28.0;
    final fontSizeTitle = isMobile ? 16.0 : 18.0;
    final fontSizeSubtitle = isMobile ? 14.0 : 16.0;

    final folders = ref.watch(folderNotifierProvider);
    final conversations = ref.watch(conversationsProvider(_selectedFolderId));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF333333)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Messaging',
          style: GoogleFonts.roboto(
            color: const Color(0xFF333333),
            fontSize: isMobile ? 20 : 24,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Color(0xFF0A66C2)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NewConversationScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: paddingHorizontal,
              vertical: 8,
            ),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    value: _selectedFolderId,
                    decoration: InputDecoration(
                      labelText: 'Folder',
                      labelStyle: GoogleFonts.roboto(color: Colors.grey),
                      filled: true,
                      fillColor: const Color(0xFFF3F2EF),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Inbox'),
                      ),
                      ...folders.map(
                        (folder) => DropdownMenuItem<String?>(
                          value: folder.id,
                          child: Text(folder.name),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedFolderId = value;
                        _searchController.clear();
                        _filteredConversations = [];
                        _searchResults = [];
                      });
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.add, color: Color(0xFF0A66C2)),
                  onPressed: _addNewFolder,
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: paddingHorizontal,
              vertical: 8,
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search users or messages',
                hintStyle: GoogleFonts.roboto(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFFF3F2EF),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                _searchUsers(value);
              },
            ),
          ),
          Expanded(
            child:
                _searchResults.isNotEmpty
                    ? ListView.builder(
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final user = _searchResults[index];
                        final userName =
                            '${user['firstName']} ${user['lastName']}'.trim();
                        final profilePicture =
                            user['profilePictureUrl']?.toString();
                        return ListTile(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: paddingHorizontal,
                            vertical: 4,
                          ),
                          leading: CircleAvatar(
                            radius: avatarRadius,
                            backgroundColor: const Color(0xFFF3F2EF),
                            backgroundImage:
                                profilePicture != null
                                    ? CachedNetworkImageProvider(profilePicture)
                                    : null,
                            child:
                                profilePicture == null
                                    ? Text(
                                      userName.isNotEmpty
                                          ? userName[0].toUpperCase()
                                          : '',
                                      style: GoogleFonts.roboto(
                                        fontSize: avatarRadius * 0.75,
                                        color: const Color(0xFF333333),
                                      ),
                                    )
                                    : null,
                          ),
                          title: Text(
                            userName,
                            style: GoogleFonts.roboto(
                              fontSize: fontSizeTitle,
                              color: const Color(0xFF333333),
                            ),
                          ),
                          subtitle: Text(
                            user['headline'] ?? '',
                            style: GoogleFonts.roboto(
                              fontSize: fontSizeSubtitle,
                              color: const Color(0xFF666666),
                            ),
                          ),
                          onTap: () async {
                            try {
                              final userId = user['userId']?.toString();
                              if (userId == null)
                                throw Exception('Invalid user data');

                              final apiService = ref.read(apiServiceProvider);
                              final currentUserId =
                                  await userSessionService.userId;
                              final token = await userSessionService.token;

                              if (token == null || currentUserId == null) {
                                throw Exception(
                                  'Session expired. Please log in again.',
                                );
                              }

                              if (!apiService.isConnected) {
                                apiService.connect(token, currentUserId);
                              }
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => ChatScreen(
                                        connectionId: userId,
                                        connectionName:
                                            '${user['firstName']} ${user['lastName']}',
                                        profilePictureUrl:
                                            user['profilePictureUrl'],
                                        folderId: null,
                                      ),
                                ),
                              );
                            } catch (e, stackTrace) {
                              debugPrint('Error navigating to chat: $e');
                              debugPrint(stackTrace.toString());

                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      e.toString().contains('token')
                                          ? 'Session expired. Please log in again.'
                                          : 'Failed to open chat: ${e.toString()}',
                                    ),
                                  ),
                                );
                              }
                            }
                          },
                        );
                      },
                    )
                    : conversations.isEmpty
                    ? const Center(child: Text('No conversations yet.'))
                    : ListView.builder(
                      itemCount:
                          _searchController.text.isEmpty
                              ? conversations.length
                              : _filteredConversations.length,
                      itemBuilder: (context, index) {
                        final conversation =
                            _searchController.text.isEmpty
                                ? conversations[index]
                                : _filteredConversations[index];
                        return FutureBuilder<bool>(
                          future: ref
                              .read(messagingNotifierProvider.notifier)
                              .isUserBlocked(conversation.connectionId),
                          builder: (context, snapshot) {
                            final isBlocked = snapshot.data ?? false;
                            final unreadCount =
                                _unreadCounts[conversation.connectionId] ?? 0;
                            return ListTile(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: paddingHorizontal,
                                vertical: 4,
                              ),
                              leading: CircleAvatar(
                                radius: avatarRadius,
                                backgroundColor: const Color(0xFFF3F2EF),
                                backgroundImage:
                                    conversation.profilePictureUrl != null
                                        ? CachedNetworkImageProvider(
                                          conversation.profilePictureUrl!,
                                        )
                                        : null,
                                child:
                                    conversation.profilePictureUrl == null
                                        ? Text(
                                          conversation.connectionName.isNotEmpty
                                              ? conversation.connectionName[0]
                                                  .toUpperCase()
                                              : '',
                                          style: GoogleFonts.roboto(
                                            fontSize: avatarRadius * 0.75,
                                            color: const Color(0xFF333333),
                                          ),
                                        )
                                        : null,
                              ),
                              title: Row(
                                children: [
                                  Text(
                                    conversation.connectionName,
                                    style: GoogleFonts.roboto(
                                      fontSize: fontSizeTitle,
                                      color:
                                          isBlocked
                                              ? Colors.grey
                                              : const Color(0xFF333333),
                                      fontWeight:
                                          conversation.unreadCount > 0 &&
                                                  !isBlocked
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                    ),
                                  ),
                                  if (isBlocked) ...[
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.lock,
                                      color: Colors.red,
                                      size: 16,
                                    ),
                                  ],
                                ],
                              ),
                              subtitle: Text(
                                conversation.lastMessage,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.roboto(
                                  fontSize: fontSizeSubtitle,
                                  color:
                                      isBlocked
                                          ? Colors.grey
                                          : const Color(0xFF666666),
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (unreadCount > 0 && !isBlocked)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF0A66C2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        unreadCount.toString(),
                                        style: GoogleFonts.roboto(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _formatTime(conversation.lastMessageTime),
                                    style: GoogleFonts.roboto(
                                      fontSize: fontSizeSubtitle * 0.85,
                                      color:
                                          isBlocked
                                              ? Colors.grey
                                              : const Color(0xFF666666),
                                    ),
                                  ),
                                  if (conversation.unreadCount > 0 &&
                                      !isBlocked) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF0A66C2),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(width: 8),
                                  PopupMenuButton<String>(
                                    icon: const Icon(
                                      Icons.more_vert,
                                      color: Color(0xFF333333),
                                    ),
                                    onSelected: (value) async {
                                      final messagingNotifier = ref.read(
                                        messagingNotifierProvider.notifier,
                                      );
                                      try {
                                        switch (value) {
                                          case 'mark_read':
                                            await messagingNotifier.markAsRead(
                                              conversation.connectionId,
                                            );
                                            break;
                                          case 'mark_unread':
                                            await messagingNotifier
                                                .markAsUnread(
                                                  conversation.connectionId,
                                                );
                                            break;
                                          case 'block':
                                            if (isBlocked) {
                                              await messagingNotifier
                                                  .unblockUser(
                                                    conversation.connectionId,
                                                  );
                                              if (mounted) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'User unblocked',
                                                    ),
                                                  ),
                                                );
                                              }
                                            } else {
                                              await messagingNotifier.blockUser(
                                                conversation.connectionId,
                                              );
                                              if (mounted) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'User blocked',
                                                    ),
                                                  ),
                                                );
                                              }
                                            }
                                            break;
                                          case 'move_to_folder':
                                            await _showMoveToFolderDialog(
                                              conversation,
                                            );
                                            break;
                                        }
                                      } catch (e) {
                                        if (mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text('Error: $e'),
                                            ),
                                          );
                                        }
                                      }
                                    },
                                    itemBuilder:
                                        (context) => [
                                          PopupMenuItem(
                                            value: 'mark_read',
                                            child: Text(
                                              'Mark as Read',
                                              style: GoogleFonts.roboto(
                                                fontSize: isMobile ? 14 : 16,
                                              ),
                                            ),
                                          ),
                                          PopupMenuItem(
                                            value: 'mark_unread',
                                            child: Text(
                                              'Mark as Unread',
                                              style: GoogleFonts.roboto(
                                                fontSize: isMobile ? 14 : 16,
                                              ),
                                            ),
                                          ),
                                          PopupMenuItem(
                                            value: 'delete',
                                            child: Text(
                                              'Delete Conversation',
                                              style: GoogleFonts.roboto(
                                                fontSize: isMobile ? 14 : 16,
                                              ),
                                            ),
                                          ),
                                          PopupMenuItem(
                                            value: 'block',
                                            child: Text(
                                              isBlocked
                                                  ? 'Unblock User'
                                                  : 'Block User',
                                              style: GoogleFonts.roboto(
                                                fontSize: isMobile ? 14 : 16,
                                              ),
                                            ),
                                          ),
                                          PopupMenuItem(
                                            value: 'move_to_folder',
                                            child: Text(
                                              'Move to Folder',
                                              style: GoogleFonts.roboto(
                                                fontSize: isMobile ? 14 : 16,
                                              ),
                                            ),
                                          ),
                                        ],
                                  ),
                                ],
                              ),
                              onTap:
                                  isBlocked
                                      ? () {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'You have blocked this user.',
                                            ),
                                          ),
                                        );
                                      }
                                      : () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) => ChatScreen(
                                                  connectionId:
                                                      conversation.connectionId,
                                                  connectionName:
                                                      conversation
                                                          .connectionName,
                                                  profilePictureUrl:
                                                      conversation
                                                          .profilePictureUrl,
                                                  folderId:
                                                      conversation.folderId,
                                                ),
                                          ),
                                        );
                                      },
                            );
                          },
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
