import 'package:project/core/models/user.dart';
import 'package:project/provider/connection_prov.dart';

abstract class ConnectionsRepository {
  Future<List<Connection>> sendConnectionRequest(
    String userId,
    String message,
  ); // Added message parameter
  Future<Connection> acceptConnectionRequest(String connectionId);
  Future<Connection> declineConnectionRequest(String connectionId);
  Future<void> removeConnection(String connectionId);
  Future<List<Connection>> getConnections();
  Future<List<Connection>> getPendingRequests();
  Future<List<User>> getSentRequests();
  Future<void> followUser(String userId);
  Future<void> unfollowUser(String userId);
  Future<List<Follow>> getFollowingList();
  Future<List<Follow>> getFollowersList();
  Future<List<Follow>> getFollows();
  Future<List<Map<String, dynamic>>> getBlockedUsers();
  Future<Map<String, dynamic>> blockUser(String userId);
  Future<void> unblockUser(String userId);
  Future<List<Connection>> getPendingConnections(String userId);
  Future<List<Connection>> getAcceptedConnections(String userId);

  Future<Map<String, dynamic>> sendMessageRequestToNonConnection({
    required String receiverId,
    required String message,
  });

  Future<List<Map<String, dynamic>>> getPendingMessageRequests();

  Future<Map<String, dynamic>> acceptMessageRequest(String requestId);

  Future<Map<String, dynamic>> declineMessageRequest(String requestId);

  Future<List<User>> searchUsers({
    String? query,
    String? filter,
    String? company,
    String? industry,
    String? jobTitle,
    String? location,
    String? skills,
  });
  void dispose();
}
