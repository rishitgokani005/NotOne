import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';

final firestoreServiceProvider = Provider((ref) => FirestoreService());

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- User Operations ---
  Future<void> saveUser(AppUser user) async {
    await _db.collection('users').doc(user.id).set(user.toMap(), SetOptions(merge: true));
  }

  Stream<AppUser?> getUserStream(String userId) {
    return _db.collection('users').doc(userId).snapshots().map((snap) => 
      snap.exists ? AppUser.fromMap(snap.data()!) : null);
  }

  // --- Group Operations ---
  Future<void> createGroup(SharedGroup group) async {
    await _db.collection('groups').doc(group.id).set(group.toMap());
  }

  Future<void> updateGroupMembers(String groupId, List<GroupMember> members) async {
    await _db.collection('groups').doc(groupId).update({
      'members': members.map((m) => m.toMap()).toList(),
      'memberIds': members.map((m) => m.id).toList(),
    });
  }

  Future<SharedGroup?> getGroupByCode(String code) async {
    final query = await _db.collection('groups').where('inviteCode', isEqualTo: code).limit(1).get();
    if (query.docs.isEmpty) return null;
    
    final doc = query.docs.first;
    return SharedGroup.fromMap(doc.data(), []);
  }

  Stream<List<SharedGroup>> getGroupsStream(String userId) {
    return _db.collection('groups')
      .where('memberIds', arrayContains: userId)
      .snapshots()
      .map((snap) => snap.docs.map((doc) => SharedGroup.fromMap(doc.data(), [])).toList());
  }

  // --- Expense Operations ---
  Future<void> addExpense(String groupId, Expense expense) async {
    final groupRef = _db.collection('groups').doc(groupId);
    final expenseRef = groupRef.collection('expenses').doc(expense.id);

    await _db.runTransaction((transaction) async {
      final groupSnap = await transaction.get(groupRef);
      if (!groupSnap.exists) return;

      final groupData = groupSnap.data()!;
      final List<dynamic> memberMaps = groupData['members'];
      final List<GroupMember> members = memberMaps.map((m) => GroupMember.fromMap(m)).toList();

      // Update balances
      // 1. Payer gets back the totalAmount (minus their own share)
      // 2. Each participant owes their share
      
      for (int i = 0; i < members.length; i++) {
        final memberId = members[i].id;
        double balanceChange = 0;

        if (memberId == expense.paidBy) {
          balanceChange += expense.totalAmount;
        }

        if (expense.splits.containsKey(memberId)) {
          balanceChange -= expense.splits[memberId]!;
        }

        members[i] = GroupMember(
          id: memberId,
          name: members[i].name,
          balance: members[i].balance + balanceChange,
        );
      }

      transaction.set(expenseRef, expense.toMap());
      transaction.update(groupRef, {
        'members': members.map((m) => m.toMap()).toList(),
      });
    });
  }

  Stream<List<Expense>> getExpensesStream(String groupId) {
    return _db.collection('groups').doc(groupId).collection('expenses')
      .orderBy('timestamp', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((doc) => Expense.fromMap(doc.data())).toList());
  }
}
