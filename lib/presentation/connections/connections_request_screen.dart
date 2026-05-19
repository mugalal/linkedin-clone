import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/features/auth/domain/auth_provider.dart' as auth;
import 'package:project/provider/connection_prov.dart' as conn;

class ConnectionRequestsScreen extends ConsumerStatefulWidget {
  const ConnectionRequestsScreen({super.key});

  @override
  ConsumerState<ConnectionRequestsScreen> createState() =>
      _ConnectionRequestsScreenState();
}

class _ConnectionRequestsScreenState
    extends ConsumerState<ConnectionRequestsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(conn.connectionProvider.notifier).loadConnections();
    });
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(auth.userIdProvider) ?? '';
    final state = ref.watch(conn.connectionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Connection Requests'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed:
                () =>
                    ref
                        .read(conn.connectionProvider.notifier)
                        .loadConnections(),
          ),
        ],
      ),
      body:
          userId.isEmpty
              ? const Center(child: Text('Please log in to view requests'))
              : RefreshIndicator(
                onRefresh:
                    () =>
                        ref
                            .read(conn.connectionProvider.notifier)
                            .loadConnections(),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _SectionHeader(
                      title: 'Received',
                      count: state.pending.length,
                    ),
                    if (state.pending.isEmpty)
                      const _EmptyState(
                        icon: Icons.people_outline,
                        message: 'No pending invitations.',
                      )
                    else
                      ...state.pending.map((request) {
                        return _RequestTile(
                          title: 'Invitation from ${request.from}',
                          subtitle:
                              request.message ?? 'Wants to connect with you',
                          leadingIcon: Icons.person_add_alt_1,
                          primaryActionLabel: 'Accept',
                          secondaryActionLabel: 'Ignore',
                          onPrimary: () async {
                            await ref
                                .read(conn.connectionProvider.notifier)
                                .acceptRequest(request.id);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Connection accepted'),
                              ),
                            );
                          },
                          onSecondary: () async {
                            await ref
                                .read(conn.connectionProvider.notifier)
                                .declineRequest(request.id);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Invitation ignored'),
                              ),
                            );
                          },
                        );
                      }),
                    const SizedBox(height: 24),
                    _SectionHeader(title: 'Sent', count: state.sent.length),
                    if (state.sent.isEmpty)
                      const _EmptyState(
                        icon: Icons.outgoing_mail,
                        message: 'No sent invitations waiting for a response.',
                      )
                    else
                      ...state.sent.map((request) {
                        return _RequestTile(
                          title: 'Invitation to ${request.to}',
                          subtitle: request.message ?? 'Pending response',
                          leadingIcon: Icons.schedule,
                          secondaryActionLabel: 'Withdraw',
                          onSecondary: () async {
                            await ref
                                .read(conn.connectionProvider.notifier)
                                .cancelRequest(
                                  request.from,
                                  request.to,
                                  requestId: request.id,
                                );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Invitation withdrawn'),
                              ),
                            );
                          },
                        );
                      }),
                  ],
                ),
              ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.count});

  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        '$title ($count)',
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _RequestTile extends StatelessWidget {
  const _RequestTile({
    required this.title,
    required this.subtitle,
    required this.leadingIcon,
    this.primaryActionLabel,
    this.secondaryActionLabel,
    this.onPrimary,
    this.onSecondary,
  });

  final String title;
  final String subtitle;
  final IconData leadingIcon;
  final String? primaryActionLabel;
  final String? secondaryActionLabel;
  final VoidCallback? onPrimary;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(child: Icon(leadingIcon)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(color: Colors.grey[700])),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      if (primaryActionLabel != null)
                        ElevatedButton(
                          onPressed: onPrimary,
                          child: Text(primaryActionLabel!),
                        ),
                      if (secondaryActionLabel != null)
                        OutlinedButton(
                          onPressed: onSecondary,
                          child: Text(secondaryActionLabel!),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.grey[500]),
          const SizedBox(height: 8),
          Text(message, style: TextStyle(color: Colors.grey[700])),
        ],
      ),
    );
  }
}
