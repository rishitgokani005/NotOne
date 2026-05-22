import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';

final groupListProvider = StreamProvider<List<SharedGroup>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  
  return ref.watch(firestoreServiceProvider).getGroupsStream(user.uid);
});

final userProfileProvider = StreamProvider<AppUser?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  
  return ref.watch(firestoreServiceProvider).getUserStream(user.uid);
});

final currentGroupProvider = StateProvider<SharedGroup?>((ref) => null);
