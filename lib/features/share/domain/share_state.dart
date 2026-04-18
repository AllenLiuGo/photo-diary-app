import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../diary/domain/diary_state.dart'; // 复用 firestoreProvider / currentUserIdProvider

// ─── 分享范围 ────────────────────────────────────────────────────────────────

enum ShareScope { public_, friends, private_ }

extension ShareScopeExt on ShareScope {
  String get label {
    switch (this) {
      case ShareScope.public_:  return '公域发布';
      case ShareScope.friends:  return '朋友圈';
      case ShareScope.private_: return '私域';
    }
  }
  String get emoji {
    switch (this) {
      case ShareScope.public_:  return '🌐';
      case ShareScope.friends:  return '👥';
      case ShareScope.private_: return '🔒';
    }
  }
  String get col {
    switch (this) {
      case ShareScope.public_:  return 'shared_public';
      case ShareScope.friends:  return 'shared_friends';
      case ShareScope.private_: return 'shared_private';
    }
  }
}

// ─── 评论 ────────────────────────────────────────────────────────────────────

class ShareComment {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String content;
  final DateTime createdAt;

  const ShareComment({
    required this.id,
    required this.userId,
    required this.userName,
    this.userAvatar = '',
    required this.content,
    required this.createdAt,
  });

  factory ShareComment.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ShareComment(
      id: doc.id,
      userId: d['userId'] ?? '',
      userName: d['userName'] ?? '匿名',
      userAvatar: d['userAvatar'] ?? '',
      content: d['content'] ?? '',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId,
    'userName': userName,
    'userAvatar': userAvatar,
    'content': content,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}

// ─── 分享条目 ─────────────────────────────────────────────────────────────────

class SharedEntry {
  final String id;
  final String diaryId;
  final String userId;
  final String userName;
  final String userAvatar;
  final String title;
  final String content;
  final DateTime date;
  final List<String> imageUrls;
  final List<String> tags;
  final String mood;
  final ShareScope scope;
  final int likes;
  final int commentCount;
  final int collections;
  final List<String> likedUserIds;
  final List<String> collectedUserIds;
  // 关联的日记 ID 列表
  final List<String> relatedDiaryIds;

  const SharedEntry({
    required this.id,
    required this.diaryId,
    required this.userId,
    required this.userName,
    this.userAvatar = '',
    required this.title,
    required this.content,
    required this.date,
    this.imageUrls = const [],
    this.tags = const [],
    this.mood = 'neutral',
    required this.scope,
    this.likes = 0,
    this.commentCount = 0,
    this.collections = 0,
    this.likedUserIds = const [],
    this.collectedUserIds = const [],
    this.relatedDiaryIds = const [],
  });

  factory SharedEntry.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return SharedEntry(
      id: doc.id,
      diaryId: d['diaryId'] ?? '',
      userId: d['userId'] ?? '',
      userName: d['userName'] ?? '匿名',
      userAvatar: d['userAvatar'] ?? '',
      title: d['title'] ?? '',
      content: d['content'] ?? '',
      date: (d['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      imageUrls: List<String>.from(d['imageUrls'] ?? []),
      tags: List<String>.from(d['tags'] ?? []),
      mood: d['mood'] ?? 'neutral',
      scope: ShareScope.values.firstWhere(
        (s) => s.name == d['scope'],
        orElse: () => ShareScope.public_,
      ),
      likes: d['likes'] ?? 0,
      commentCount: d['commentCount'] ?? 0,
      collections: d['collections'] ?? 0,
      likedUserIds: List<String>.from(d['likedUserIds'] ?? []),
      collectedUserIds: List<String>.from(d['collectedUserIds'] ?? []),
      relatedDiaryIds: List<String>.from(d['relatedDiaryIds'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'diaryId': diaryId,
    'userId': userId,
    'userName': userName,
    'userAvatar': userAvatar,
    'title': title,
    'content': content,
    'date': Timestamp.fromDate(date),
    'imageUrls': imageUrls,
    'tags': tags,
    'mood': mood,
    'scope': scope.name,
    'likes': likes,
    'commentCount': commentCount,
    'collections': collections,
    'likedUserIds': likedUserIds,
    'collectedUserIds': collectedUserIds,
    'relatedDiaryIds': relatedDiaryIds,
  };

  SharedEntry copyWith({
    int? likes,
    int? commentCount,
    int? collections,
    List<String>? likedUserIds,
    List<String>? collectedUserIds,
    List<String>? relatedDiaryIds,
  }) => SharedEntry(
    id: id, diaryId: diaryId, userId: userId, userName: userName,
    userAvatar: userAvatar, title: title, content: content, date: date,
    imageUrls: imageUrls, tags: tags, mood: mood, scope: scope,
    likes: likes ?? this.likes,
    commentCount: commentCount ?? this.commentCount,
    collections: collections ?? this.collections,
    likedUserIds: likedUserIds ?? this.likedUserIds,
    collectedUserIds: collectedUserIds ?? this.collectedUserIds,
    relatedDiaryIds: relatedDiaryIds ?? this.relatedDiaryIds,
  );
}

// ─── 当前 Tab ─────────────────────────────────────────────────────────────────

final shareTabProvider = StateProvider<int>((ref) => 0);

// ─── 评论列表 Provider ────────────────────────────────────────────────────────

final commentsProvider = FutureProvider.family<List<ShareComment>, ({String col, String entryId})>(
  (ref, args) async {
    final snap = await FirebaseFirestore.instance
        .collection(args.col)
        .doc(args.entryId)
        .collection('comments')
        .orderBy('createdAt', descending: false)
        .get();
    return snap.docs.map(ShareComment.fromFirestore).toList();
  },
);

// ─── 分享 Notifier ────────────────────────────────────────────────────────────

class ShareNotifier extends StateNotifier<AsyncValue<List<SharedEntry>>> {
  final FirebaseFirestore _db;
  final String _uid;
  ShareScope _currentScope = ShareScope.public_;

  ShareNotifier(this._db, this._uid) : super(const AsyncValue.loading()) {
    _load(ShareScope.public_);
  }

  Future<void> _load(ShareScope scope) async {
    _currentScope = scope;
    state = const AsyncValue.loading();
    try {
      final snap = await _db
          .collection(scope.col)
          .orderBy('date', descending: true)
          .limit(40)
          .get();
      state = AsyncValue.data(snap.docs.map(SharedEntry.fromFirestore).toList());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> switchTab(int index) => _load(ShareScope.values[index]);

  Future<void> refresh() => _load(_currentScope);

  /// 发布日记到指定范围
  Future<void> publish({
    required String diaryId,
    required String title,
    required String content,
    required DateTime date,
    required List<String> imageUrls,
    required List<String> tags,
    required String mood,
    required ShareScope scope,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    final entry = SharedEntry(
      id: '',
      diaryId: diaryId,
      userId: _uid,
      userName: user?.displayName ?? user?.email ?? '匿名',
      userAvatar: user?.photoURL ?? '',
      title: title,
      content: content,
      date: date,
      imageUrls: imageUrls,
      tags: tags,
      mood: mood,
      scope: scope,
    );
    await _db.collection(scope.col).add(entry.toFirestore());
    if (scope == _currentScope) await _load(scope);
  }

  /// 点赞 / 取消点赞
  Future<void> toggleLike(SharedEntry entry) async {
    final ref = _db.collection(entry.scope.col).doc(entry.id);
    final hasLiked = entry.likedUserIds.contains(_uid);
    await ref.update({
      'likes': FieldValue.increment(hasLiked ? -1 : 1),
      'likedUserIds': hasLiked
          ? FieldValue.arrayRemove([_uid])
          : FieldValue.arrayUnion([_uid]),
    });
    _patchLocal(entry.id, (e) => e.copyWith(
      likes: e.likes + (hasLiked ? -1 : 1),
      likedUserIds: hasLiked
          ? (List.of(e.likedUserIds)..remove(_uid))
          : [...e.likedUserIds, _uid],
    ));
  }

  /// 收藏 / 取消收藏
  Future<void> toggleCollect(SharedEntry entry) async {
    final ref = _db.collection(entry.scope.col).doc(entry.id);
    final has = entry.collectedUserIds.contains(_uid);
    await ref.update({
      'collections': FieldValue.increment(has ? -1 : 1),
      'collectedUserIds': has
          ? FieldValue.arrayRemove([_uid])
          : FieldValue.arrayUnion([_uid]),
    });
    _patchLocal(entry.id, (e) => e.copyWith(
      collections: e.collections + (has ? -1 : 1),
      collectedUserIds: has
          ? (List.of(e.collectedUserIds)..remove(_uid))
          : [...e.collectedUserIds, _uid],
    ));
  }

  /// 发表评论
  Future<void> addComment(SharedEntry entry, String text) async {
    final user = FirebaseAuth.instance.currentUser;
    final comment = ShareComment(
      id: '',
      userId: _uid,
      userName: user?.displayName ?? user?.email ?? '匿名',
      userAvatar: user?.photoURL ?? '',
      content: text,
      createdAt: DateTime.now(),
    );
    final ref = _db.collection(entry.scope.col).doc(entry.id);
    await ref.collection('comments').add(comment.toFirestore());
    await ref.update({'commentCount': FieldValue.increment(1)});
    _patchLocal(entry.id, (e) => e.copyWith(commentCount: e.commentCount + 1));
  }

  /// 添加关联日记
  Future<void> addRelated(SharedEntry entry, String relatedDiaryId) async {
    if (entry.relatedDiaryIds.contains(relatedDiaryId)) return;
    final ref = _db.collection(entry.scope.col).doc(entry.id);
    await ref.update({
      'relatedDiaryIds': FieldValue.arrayUnion([relatedDiaryId]),
    });
    _patchLocal(entry.id, (e) => e.copyWith(
      relatedDiaryIds: [...e.relatedDiaryIds, relatedDiaryId],
    ));
  }

  void _patchLocal(String id, SharedEntry Function(SharedEntry) fn) {
    state.whenData((list) {
      state = AsyncValue.data([
        for (final e in list) e.id == id ? fn(e) : e,
      ]);
    });
  }
}

final shareProvider =
    StateNotifierProvider<ShareNotifier, AsyncValue<List<SharedEntry>>>((ref) {
  return ShareNotifier(
    ref.watch(firestoreProvider),
    ref.watch(currentUserIdProvider),
  );
});
