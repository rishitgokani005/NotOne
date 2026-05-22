import '../models/models.dart';

class Transaction {
  final String from;
  final String to;
  final double amount;

  Transaction({required this.from, required this.to, required this.amount});
}

class ExpenseLogic {
  /// Computes the minimal number of transactions to settle all debts.
  static List<Transaction> computeTransactions(List<GroupMember> members) {
    // Separate into debtors and creditors
    List<GroupMember> debtors = members.where((m) => m.balance < -0.01).toList();
    List<GroupMember> creditors = members.where((m) => m.balance > 0.01).toList();

    // Sort to optimize (optional, but good for greedy approach)
    debtors.sort((a, b) => a.balance.compareTo(b.balance));
    creditors.sort((a, b) => b.balance.compareTo(a.balance));

    List<Transaction> transactions = [];
    int dIdx = 0;
    int cIdx = 0;

    // Use a copy of balances to avoid mutating original objects
    List<double> dBalances = debtors.map((m) => m.balance.abs()).toList();
    List<double> cBalances = creditors.map((m) => m.balance).toList();

    while (dIdx < dBalances.length && cIdx < cBalances.length) {
      double amount = (dBalances[dIdx] < cBalances[cIdx]) 
          ? dBalances[dIdx] 
          : cBalances[cIdx];

      if (amount > 0.01) {
        transactions.add(Transaction(
          from: debtors[dIdx].id,
          to: creditors[cIdx].id,
          amount: amount,
        ));
      }

      dBalances[dIdx] -= amount;
      cBalances[cIdx] -= amount;

      if (dBalances[dIdx] < 0.01) dIdx++;
      if (cBalances[cIdx] < 0.01) cIdx++;
    }

    return transactions;
  }

  /// Calculates individual splits for an expense based on the mode.
  static Map<String, double> calculateSplits({
    required double totalAmount,
    required List<String> memberIds,
    required SplitMode mode,
    required List<String> excludedIds,
    Map<String, double>? customValues, // For percentage or fixed modes
  }) {
    List<String> activeMembers = memberIds.where((id) => !excludedIds.contains(id)).toList();
    if (activeMembers.isEmpty) return {};

    Map<String, double> splits = {};

    switch (mode) {
      case SplitMode.equal:
        double share = totalAmount / activeMembers.length;
        for (String id in activeMembers) {
          splits[id] = share;
        }
        break;

      case SplitMode.percentage:
        if (customValues != null) {
          for (String id in activeMembers) {
            double percent = customValues[id] ?? 0.0;
            splits[id] = (percent / 100) * totalAmount;
          }
        }
        break;

      case SplitMode.fixed:
        if (customValues != null) {
          for (String id in activeMembers) {
            splits[id] = customValues[id] ?? 0.0;
          }
        }
        break;

      case SplitMode.byItem:
        // By Item is usually handled by UI summing up item prices per person
        if (customValues != null) {
          for (String id in activeMembers) {
            splits[id] = customValues[id] ?? 0.0;
          }
        }
        break;
    }

    return splits;
  }
}
