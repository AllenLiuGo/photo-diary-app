import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DiaryEntry {
  final String id;
  final String title;
  final String content;
  final DateTime date;
  final List<String> imageUrls;
  final List<String> tags;
  final String mood;
  final String? userId;

  DiaryEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    this.imageUrls = const [],
    this.tags = const [],
    this.mood = 'neutral',
    this.userId,
  });

  factory DiaryEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DiaryEntry(
      id: doc.id,
      title: data['title'] ?? '',
      content: data['content'] ?? '',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      tags: List<String>.from(data['tags'] ?? []),
      mood: data['mood'] ?? 'neutral',
      userId: data['userId'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'title': title,
    'content': content,
    'date': Timestamp.fromDate(date),
    'imageUrls': imageUrls,
    'tags': tags,
    'mood': mood,
    'userId': userId,
  };
}

class DiaryNotifier extends StateNotifier<AsyncValue<List<DiaryEntry>>> {
  final FirebaseFirestore _firestore;
  final String _userId;

  DiaryNotifier(this._firestore, this._userId) : super(const AsyncValue.loading()) {
    _loadDiaries();
  }

  Future<void> _loadDiaries() async {
    try {
      final snapshot = await _firestore
          .collection('diaries')
          .where('userId', isEqualTo: _userId)
          .orderBy('date', descending: true)
          .get();
      state = AsyncValue.data(
        snapshot.docs.map((doc) => DiaryEntry.fromFirestore(doc)).toList(),
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addDiary(DiaryEntry entry) async {
    try {
      await _firestore.collection('diaries').add(entry.toFirestore());
      await _loadDiaries();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateDiary(DiaryEntry entry) async {
    try {
      await _firestore.collection('diaries').doc(entry.id).update(entry.toFirestore());
      await _loadDiaries();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteDiary(String id) async {
    try {
      await _firestore.collection('diaries').doc(id).delete();
      await _loadDiaries();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() => _loadDiaries();
}

final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);
final currentUserIdProvider = Provider<String>((ref) {
  return FirebaseAuth.instance.currentUser?.uid ?? '';
});
final diaryProvider = StateNotifierProvider<DiaryNotifier, AsyncValue<List<DiaryEntry>>>((ref) {
  return DiaryNotifier(ref.watch(firestoreProvider), ref.watch(currentUserIdProvider));
});
