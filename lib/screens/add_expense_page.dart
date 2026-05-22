import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_theme.dart';
import '../widgets/premium_widgets.dart';
import '../models/models.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';

class AddExpensePage extends ConsumerStatefulWidget {
  final String groupId;
  final List<GroupMember> members;
  const AddExpensePage({super.key, required this.groupId, required this.members});

  @override
  ConsumerState<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends ConsumerState<AddExpensePage> {
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  SplitMode _splitMode = SplitMode.equal;
  late String _paidBy;
  List<String> _selectedMembers = [];
  final Map<String, double> _customSplits = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _paidBy = widget.members.first.id;
    _selectedMembers = widget.members.map((m) => m.id).toList();
  }

  @override
  void dispose() {
    _descController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Expense'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: DeepSpaceBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildMainInputs(),
              const SizedBox(height: 32),
              _buildPayerSelector(),
              const SizedBox(height: 32),
              _buildSplitModeSelector(),
              const SizedBox(height: 32),
              _buildMembersSelection(),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveExpense,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryLight,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('SAVE EXPENSE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainInputs() {
    return GlassCard(
      child: Column(
        children: [
          TextField(
            controller: _descController,
            decoration: const InputDecoration(
              hintText: 'Expense Description',
              prefixIcon: Icon(Icons.description_outlined),
              border: InputBorder.none,
            ),
          ),
          const Divider(),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            decoration: const InputDecoration(
              hintText: '0.00',
              prefixIcon: Icon(Icons.currency_rupee_rounded, size: 24),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      )
    );
  }

  Widget _buildPayerSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Paid By', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: widget.members.length,
            itemBuilder: (context, index) {
              final m = widget.members[index];
              final isSelected = _paidBy == m.id;
              return GestureDetector(
                onTap: () => setState(() => _paidBy = m.id),
                child: Container(
                  width: 80,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryLight.withOpacity(0.1) : Colors.transparent,
                    border: Border.all(color: isSelected ? AppColors.primaryLight : Colors.grey.withOpacity(0.2)),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: isSelected ? AppColors.primaryLight : Colors.grey.shade300,
                        child: Text(m.name[0], style: const TextStyle(color: Colors.white)),
                      ),
                      const SizedBox(height: 8),
                      Text(m.name, overflow: TextOverflow.ellipsis, 
                        style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSplitModeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Split Mode', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: SplitMode.values.map((mode) {
            final isSelected = _splitMode == mode;
            return GestureDetector(
              onTap: () => setState(() => _splitMode = mode),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryLight : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isSelected ? AppColors.primaryLight : Colors.grey.withOpacity(0.3)),
                ),
                child: Text(
                  mode.name.toUpperCase(),
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildMembersSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Split Between', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...widget.members.map((m) {
          final isSelected = _selectedMembers.contains(m.id);
          return Column(
            children: [
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: isSelected,
                title: Text(m.name),
                secondary: CircleAvatar(child: Text(m.name[0])),
                onChanged: (val) {
                  setState(() {
                    if (val!) {
                      _selectedMembers.add(m.id);
                    } else {
                      _selectedMembers.remove(m.id);
                    }
                  });
                },
                subtitle: _splitMode != SplitMode.equal && isSelected
                    ? SizedBox(
                        height: 40,
                        child: TextField(
                          onChanged: (val) => _customSplits[m.id] = double.tryParse(val) ?? 0.0,
                          decoration: InputDecoration(
                            hintText: _splitMode == SplitMode.percentage ? '0 %' : '₹ 0.00',
                            suffixText: _splitMode == SplitMode.percentage ? '%' : 'INR',
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      )
                    : null,
              ),
              const Divider(),
            ],
          );
        }).toList(),
      ],
    );
  }

  Future<void> _saveExpense() async {
    final desc = _descController.text.trim();
    final amountText = _amountController.text.trim();
    
    if (desc.isEmpty || amountText.isEmpty) {
      _showError('Please enter description and amount');
      return;
    }

    final double totalAmount = double.tryParse(amountText) ?? 0.0;
    if (totalAmount <= 0) {
      _showError('Invalid amount');
      return;
    }

    if (_selectedMembers.isEmpty) {
      _showError('Select at least one member to split with');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final Map<String, double> finalSplits = {};
      
      switch (_splitMode) {
        case SplitMode.equal:
          final double share = totalAmount / _selectedMembers.length;
          for (var id in _selectedMembers) {
            finalSplits[id] = share;
          }
          break;
        case SplitMode.percentage:
          double totalPercent = 0;
          _customSplits.forEach((key, value) => totalPercent += value);
          if (totalPercent != 100) throw 'Total percentage must be 100%';
          
          for (var id in _selectedMembers) {
            finalSplits[id] = (totalAmount * (_customSplits[id] ?? 0)) / 100;
          }
          break;
        case SplitMode.fixed:
        case SplitMode.byItem:
          double totalFixed = 0;
          _customSplits.forEach((key, value) => totalFixed += value);
          if (totalFixed != totalAmount) throw 'Total split (₹$totalFixed) does not match total amount (₹$totalAmount)';
          
          for (var id in _selectedMembers) {
            finalSplits[id] = _customSplits[id] ?? 0;
          }
          break;
      }

      final expense = Expense(
        id: const Uuid().v4(),
        description: desc,
        totalAmount: totalAmount,
        paidBy: _paidBy,
        timestamp: DateTime.now(),
        splits: finalSplits,
        mode: _splitMode,
      );

      final firestoreService = ref.read(firestoreServiceProvider);
      await firestoreService.addExpense(widget.groupId, expense);
      
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}
