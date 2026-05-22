import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_widgets.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _upiController = TextEditingController(text: 'rishi@okaxis');
  final TextEditingController _nameController = TextEditingController(text: 'Rishi');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.check_rounded, color: AppColors.primaryLight)),
        ],
      ),
      body: DeepSpaceBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Stack(
                children: [
                  const CircleAvatar(
                    radius: 60,
                    backgroundColor: AppColors.primaryLight,
                    child: Icon(Icons.person, size: 60, color: Colors.white),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.edit, size: 20, color: AppColors.primaryLight),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              GlassCard(
                child: Column(
                  children: [
                    _buildSettingsTile(
                      label: 'Display Name',
                      controller: _nameController,
                      icon: Icons.person_outline,
                    ),
                    const Divider(),
                    _buildSettingsTile(
                      label: 'UPI ID (For Settlement)',
                      controller: _upiController,
                      icon: Icons.qr_code_rounded,
                      hint: 'example@upi',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              _buildSettlementInstructions(),
              const SizedBox(height: 40),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text('Delete Account', style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, size: 20),
            border: InputBorder.none,
          ),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildSettlementInstructions() {
    return const GlassCard(
      color: Colors.blueAccent,
      opacity: 0.1,
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blueAccent),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              'Your UPI ID will be shared with group members to help them pay you back directly.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
