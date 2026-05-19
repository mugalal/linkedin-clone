import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:project/core/services/auth_service.dart';
import 'package:project/features/messaging_comm/data/models/message.dart';
import 'package:project/features/messaging_comm/provider/messaging_provider.dart';
import 'package:project/routes/app_routes.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';
import 'package:project/core/services/compuser.dart';
import 'dart:developer' as dev;

class ChatScreen extends ConsumerStatefulWidget {
  final String connectionId;
  final String connectionName;
  final String? profilePictureUrl;
  final String? folderId;

  const ChatScreen({
    super.key,
    required this.connectionId,
    required this.connectionName,
    this.profilePictureUrl,
    this.folderId,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  bool _isSendingMedia = false;
  Timer? _typingDebounceTimer;
  bool _isUserTyping = false;
  Map<String, dynamic>? _readStatus;
  int _unseenCount = 0;
  Map<String, dynamic>? _participantDetails;
  StreamSubscription? _readStatusSubscription;
  StreamSubscription? _unseenCountSubscription;
  StreamSubscription? _typingStatusSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Fetch initial data
      ref
          .read(messagingNotifierProvider.notifier)
          .markAsRead(widget.connectionId);
      _fetchUnseenCount();
      _fetchReadStatus();
      final participants = await ref
          .read(messagingNotifierProvider.notifier)
          .fetchConversationParticipants([widget.connectionId]);
      setState(() {
        _participantDetails = participants.isNotEmpty ? participants[0] : null;
      });
      _fetchInitialTypingStatus();
      _scrollToBottom();
    });

    // Set up stream subscriptions
    final apiService = ref.read(apiServiceProvider);

    // Listen for typing status updates
    _typingStatusSubscription = apiService.onTypingStatus.listen((typingData) {
      final senderId = typingData['senderId'] as String;
      final isTyping = typingData['isTyping'] as bool;
      if (senderId == widget.connectionId) {
        setState(() {
          _isTyping = isTyping;
        });
      }
    });

    _readStatusSubscription = apiService.onReadStatus.listen((readStatus) {
      if (readStatus['senderId'] == widget.connectionId) {
        setState(() {
          _readStatus = readStatus;
        });
      }
    });

    _unseenCountSubscription = apiService.onUnseenCount.listen((count) {
      setState(() {
        _unseenCount = count;
      });
    });
  }

  Future<void> _fetchInitialTypingStatus() async {
    try {
      final status = await ref
          .read(apiServiceProvider)
          .fetchTypingStatus(widget.connectionId);
      setState(() {
        _isTyping = status['isTyping'] as bool;
      });
    } catch (e) {
      dev.log('Failed to fetch initial typing status: $e', name: 'ChatScreen');
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _typingDebounceTimer?.cancel();
    if (_isTyping) {
      ref
          .read(messagingNotifierProvider.notifier)
          .sendTypingStatus(widget.connectionId, false);
    }
    _readStatusSubscription?.cancel();
    _unseenCountSubscription?.cancel();
    _typingStatusSubscription?.cancel();
    super.dispose();
  }

  Future<void> _sendMedia() async {
    dev.log('Sending media initiated', name: 'ChatScreen');
    final isBlocked = await ref.read(
      blockedStatusProvider(widget.connectionId).future,
    );
    if (isBlocked) {
      dev.log('User is blocked, cannot send media', name: 'ChatScreen');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User is blocked. Unblock to send media.'),
        ),
      );
      return;
    }
    setState(() {
      _isSendingMedia = true;
    });

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'jpg',
          'jpeg',
          'png',
          'mp4',
          'mov',
          'pdf',
          'doc',
          'docx',
        ],
      );

      if (result != null && result.files.single.bytes != null) {
        final bytes = result.files.single.bytes!;
        final fileBase64 = base64Encode(bytes);
        final fileName = result.files.single.name;

        String contentType;
        if ([
          'jpg',
          'jpeg',
          'png',
        ].contains(fileName.split('.').last.toLowerCase())) {
          contentType = 'image';
        } else if ([
          'mp4',
          'mov',
        ].contains(fileName.split('.').last.toLowerCase())) {
          contentType = 'video';
        } else {
          contentType = 'document';
        }
        final String? senderId = await userSessionService.userId;
        if (senderId == null) {
          throw Exception('User ID is null. Please log in again.');
        }

        ref
            .read(apiServiceProvider)
            .sendMediaMessage(
              receiverId: widget.connectionId,
              fileBase64: fileBase64,
              tempId: 'temp-${DateTime.now().millisecondsSinceEpoch}',
              mimetype: contentType,
            );

        _scrollToBottom();
        await _fetchReadStatus();
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = e.toString();
        if (errorMessage.contains('You are blocked by this user')) {
          errorMessage = 'You are blocked by this user and cannot send media.';
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    } finally {
      setState(() {
        _isSendingMedia = false;
      });
    }
  }

  Future<void> _sendMessage() async {
    dev.log(
      'Sending message initiated: ${_messageController.text}',
      name: 'ChatScreen',
    );
    final isBlocked = await ref.read(
      blockedStatusProvider(widget.connectionId).future,
    );
    if (isBlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User is blocked. Unblock to send messages.'),
        ),
      );
      return;
    }
    try {
      if (_messageController.text.isNotEmpty) {
        dev.log('Calling sendMessage API', name: 'ChatScreen');
        final String? senderId = await userSessionService.userId;
        if (senderId == null) {
          throw Exception('User ID is null. Please log in again.');
        }

        await ref
            .read(messagingNotifierProvider.notifier)
            .sendMessage(widget.connectionId, _messageController.text, 'text');
        dev.log('Message sent successfully', name: 'ChatScreen');
        _messageController.clear();
        setState(() {
          _isUserTyping = false;
        });
        ref
            .read(messagingNotifierProvider.notifier)
            .sendTypingStatus(widget.connectionId, false);
        _scrollToBottom();
        await _fetchReadStatus();
      } else {
        dev.log('Message is empty, not sending', name: 'ChatScreen');
      }
    } catch (e) {
      dev.log('Error sending message: $e', name: 'ChatScreen');
      if (mounted) {
        String errorMessage = e.toString();
        if (errorMessage.contains('You are blocked by this user')) {
          errorMessage =
              'You are blocked by this user and cannot send messages.';
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _markAsUnread() async {
    try {
      await ref
          .read(messagingNotifierProvider.notifier)
          .markAsUnread(widget.connectionId);
      await _fetchReadStatus();
      await _fetchUnseenCount();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to mark as unread: $e')));
    }
  }

  Future<void> _toggleBlockUser() async {
    try {
      final isBlocked = await ref.read(
        blockedStatusProvider(widget.connectionId).future,
      );
      if (isBlocked) {
        await ref
            .read(messagingNotifierProvider.notifier)
            .unblockUser(widget.connectionId);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('User unblocked')));
        }
      } else {
        await ref
            .read(messagingNotifierProvider.notifier)
            .blockUser(widget.connectionId);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('User blocked')));
          // Clear any message being composed
          _messageController.clear();
          setState(() {
            // Immediately reflect the blocked state
          });
        }
      }
      ref.invalidate(blockedStatusProvider(widget.connectionId));
      setState(() {}); // Force UI update with the new block status
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to toggle block status: $e')),
        );
      }
    }
  }

  Future<void> _fetchUnseenCount() async {
    try {
      final count =
          await ref.read(messagingNotifierProvider.notifier).getUnseenCount();
      setState(() {
        _unseenCount = count;
      });
    } catch (e) {
      dev.log('Failed to fetch unseen count: $e', name: 'ChatScreen');
    }
  }

  Future<void> _fetchReadStatus() async {
    try {
      final status = await ref
          .read(messagingNotifierProvider.notifier)
          .getReadStatus(widget.connectionId);
      setState(() {
        _readStatus = status;
      });
    } catch (e) {
      dev.log('Failed to fetch read status: $e', name: 'ChatScreen');
    }
  }

  void _debounceTypingStatus(String value) {
    _typingDebounceTimer?.cancel();
    final wasTyping = _isUserTyping;

    if (value.isNotEmpty && !_isUserTyping) {
      _isUserTyping = true;
    } else if (value.isEmpty && _isUserTyping) {
      _isUserTyping = false;
    }

    if (wasTyping != _isUserTyping && _isUserTyping) {
      _typingDebounceTimer = Timer(const Duration(milliseconds: 500), () {
        ref
            .read(messagingNotifierProvider.notifier)
            .sendTypingStatus(widget.connectionId, _isUserTyping);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(messagesProvider(widget.connectionId));
    final typingStatusAsync = ref.watch(
      typingStatusProvider(widget.connectionId),
    );
    final blockedStatusAsync = ref.watch(
      blockedStatusProvider(widget.connectionId),
    );

    final displayName =
        _participantDetails != null
            ? '${_participantDetails!['firstName']} ${_participantDetails!['lastName']}'
            : widget.connectionName;
    final username =
        _participantDetails != null
            ? _participantDetails!['user_name']
            : 'Unknown';

    return messagesAsync.when(
      data: (messages) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Color(0xFF333333)),
              onPressed: () => Navigator.pop(context),
            ),
            title: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFFF3F2EF),
                  backgroundImage:
                      widget.profilePictureUrl != null
                          ? NetworkImage(widget.profilePictureUrl!)
                          : null,
                  child:
                      widget.profilePictureUrl == null
                          ? Text(
                            displayName.isNotEmpty
                                ? displayName[0].toUpperCase()
                                : '',
                            style: GoogleFonts.roboto(
                              fontSize: 12,
                              color: const Color(0xFF333333),
                            ),
                          )
                          : null,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: GoogleFonts.roboto(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF333333),
                        ),
                      ),
                      Text(
                        '@$username',
                        style: GoogleFonts.roboto(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      typingStatusAsync.when(
                        data:
                            (status) =>
                                _isTyping
                                    ? Text(
                                      'Typing...',
                                      style: GoogleFonts.roboto(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    )
                                    : const SizedBox.shrink(),
                        loading: () => const SizedBox.shrink(),
                        error: (error, _) => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              blockedStatusAsync.when(
                data:
                    (isBlocked) => IconButton(
                      icon: Icon(
                        isBlocked ? Icons.lock_open : Icons.lock,
                        color: const Color(0xFF333333),
                      ),
                      onPressed: _toggleBlockUser,
                      tooltip: isBlocked ? 'Unblock User' : 'Block User',
                    ),
                loading: () => const SizedBox.shrink(),
                error: (error, _) => const SizedBox.shrink(),
              ),
              IconButton(
                icon: const Icon(
                  Icons.mark_chat_unread,
                  color: Color(0xFF333333),
                ),
                onPressed: _markAsUnread,
                tooltip: 'Mark as Unread',
              ),
              IconButton(
                icon: const Icon(Icons.create, color: Color(0xFF333333)),
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.newConversation);
                },
              ),
            ],
          ),
          body: Column(
            children: [
              if (_unseenCount > 0)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    'Unseen Messages: $_unseenCount',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              Expanded(
                child:
                    messages.isEmpty
                        ? const Center(child: Text('No messages yet.'))
                        : ListView.builder(
                          controller: _scrollController,
                          reverse: true,
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final message =
                                messages[messages.length - 1 - index];
                            final currentUserId = userSessionService.userId;
                            final isSentByMe = message.isSender ?? false;
                            final showReadReceipt =
                                index == 0 &&
                                isSentByMe &&
                                _readStatus != null &&
                                _readStatus!['id'] == message.id &&
                                _readStatus!['isRead'] == true;

                            return Align(
                              alignment:
                                  isSentByMe
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                              child: Column(
                                crossAxisAlignment:
                                    isSentByMe
                                        ? CrossAxisAlignment.end
                                        : CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 8,
                                    ),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color:
                                          isSentByMe
                                              ? message.status == 'error'
                                                  ? Colors.red.shade300
                                                  : const Color(0xFF0A66C2)
                                              : Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (!isSentByMe &&
                                            _participantDetails != null)
                                          Text(
                                            '@${_participantDetails!['user_name']}',
                                            style: GoogleFonts.roboto(
                                              fontSize: 10,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        if (message.content.isNotEmpty)
                                          Text(
                                            message.content,
                                            style: GoogleFonts.roboto(
                                              color:
                                                  isSentByMe
                                                      ? Colors.white
                                                      : const Color(0xFF333333),
                                              fontSize: 14,
                                            ),
                                          ),
                                        if (message.mediaUrl != null)
                                          _buildMediaWidget(
                                            message,
                                            isSentByMe,
                                          ),
                                        if (message.status == 'sending')
                                          const Text(
                                            'Sending...',
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        if (message.status == 'error')
                                          Text(
                                            message.content,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: Colors.red,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  if (showReadReceipt)
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.done_all,
                                          size: 16,
                                          color: Colors.blue,
                                        ),
                                        const SizedBox(width: 2),
                                        const Text(
                                          'Read',
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.blue,
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
              ),
              blockedStatusAsync.when(
                data: (isBlocked) {
                  if (isBlocked) {
                    return Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.block,
                                size: 48,
                                color: Colors.red,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'User blocked',
                                style: GoogleFonts.roboto(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Unblock to send messages',
                                style: GoogleFonts.roboto(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: _toggleBlockUser,
                                child: const Text('Unblock User'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.attach_file,
                            color: Color(0xFF0A66C2),
                          ),
                          onPressed: _isSendingMedia ? null : _sendMedia,
                        ),
                        Expanded(
                          child: TextField(
                            controller: _messageController,
                            decoration: InputDecoration(
                              hintText: 'Type a message...',
                              hintStyle: GoogleFonts.roboto(color: Colors.grey),
                              filled: true,
                              fillColor: const Color(0xFFF3F2EF),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            onChanged: _debounceTypingStatus,
                            onSubmitted: (_) => _sendMessage(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(
                            Icons.send,
                            color: Color(0xFF0A66C2),
                          ),
                          onPressed:
                              _messageController.text.isNotEmpty
                                  ? _sendMessage
                                  : null,
                        ),
                      ],
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error:
                    (error, _) => Center(
                      child: Text(
                        'Error loading block status: $error',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error:
          (error, stack) =>
              Center(child: Text('Error loading messages: $error')),
    );
  }

  Widget _buildMediaWidget(Message message, bool isSentByMe) {
    if (message.mediaType == 'image') {
      return GestureDetector(
        onTap: () {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Image tapped!')));
        },
        child:
            message.id.startsWith('temp-')
                ? Image.memory(
                  base64Decode(message.mediaUrl!),
                  height: 100,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (context, error, stackTrace) =>
                          const Icon(Icons.error, color: Colors.red),
                )
                : CachedNetworkImage(
                  imageUrl: message.mediaUrl!,
                  height: 100,
                  fit: BoxFit.cover,
                  placeholder:
                      (context, url) =>
                          const Center(child: CircularProgressIndicator()),
                  errorWidget:
                      (context, url, error) =>
                          const Icon(Icons.error, color: Colors.red),
                ),
      );
    } else if (message.mediaType == 'video') {
      return GestureDetector(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Video tapped! Open in external player.'),
            ),
          );
        },
        child: Container(
          height: 100,
          width: 100,
          color: Colors.black12,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Icon(
                Icons.play_circle_filled,
                color: Colors.white,
                size: 40,
              ),
              Positioned(
                bottom: 4,
                right: 4,
                child: Text(
                  message.fileName ?? 'Video',
                  style: GoogleFonts.roboto(
                    color: isSentByMe ? Colors.white : const Color(0xFF333333),
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else if (message.mediaType == 'document') {
      return GestureDetector(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Document tapped! Open in external viewer.'),
            ),
          );
        },
        child: Row(
          children: [
            const Icon(Icons.insert_drive_file, color: Colors.blue, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message.fileName ?? 'Document',
                style: GoogleFonts.roboto(
                  color: isSentByMe ? Colors.white : const Color(0xFF333333),
                  fontSize: 14,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
