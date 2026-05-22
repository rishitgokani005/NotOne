import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_widgets.dart';  // DeepSpaceBackground is already here!
import 'expense_home_page.dart';
import 'create_group_page.dart';
import 'profile_page.dart';
import 'auth_page.dart';
import '../providers/group_provider.dart';
import '../services/auth_service.dart';
import '../models/models.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(groupListProvider);
    final userAsync = ref.watch(userProfileProvider);

    return Scaffold(
      drawer: _buildDrawer(context, ref, userAsync.value),
      body: DeepSpaceBackground(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              expandedHeight: 80,
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text('NotOne', style: AppTheme.brandingStyle),
              actions: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
                const SizedBox(width: 8),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildWelcomeCard(context, ref, groupsAsync.value ?? []),
                  const SizedBox(height: 30),
                  _buildSectionHeader('Recent Groups', () {}),
                  const SizedBox(height: 16),
                  groupsAsync.when(
                    data: (groups) => groups.isEmpty 
                        ? _buildEmptyState()
                        : _buildRecentGroups(context, ref, groups),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('Error: $e')),
                  ),
                  const SizedBox(height: 30),
                  _buildSectionHeader('Quick Templates', null),
                  const SizedBox(height: 16),
                  _buildTemplatesGrid(),
                  const SizedBox(height: 100),
                ]),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddGroupOptions(context),
        backgroundColor: AppColors.primaryLight,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('New Split', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildEmptyState() {
    return GlassCard(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(Icons.group_outlined, size: 48, color: Colors.grey.withOpacity(0.5)),
          const SizedBox(height: 16),
          const Text('No groups yet', style: TextStyle(fontWeight: FontWeight.bold)),
          const Text('Create or join a group to start splitting', 
            textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }

  void _showAddGroupOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassCard(
        borderRadius: 30,
        margin: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.group_add_rounded, color: AppColors.primaryLight),
              title: const Text('Create New Group'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateJoinGroupPage(isCreate: true)));
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.accentLight),
              title: const Text('Join Existing Group'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateJoinGroupPage(isCreate: false)));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context, WidgetRef ref, List<SharedGroup> groups) {
    double totalOwed = 0;
    double totalGets = 0;
    
    final authStateAsync = ref.watch(authStateProvider);
    final userId = authStateAsync.value?.uid;

    if (userId != null) {
      for (var group in groups) {
        final member = group.members.firstWhere((m) => m.id == userId, 
          orElse: () => GroupMember(id: '', name: ''));
        if (member.balance > 0) totalGets += member.balance;
        if (member.balance < 0) totalOwed += member.balance.abs();
      }
    }

    return GlassCard(
      color: AppColors.primaryLight,
      opacity: 0.8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Net Balance',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            '₹ ${(totalGets - totalOwed).toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildBalanceAction(Icons.arrow_upward, 'You Owe', '₹ ${totalOwed.toInt()}'),
              const SizedBox(width: 20),
              _buildBalanceAction(Icons.arrow_downward, 'You Get', '₹ ${totalGets.toInt()}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceAction(IconData icon, String label, String amount) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                Text(amount, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback? onSeeAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: const Text('See All', style: TextStyle(color: AppColors.primaryLight)),
          ),
      ],
    );
  }

  Widget _buildRecentGroups(BuildContext context, WidgetRef ref, List<SharedGroup> groups) {
    final authStateAsync = ref.watch(authStateProvider);
    final userId = authStateAsync.value?.uid;
    
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: groups.map((group) {
          final myBalance = group.members.firstWhere((m) => m.id == userId, 
            orElse: () => GroupMember(id: '', name: '')).balance;
          
          return _GroupCard(
            group: group,
            balance: myBalance,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTemplatesGrid() {
    final templates = [
      {'name': 'Tea Break', 'icon': Icons.coffee},
      {'name': 'Roommate', 'icon': Icons.home},
      {'name': 'Road Trip', 'icon': Icons.directions_car},
      {'name': 'Project', 'icon': Icons.work},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 2.2,
      ),
      itemCount: templates.length,
      itemBuilder: (context, index) {
        return GlassCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: Icon(templates[index]['icon'] as IconData, color: AppColors.primaryLight),
            title: Text(templates[index]['name'] as String, 
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        );
      },
    );
  }

  Widget _buildDrawer(BuildContext context, WidgetRef ref, AppUser? user) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: AppColors.primaryLight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 30, 
                  backgroundColor: Colors.white, 
                  backgroundImage: user?.profilePic != null ? NetworkImage(user!.profilePic!) : null,
                  child: user?.profilePic == null ? const Icon(Icons.person) : null
                ),
                const SizedBox(height: 12),
                Text(user?.name ?? 'User Name', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Text(user?.email ?? 'user@example.com', style: TextStyle(color: Colors.white.withOpacity(0.8))),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('My Profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilePage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.qr_code_scanner),
            title: const Text('My UPI ID'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilePage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () async {
              await ref.read(authServiceProvider).signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const AuthPage()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  final SharedGroup group;
  final double balance;

  const _GroupCard({
    required this.group,
    required this.balance,
  });

  @override
  Widget build(BuildContext context) {
    final isNegative = balance < 0;
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ExpenseHomePage(group: group),
          ),
        );
      },
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(right: 16),
        child: GlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.group, size: 20, color: AppColors.primaryLight),
                  ),
                  Text('${group.members.length} ppl', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 16),
              Text(group.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(group.category, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 12),
              Text(
                balance == 0 ? 'Settled' : (isNegative ? 'You owe ₹${balance.abs()}' : 'Owes you ₹$balance'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: balance == 0 ? Colors.grey : (isNegative ? Colors.orange : Colors.green),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}