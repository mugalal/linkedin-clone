/*class NewsFeedNotifier extends StateNotifier<List<Post>> {
  NewsFeedNotifier() : super(_mockPosts());

 /* static List<Post> _mockPosts() {
    return [
      Post(
        id: 'post_1',
        author: User(
          id: 'user_1',
          name: 'John Doe',
          email: 'john.doe@example.com',
          profileImageUrl: 'https://via.placeholder.com/150',
        ),
        content: 'This is a sample post!',
        timestamp: DateTime.now(),
        likes: 10,
        comments: [],
        tags: ['sample', 'post'],
        mediaUrls: ['https://via.placeholder.com/150'],
        type: PostType.image,
        shares: 2,
      ),
      Post(
        author: Author(id: '',email:'',name:'',profileImageUrl: ""),

      ),
    ];
  }*/

  void likePost(String postId) {
    state =
        state.map((post) {
          if (post.id == postId) {
            return post.copyWith(likes: post.likes + 1);
          }
          return post;
        }).toList();
  }

  void sharePost(String postId) {
    state =
        state.map((post) {
          if (post.id == postId) {
            return post.copyWith(shares: post.shares + 1);
          }
          return post;
        }).toList();
  }

  void toggleSavePost(String postId) {
    // Note: isSaved field removed from Post model; handle saving logic differently if needed
    print('Toggle save for post: $postId');
  }
}

final newsFeedProvider = StateNotifierProvider<NewsFeedNotifier, List<Post>>(
  (ref) => NewsFeedNotifier(),
);*/
