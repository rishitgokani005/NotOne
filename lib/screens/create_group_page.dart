import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'dart:math';
import '../theme/app_theme.dart';
import '../widgets/premium_widgets.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../models/models.dart';

class CreateJoinGroupPage extends ConsumerStatefulWidget {
  final bool isCreate;
  const CreateJoinGroupPage({super.key, required this.isCreate});

  @override
  ConsumerState<CreateJoinGroupPage> createState() => _CreateJoinGroupPageState();
}

class _CreateJoinGroupPageState extends ConsumerState<CreateJoinGroupPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  String _selectedCategory = 'General';
  bool _isLoading = false;

  final List<Map<String, dynamic>> _categories = [
    {'name': 'General', 'icon': Icons.category},
    {'name': 'Tea Break', 'icon': Icons.coffee},
    {'name': 'Roommate', 'icon': Icons.home},
    {'name': 'Road Trip', 'icon': Icons.directions_car},
    {'name': 'Office', 'icon': Icons.work},
  ];

  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    return List.generate(8, (index) => chars[Random().nextInt(chars.length)]).join();
  }

  Future<void> _handleAction() async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      final firestoreService = ref.read(firestoreServiceProvider);

      if (widget.isCreate) {
        final groupName = _nameController.text.trim();
        if (groupName.isEmpty) throw 'Please enter a group name';

        final newGroup = SharedGroup(
          id: const Uuid().v4(),
          name: groupName,
          inviteCode: _generateInviteCode(),
          creatorId: user.uid,
          category: _selectedCategory,
          members: [
            GroupMember(id: user.uid, name: user.displayName ?? 'Owner', balance: 0),
          ],
          expenses: [],
          memberIds: [],
        );

        await firestoreService.createGroup(newGroup);
        if (mounted) Navigator.pop(context);
      } else {
        final code = _codeController.text.trim().toUpperCase();
        if (code.isEmpty) throw 'Please enter an invite code';

        final group = await firestoreService.getGroupByCode(code);
        if (group == null) throw 'Group not found. Check the code.';

        // Check if already a member
        if (group.members.any((m) => m.id == user.uid)) {
          throw 'You are already a member of this group';
        }

        // Add user as member
        final updatedMembers = List<GroupMember>.from(group.members)
          ..add(GroupMember(id: user.uid, name: user.displayName ?? 'Member', balance: 0));
        
        await firestoreService.updateGroupMembers(group.id, updatedMembers);
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isCreate ? 'Create New Group' : 'Join Group'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: DeepSpaceBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.isCreate) ...[
                _buildTextField(
                  controller: _nameController,
                  label: 'Group Name',
                  hint: 'e.g., Summer Trip 2024',
                  icon: Icons.group_add_rounded,
                ),
                const SizedBox(height: 24),
                const Text('Select Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _buildCategorySelector(),
              ] else ...[
                _buildTextField(
                  controller: _codeController,
                  label: 'Invite Code',
                  hint: 'Enter 8-digit code',
                  icon: Icons.qr_code_rounded,
                  maxLength: 8,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Enter the unique code shared by your friend to join their group and sync expenses.',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _isLoading ? null : _handleAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryLight,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: _isLoading 
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text(
                      widget.isCreate ? 'CREATE GROUP' : 'JOIN NOW',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
              ),
              if (widget.isCreate) ...[
                const SizedBox(height: 20),
                const Center(
                  child: Text(
                    'A unique invite code will be generated automatically.',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLength: maxLength,
          style: const TextStyle(fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: AppColors.primaryLight),
            filled: true,
            fillColor: Theme.of(context).brightness == Brightness.dark 
                ? Colors.white.withOpacity(0.05) 
                : Colors.black.withOpacity(0.03),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _categories.map((cat) {
        final isSelected = _selectedCategory == cat['name'];
        return GestureDetector(
          onTap: () => setState(() => _selectedCategory = cat['name'] as String),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryLight : Colors.transparent,
              border: Border.all(color: isSelected ? AppColors.primaryLight : Colors.grey.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(cat['icon'] as IconData, size: 18, color: isSelected ? Colors.white : Colors.grey),
                const SizedBox(width: 8),
                Text(
                  cat['name'] as String,
                  style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
