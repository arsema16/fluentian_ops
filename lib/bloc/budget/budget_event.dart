part of 'budget_bloc.dart';

abstract class BudgetEvent {}

class BudgetLoadRequested extends BudgetEvent {
  final String? type;
  final String? category;
  final DateTime? from;
  final DateTime? to;
  final String? search;
  BudgetLoadRequested({this.type, this.category, this.from, this.to, this.search});
}

class BudgetAddRequested extends BudgetEvent {
  final BudgetModel model;
  BudgetAddRequested(this.model);
}

class BudgetUpdateRequested extends BudgetEvent {
  final BudgetModel model;
  BudgetUpdateRequested(this.model);
}

class BudgetDeleteRequested extends BudgetEvent {
  final String id;
  final String label;
  BudgetDeleteRequested(this.id, this.label);
}
