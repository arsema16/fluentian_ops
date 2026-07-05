part of 'budget_bloc.dart';

abstract class BudgetState {}

class BudgetInitial extends BudgetState {}
class BudgetLoading extends BudgetState {}
class BudgetLoaded extends BudgetState {
  final List<BudgetModel> items;
  final double totalIncome;
  final double totalExpenses;
  BudgetLoaded({required this.items, required this.totalIncome, required this.totalExpenses});
  double get balance => totalIncome - totalExpenses;
}
class BudgetError extends BudgetState {
  final String message;
  BudgetError(this.message);
}
class BudgetActionSuccess extends BudgetState {
  final String message;
  BudgetActionSuccess(this.message);
}
