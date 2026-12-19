import 'dart:typed_data';

import 'package:lyxa_live/src/features/auth/domain/entities/app_user_entity.dart';
import 'package:lyxa_live/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:lyxa_live/src/features/home/domain/repositories/home_repository.dart';
import 'package:lyxa_live/src/features/post/domain/entities/comment_entity.dart';
import 'package:lyxa_live/src/features/post/domain/entities/post_entity.dart';
import 'package:lyxa_live/src/features/post/domain/repositories/post_repository.dart';
import 'package:lyxa_live/src/features/profile/domain/entities/profile_user_entity.dart';
import 'package:lyxa_live/src/features/profile/domain/repositories/profile_repository.dart';
import 'package:lyxa_live/src/features/search/domain/repositories/search_repository.dart';
import 'package:lyxa_live/src/features/storage/domain/repositories/storage_repository.dart';
import 'package:lyxa_live/src/shared/entities/result/result.dart';

/// Enable with `--dart-define=MOCK_PREVIEW=true` to run the app UI
/// without a configured Firebase backend.
const bool kMockPreviewMode = bool.fromEnvironment(
  'MOCK_PREVIEW',
  defaultValue: false,
);

/// Shared in-memory dataset for offline/mock preview mode.
class MockPreviewStore {
  MockPreviewStore._();
  static final MockPreviewStore instance = MockPreviewStore._();

  ProfileUserEntity? _currentUser;
  late final Map<String, ProfileUserEntity> users = _createSeedUsers();
  late final List<PostEntity> posts = _createSeedPosts();
  final Map<String, AppUserEntity> _savedUsers = {};

  ProfileUserEntity? get currentUser {
    _currentUser ??= users['user_1'];
    return _currentUser;
  }

  set currentUser(ProfileUserEntity? user) {
    _currentUser = user;
  }

  bool _loggedOut = false;

  ProfileUserEntity? getActiveUser() => _loggedOut ? null : currentUser;

  void signInAs(ProfileUserEntity user) {
    _loggedOut = false;
    _currentUser = user;
  }

  void signOut() {
    _loggedOut = true;
  }

  static Map<String, ProfileUserEntity> _createSeedUsers() {
    return {
      'user_1': ProfileUserEntity(
        uid: 'user_1',
        email: 'demo@lyxa.live',
        name: 'Aarav Mehta',
        searchableName: 'aarav mehta',
        bio: 'Previewing social in offline mock mode.',
        profileImageUrl: 'https://picsum.photos/seed/lyxa-user-1/400/400',
        followers: ['user_2', 'user_3'],
        following: ['user_2'],
      ),
      'user_2': ProfileUserEntity(
        uid: 'user_2',
        email: 'maya@lyxa.live',
        name: 'Maya Kapoor',
        searchableName: 'maya kapoor',
        bio: 'Chasing golden hour light & good coffee.',
        profileImageUrl: 'https://picsum.photos/seed/lyxa-user-2/400/400',
        followers: ['user_1'],
        following: ['user_1', 'user_3'],
      ),
      'user_3': ProfileUserEntity(
        uid: 'user_3',
        email: 'rohan@lyxa.live',
        name: 'Rohan Das',
        searchableName: 'rohan das',
        bio: 'Flutter enthusiast & weekend hiker.',
        profileImageUrl: 'https://picsum.photos/seed/lyxa-user-3/400/400',
        followers: ['user_2'],
        following: ['user_1'],
      ),
    };
  }

  static List<PostEntity> _createSeedPosts() {
    final now = DateTime.now();
    return [
      PostEntity(
        id: 'post_1',
        userId: 'user_2',
        userName: 'Maya Kapoor',
        userProfileImageUrl: 'https://picsum.photos/seed/lyxa-user-2/400/400',
        captionText: 'Golden hour by the coast — quiet waves and warm skies.',
        imageUrl: 'https://picsum.photos/seed/lyxa-post-1/900/900',
        timestamp: now.subtract(const Duration(minutes: 25)),
        likes: ['user_1', 'user_3'],
        comments: [
          CommentEntity(
            id: 'c_1',
            postId: 'post_1',
            userId: 'user_1',
            userName: 'Aarav Mehta',
            text: 'Love the colors in this shot!',
            timestamp: now.subtract(const Duration(minutes: 12)),
          ),
        ],
      ),
      PostEntity(
        id: 'post_2',
        userId: 'user_3',
        userName: 'Rohan Das',
        userProfileImageUrl: 'https://picsum.photos/seed/lyxa-user-3/400/400',
        captionText: 'Early morning ridge hike above the clouds.',
        imageUrl: 'https://picsum.photos/seed/lyxa-post-2/900/900',
        timestamp: now.subtract(const Duration(hours: 3)),
        likes: ['user_2'],
        comments: [],
      ),
      PostEntity(
        id: 'post_3',
        userId: 'user_1',
        userName: 'Aarav Mehta',
        userProfileImageUrl: 'https://picsum.photos/seed/lyxa-user-1/400/400',
        captionText: 'Testing the social feed on device (mock preview data).',
        imageUrl: 'https://picsum.photos/seed/lyxa-post-3/900/900',
        timestamp: now.subtract(const Duration(days: 1)),
        likes: ['user_2', 'user_3'],
        comments: [
          CommentEntity(
            id: 'c_2',
            postId: 'post_3',
            userId: 'user_2',
            userName: 'Maya Kapoor',
            text: 'Looks super smooth!',
            timestamp: now.subtract(const Duration(hours: 20)),
          ),
        ],
      ),
    ];
  }
}

class MockAuthRepository implements AuthRepository {
  final MockPreviewStore _store = MockPreviewStore.instance;

  @override
  Future<Result<ProfileUserEntity>> loginWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final user = _store.users['user_1']!;
    _store.signInAs(user);
    return Result.success(data: user);
  }

  @override
  Future<Result<AppUserEntity>> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    final newUser = ProfileUserEntity(
      uid: 'user_${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      name: name,
      searchableName: name.toLowerCase(),
      bio: 'New to social (preview mode).',
      profileImageUrl: 'https://picsum.photos/seed/lyxa-new-user/400/400',
      followers: [],
      following: [],
    );
    _store.users[newUser.uid] = newUser;
    _store.signInAs(newUser);
    return Result.success(data: newUser);
  }

  @override
  Future<Result<ProfileUserEntity?>> getCurrentUser() async {
    return Result.success(data: _store.getActiveUser());
  }

  @override
  Future<void> logOut() async {
    _store.signOut();
  }

  @override
  Future<Result<bool>> updateProfileImageUrl({
    required String userId,
    required String profileImageUrl,
  }) async {
    final existing = _store.users[userId];
    if (existing != null) {
      _store.users[userId] = ProfileUserEntity(
        uid: existing.uid,
        email: existing.email,
        name: existing.name,
        searchableName: existing.searchableName,
        bio: existing.bio,
        profileImageUrl: profileImageUrl,
        followers: existing.followers,
        following: existing.following,
        isPrivate: existing.isPrivate,
      );
    }
    return Result.success(data: true);
  }

  @override
  Future<Result<AppUserEntity>> getSavedUser({
    required String storageKey,
  }) async {
    final user = _store._savedUsers[storageKey];
    if (user == null) {
      return Result.error('No saved user in preview mode.');
    }
    return Result.success(data: user);
  }

  @override
  Future<void> saveUserToLocalStorage({
    required String storageKey,
    required AppUserEntity user,
  }) async {
    _store._savedUsers[storageKey] = user;
  }
}

class MockHomeRepository implements HomeRepository {
  final MockPreviewStore _store = MockPreviewStore.instance;

  @override
  Future<Result<List<PostEntity>>> getAllPosts() async {
    return Result.success(data: List<PostEntity>.from(_store.posts));
  }
}

class MockPostRepository implements PostRepository {
  final MockPreviewStore _store = MockPreviewStore.instance;

  @override
  Future<Result<List<PostEntity>>> getAllPosts() async {
    final sorted = List<PostEntity>.from(_store.posts)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return Result.success(data: sorted);
  }

  @override
  Future<Result<List<PostEntity>>> getPostsForUser({
    required String userId,
  }) async {
    final userPosts = _store.posts.where((p) => p.userId == userId).toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return Result.success(data: userPosts);
  }

  @override
  Future<Result<void>> addPost({required PostEntity newPost}) async {
    _store.posts.insert(0, newPost);
    return Result.voidSuccess();
  }

  @override
  Future<Result<void>> removePost({required String postId}) async {
    _store.posts.removeWhere((p) => p.id == postId);
    return Result.voidSuccess();
  }

  @override
  Future<Result<void>> togglePostLike({
    required String postId,
    required String userId,
  }) async {
    final index = _store.posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final likes = _store.posts[index].likes;
      if (likes.contains(userId)) {
        likes.remove(userId);
      } else {
        likes.add(userId);
      }
    }
    return Result.voidSuccess();
  }

  @override
  Future<Result<void>> addCommentToPost({
    required String postId,
    required CommentEntity comment,
  }) async {
    final index = _store.posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      _store.posts[index].comments.add(comment);
    }
    return Result.voidSuccess();
  }

  @override
  Future<Result<void>> removeCommentFromPost({
    required String postId,
    required String commentId,
  }) async {
    final index = _store.posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      _store.posts[index].comments.removeWhere((c) => c.id == commentId);
    }
    return Result.voidSuccess();
  }
}

class MockProfileRepository implements ProfileRepository {
  final MockPreviewStore _store = MockPreviewStore.instance;

  @override
  Future<Result<ProfileUserEntity?>> getUserProfileById({
    required String userId,
  }) async {
    return Result.success(data: _store.users[userId]);
  }

  @override
  Future<Result<void>> updateProfile({
    required ProfileUserEntity updatedProfile,
  }) async {
    _store.users[updatedProfile.uid] = updatedProfile;
    if (_store.currentUser?.uid == updatedProfile.uid) {
      _store.currentUser = updatedProfile;
    }
    return Result.voidSuccess();
  }

  @override
  Future<Result<void>> toggleFollow({
    required String appUserId,
    required String targetUserId,
  }) async {
    final appUser = _store.users[appUserId];
    final targetUser = _store.users[targetUserId];
    if (appUser == null || targetUser == null) return Result.voidSuccess();

    if (appUser.following.contains(targetUserId)) {
      appUser.following.remove(targetUserId);
      targetUser.followers.remove(appUserId);
    } else {
      appUser.following.add(targetUserId);
      targetUser.followers.add(appUserId);
    }
    return Result.voidSuccess();
  }
}

class MockSearchRepository implements SearchRepository {
  final MockPreviewStore _store = MockPreviewStore.instance;

  @override
  Future<Result<List<ProfileUserEntity?>>> searchUsers(String query) async {
    final q = query.toLowerCase();
    final matches = _store.users.values
        .where((u) => u.searchableName.contains(q) || u.name.toLowerCase().contains(q))
        .toList();
    return Result.success(data: matches);
  }
}

class MockStorageRepository implements StorageRepository {
  @override
  Future<Result<String>> uploadProfileImage({
    required Uint8List? imageFileBytes,
    required String fileName,
  }) async {
    return Result.success(
      data: 'https://picsum.photos/seed/lyxa-profile-$fileName/400/400',
    );
  }

  @override
  Future<Result<String>> uploadPostImage({
    required Uint8List? imageFileBytes,
    required String fileName,
  }) async {
    return Result.success(
      data: 'https://picsum.photos/seed/lyxa-post-$fileName/900/900',
    );
  }

  @override
  Future<Result<void>> deleteImageByUrl({required String downloadUrl}) async {
    return Result.voidSuccess();
  }

  @override
  Future<String?> uploadProfileImageMobile(String path, String fileName) async =>
      'https://picsum.photos/seed/lyxa-profile-$fileName/400/400';

  @override
  Future<String?> uploadProfileImageWeb(
          Uint8List fileBytes, String fileName) async =>
      'https://picsum.photos/seed/lyxa-profile-$fileName/400/400';

  @override
  Future<String?> uploadPostImageMobile(String path, String fileName) async =>
      'https://picsum.photos/seed/lyxa-post-$fileName/900/900';

  @override
  Future<String?> uploadPostImageWeb(
          Uint8List fileBytes, String fileName) async =>
      'https://picsum.photos/seed/lyxa-post-$fileName/900/900';
}
