import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project/features/messaging_comm/data/models/messages_request.dart';
import 'package:project/features/messaging_comm/presentation/screens/chat_screen.dart';
import 'package:project/features/messaging_comm/provider/messaging_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:project/provider/connection_prov.dart';
import 'package:project/core/services/auth_service.dart';
import 'package:project/core/services/compuser.dart';

class NewConversationScreen extends ConsumerStatefulWidget {
  const NewConversationScreen({super.key});

  @override
  ConsumerState<NewConversationScreen> createState() =>
      _NewConversationScreenState();
}

class _NewConversationScreenState extends ConsumerState<NewConversationScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredConnections = []; // Updated type
  List<MessageRequest> _messageRequests = [];
  final Map<String, Map<String, dynamic>> _senderDetails = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Fetch message requests
      final requests =
          await ref
              .read(messagingNotifierProvider.notifier)
              .fetchMessageRequests();
      setState(() {
        _messageRequests = requests;
      });

      // Fetch sender details for each request
      for (var request in requests) {
        final participants = await ref
            .read(messagingNotifierProvider.notifier)
            .fetchConversationParticipants([request.senderId]);
        setState(() {
          _senderDetails[request.senderId] =
              participants.isNotEmpty ? participants[0] : {};
        });
      }

      // Listen for new message requests
      ref.read(apiServiceProvider).onMessageRequest.listen((request) {
        setState(() {
          _messageRequests.add(request);
          // Fetch sender details for the new request
          ref
              .read(messagingNotifierProvider.notifier)
              .fetchConversationParticipants([request.senderId])
              .then((participants) {
                setState(() {
                  _senderDetails[request.senderId] =
                      participants.isNotEmpty ? participants[0] : {};
                });
              });
        });
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _acceptMessageRequest(MessageRequest request) async {
    try {
      await ref
          .read(messagingNotifierProvider.notifier)
          .acceptMessageRequest(request.requestId);

      // Fetch updated conversations
      final conversations =
          await ref
              .read(messagingNotifierProvider.notifier)
              .fetchConversations();
      ref.read(conversationsProviderState.notifier).state = conversations;

      // Fetch sender details for navigation
      final senderDetails = _senderDetails[request.senderId] ?? {};
      final senderName =
          senderDetails.isNotEmpty
              ? '${senderDetails['firstName']} ${senderDetails['lastName']}'
              : 'Unknown';

      // Navigate to ChatScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (context) => ChatScreen(
                connectionId: request.senderId,
                connectionName: senderName,
                profilePictureUrl:
                    senderDetails['profilePictureUrl']?.toString(),
                folderId: null,
              ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to accept message request: $e')),
      );
    }
  }

  Future<void> _declineMessageRequest(MessageRequest request) async {
    try {
      await ref
          .read(messagingNotifierProvider.notifier)
          .declineMessageRequest(request.requestId);

      // Remove the request from the UI
      setState(() {
        _messageRequests.removeWhere(
          (req) => req.requestId == request.requestId,
        );
      });

      // Show a confirmation
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Message request declined')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to decline message request: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final paddingHorizontal = isMobile ? 16.0 : 32.0;
    final avatarRadius = isMobile ? 24.0 : 28.0;
    final fontSizeTitle = isMobile ? 16.0 : 18.0;

    final connectionsAsync = ref.watch(messagingConnectionsProvider);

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
          'New Message',
          style: GoogleFonts.roboto(
            color: const Color(0xFF333333),
            fontSize: isMobile ? 20 : 24,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Message Requests Section
          if (_messageRequests.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: paddingHorizontal,
                vertical: 8,
              ),
              child: Text(
                'Message Requests',
                style: GoogleFonts.roboto(
                  fontSize: fontSizeTitle,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF333333),
                ),
              ),
            ),
            ..._messageRequests.map((request) {
              final senderDetails = _senderDetails[request.senderId] ?? {};
              final senderName =
                  senderDetails.isNotEmpty
                      ? '${senderDetails['firstName']} ${senderDetails['lastName']}'
                      : 'Unknown';
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: paddingHorizontal,
                  vertical: 4,
                ),
                child: Card(
                  elevation: 2,
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: avatarRadius,
                      backgroundColor: const Color(0xFFF3F2EF),
                      child: Text(
                        senderName.isNotEmpty
                            ? senderName[0].toUpperCase()
                            : '',
                        style: GoogleFonts.roboto(
                          fontSize: avatarRadius * 0.75,
                          color: const Color(0xFF333333),
                        ),
                      ),
                    ),
                    title: Text(
                      senderName,
                      style: GoogleFonts.roboto(
                        fontSize: fontSizeTitle,
                        color: const Color(0xFF333333),
                      ),
                    ),
                    subtitle: Text(
                      request.content,
                      style: GoogleFonts.roboto(
                        fontSize: fontSizeTitle - 2,
                        color: const Color(0xFF666666),
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          onPressed: () => _acceptMessageRequest(request),
                          child: Text(
                            'Accept',
                            style: GoogleFonts.roboto(
                              color: const Color(0xFF0A66C2),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _declineMessageRequest(request),
                          child: Text(
                            'Decline',
                            style: GoogleFonts.roboto(color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const Divider(),
          ],
          // Search and Connections Section
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: paddingHorizontal,
              vertical: 8,
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'To',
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
                final connections = connectionsAsync.asData?.value ?? [];
                setState(() {
                  _filteredConnections =
                      connections.where((connection) {
                        final name = connection['name']?.toString() ?? '';
                        return name.toLowerCase().contains(value.toLowerCase());
                      }).toList();
                });
              },
            ),
          ),
          Expanded(
            child: connectionsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Error: $error')),
              data: (connections) {
                final displayConnections =
                    _searchController.text.isEmpty
                        ? connections
                        : _filteredConnections;
                if (displayConnections.isEmpty) {
                  return const Center(child: Text('No connections available.'));
                }
                return ListView.builder(
                  itemCount: displayConnections.length,
                  itemBuilder: (context, index) {
                    final connection = displayConnections[index];
                    final connectionName =
                        connection['name']?.toString() ?? 'Unknown';
                    final profilePictureUrl =
                        connection['profilePictureUrl']?.toString();
                    return ListTile(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: paddingHorizontal,
                        vertical: 4,
                      ),
                      leading: CircleAvatar(
                        radius: avatarRadius,
                        backgroundColor: const Color(0xFFF3F2EF),
                        backgroundImage:
                            profilePictureUrl != null
                                ? CachedNetworkImageProvider(profilePictureUrl)
                                : null,
                        child:
                            profilePictureUrl == null
                                ? Text(
                                  connectionName.isNotEmpty
                                      ? connectionName[0].toUpperCase()
                                      : '',
                                  style: GoogleFonts.roboto(
                                    fontSize: avatarRadius * 0.75,
                                    color: const Color(0xFF333333),
                                  ),
                                )
                                : null,
                      ),
                      title: Text(
                        connectionName,
                        style: GoogleFonts.roboto(
                          fontSize: fontSizeTitle,
                          color: const Color(0xFF333333),
                        ),
                      ),
                      onTap: () async {
                        try {
                          final messagingNotifier = ref.read(
                            messagingNotifierProvider.notifier,
                          );
                          final connectionState = ref.read(connectionProvider);
                          final currentUserId = await userSessionService.userId;
                          final otherUserId = connection['id']!.toString();
                          final isConnected = connectionState.accepted.any(
                            (conn) =>
                                (conn.from == currentUserId &&
                                    conn.to == otherUserId) ||
                                (conn.to == currentUserId &&
                                    conn.from == otherUserId),
                          );

                          if (isConnected) {
                            //await messagingNotifier.startnewchat(otherUserId);
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => ChatScreen(
                                      connectionId: otherUserId,
                                      connectionName: connectionName,
                                      profilePictureUrl: profilePictureUrl,
                                      folderId: null,
                                    ),
                              ),
                            );
                          } else {
                            await messagingNotifier.sendMessageRequest(
                              otherUserId,
                              'Hey! Let\'s chat',
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Message request sent to $connectionName',
                                ),
                              ),
                            );
                            Navigator.pop(context);
                          }
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Failed to start conversation: $e'),
                            ),
                          );
                        }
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
