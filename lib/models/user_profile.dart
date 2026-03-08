/// UserProfile represents the profile data for a user in the application.
/// It includes details like display name, username, bio, and social stats.
class UserProfile {
  // The name shown on the user's profile page.
  final String displayName;
  
  // The unique identifier for the user (e.g., '@username').
  final String username;
  
  // The URL for the user's profile picture.
  final String avatarUrl;
  
  // The URL for the user's profile cover/background image.
  final String coverUrl;
  
  // A short biography or description about the user.
  final String bio;
  
  // Number of posts created by the user.
  final String postCount;
  
  // Total number of followers the user has.
  final String followerCount;
  
  // Total number of users this user is following.
  final String followingCount;
  
  // Whether the user's profile is verified.
  final bool isVerified;

  const UserProfile({
    required this.displayName,
    required this.username,
    required this.avatarUrl,
    required this.coverUrl,
    required this.bio,
    required this.postCount,
    required this.followerCount,
    required this.followingCount,
    this.isVerified = false,
  });

  /// Creates a copy of the current UserProfile with some fields updated.
  /// Useful for state management and updating specific profile details.
  UserProfile copyWith({
    String? displayName,
    String? bio,
    String? username,
    String? avatarUrl,
    String? coverUrl,
  }) {
    return UserProfile(
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      username: username ?? this.username,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      coverUrl: coverUrl ?? this.coverUrl,
      postCount: postCount,
      followerCount: followerCount,
      followingCount: followingCount,
      isVerified: isVerified,
    );
  }

  /// A static demo profile used for initial UI development and fallback.
  static const UserProfile demo = UserProfile(
    displayName: 'Aries Maroliña',
    username: '@aries',
    avatarUrl: 'https://picsum.photos/300/300?random=400',
    coverUrl: 'https://picsum.photos/900/420?random=300',
    bio: '✈️ Travel • 🍳 Food • 📸 Photography',
    postCount: '156',
    followerCount: '12.5k',
    followingCount: '843',
    isVerified: true,
  );
}
