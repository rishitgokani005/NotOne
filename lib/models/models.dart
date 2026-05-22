import 'package:cloud_firestore/cloud_firestore.dart';

enum SplitMode { equal, percentage, fixed, byItem }

class AppUser {
  final String id;
  final String name;
  final String email;
  final String? profilePic;
  final String? upiId;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.profilePic,
    this.upiId,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'profilePic': profilePic,
    'upiId': upiId,
  };

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
    id: map['id'],
    name: map['name'],
    email: map['email'],
    profilePic: map['profilePic'],
    upiId: map['upiId'],
  );
}

class GroupMember {
  final String id;
  final String name;
  final double balance; // Positive means they are owed, negative means they owe

  GroupMember({
    required this.id,
    required this.name,
    this.balance = 0.0,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'balance': balance,
  };

  factory GroupMember.fromMap(Map<String, dynamic> map) => GroupMember(
    id: map['id'],
    name: map['name'],
    balance: (map['balance'] ?? 0.0).toDouble(),
  );
}

class Expense {
  final String id;
  final String description;
  final double totalAmount;
  final String paidBy; // ID of the member
  final DateTime timestamp;
  final Map<String, double> splits; // MemberID -> Amount owed
  final SplitMode mode;
  final List<String> excludedMembers;

  Expense({
    required this.id,
    required this.description,
    required this.totalAmount,
    required this.paidBy,
    required this.timestamp,
    required this.splits,
    required this.mode,
    this.excludedMembers = const [],
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'description': description,
    'totalAmount': totalAmount,
    'paidBy': paidBy,
    'timestamp': Timestamp.fromDate(timestamp),
    'splits': splits,
    'mode': mode.name,
    'excludedMembers': excludedMembers,
  };

  factory Expense.fromMap(Map<String, dynamic> map) => Expense(
    id: map['id'],
    description: map['description'],
    totalAmount: (map['totalAmount'] ?? 0.0).toDouble(),
    paidBy: map['paidBy'],
    timestamp: (map['timestamp'] as Timestamp).toDate(),
    splits: (map['splits'] as Map<String, dynamic>).map((k, v) => MapEntry(k, (v as num).toDouble())),
    mode: SplitMode.values.byName(map['mode']),
    excludedMembers: List<String>.from(map['excludedMembers'] ?? []),
  );
}

class SharedGroup {
  final String id;
  final String name;
  final String inviteCode;
  final String creatorId;
  final List<GroupMember> members;
  final List<String> memberIds;
  final List<Expense> expenses;
  final String category; // Tea Break, Roommate, etc.

  SharedGroup({
    required this.id,
    required this.name,
    required this.inviteCode,
    required this.creatorId,
    required this.members,
    required this.memberIds,
    required this.expenses,
    this.category = 'General',
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'inviteCode': inviteCode,
    'creatorId': creatorId,
    'members': members.map((m) => m.toMap()).toList(),
    'memberIds': memberIds,
    'category': category,
  };

  factory SharedGroup.fromMap(Map<String, dynamic> map, List<Expense> expenseList) => SharedGroup(
    id: map['id'],
    name: map['name'],
    inviteCode: map['inviteCode'],
    creatorId: map['creatorId'],
    members: (map['members'] as List).map((m) => GroupMember.fromMap(m)).toList(),
    memberIds: List<String>.from(map['memberIds'] ?? []),
    expenses: expenseList,
    category: map['category'] ?? 'General',
  );
}
