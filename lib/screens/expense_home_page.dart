import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_widgets.dart';
import 'add_expense_page.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';

class ExpenseHomePage extends ConsumerStatefulWidget {
  final SharedGroup group;
  const ExpenseHomePage({super.key, required this.group});

  @override
  ConsumerState<ExpenseHomePage> createState() => _ExpenseHomePageState();
}

class _ExpenseHomePageState extends ConsumerState<ExpenseHomePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = ref.watch(authStateProvider).value?.uid;
    
    return Scaffold(
      body: DeepSpaceBackground(
        child: Column(
          children: [
            _buildAppBar(context),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildExpensesList(),
                  _buildMembersList(currentUserId),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FloatingActionButton.extended(
              heroTag: 'add_member',
              onPressed: () {
                // Feature: Copy invite code
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Invite Code: ${widget.group.inviteCode} copied!')),
                );
              },
              icon: const Icon(Icons.share_rounded),
              label: const Text('Invite'),
              backgroundColor: AppColors.accentLight,
            ),
            FloatingActionButton.extended(
              heroTag: 'add_expense',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddExpensePage(
                      groupId: widget.group.id,
                      members: widget.group.members,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.add_shopping_cart_rounded),
              label: const Text('Expense'),
              backgroundColor: AppColors.primaryLight,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.group.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                  SelectableText('Invite Code: ${widget.group.inviteCode}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ),
            IconButton(
              onPressed: () {
                // PDF Export feature placeholder
              },
              icon: const Icon(Icons.picture_as_pdf_outlined),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: TabBar(
        controller: _tabController,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(16),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.grey,
        tabs: const [
          Tab(text: 'Expenses'),
          Tab(text: 'Members'),
        ],
      ),
    );
  }

  Widget _buildExpensesList() {
    final expensesStream = ref.watch(firestoreServiceProvider).getExpensesStream(widget.group.id);

    return StreamBuilder<List<Expense>>(
      stream: expensesStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        
        final expenses = snapshot.data ?? [];
        if (expenses.isEmpty) {
          return _buildEmptyState('No expenses yet', 'Add your first split to see it here.');
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: expenses.length,
          itemBuilder: (context, index) {
            final exp = expenses[index];
            final payer = widget.group.members.firstWhere((m) => m.id == exp.paidBy, orElse: () => GroupMember(id: '', name: 'Unknown'));
            
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.receipt_long_rounded, color: AppColors.primaryLight),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(exp.description, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('Paid by ${payer.name} • ${_formatDate(exp.timestamp)}', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                        ],
                      ),
                    ),
                    Text(
                      '₹ ${exp.totalAmount.toInt()}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Theme.of(context).brightness == Brightness.dark ? Colors.white : AppColors.navy,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _buildEmptyState(String title, String sub) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_outlined, size: 64, color: Colors.grey.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          Text(sub, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildMembersList(String? currentUserId) {
    final members = widget.group.members;
    
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: members.length,
      itemBuilder: (context, index) {
        final m = members[index];
        final balance = m.balance;
        final isMe = m.id == currentUserId;
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primaryLight.withOpacity(0.2),
              child: Text(m.name[0], style: const TextStyle(color: AppColors.primaryLight)),
            ),
            title: Text(isMe ? 'You' : m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(balance >= 0 ? 'Gets back' : 'Owes', 
              style: TextStyle(color: balance >= 0 ? Colors.green : Colors.orange, fontSize: 12)),
            trailing: Text(
              '₹ ${balance.abs().toStringAsFixed(1)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: balance >= 0 ? Colors.green : Colors.orange,
              ),
            ),
          ),
        );
      },
    );
  }
}
