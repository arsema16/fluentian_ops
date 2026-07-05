import 'package:equatable/equatable.dart';

abstract class DashboardState extends Equatable {
  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoadInProgress extends DashboardState {}

class DashboardLoadSuccess extends DashboardState {
  final double totalIncome;
  final double totalExpenses;
  final double balance;
  final int pendingTasks;
  final int completedTasks;
  final int inboundLetters;
  final int outboundLetters;
  // Display-ready string list
  final List<String> recentActivities;

  DashboardLoadSuccess({
    required this.totalIncome,
    required this.totalExpenses,
    required this.balance,
    required this.pendingTasks,
    required this.completedTasks,
    required this.inboundLetters,
    required this.outboundLetters,
    required this.recentActivities,
  });

  @override
  List<Object?> get props => [
        totalIncome,
        totalExpenses,
        balance,
        pendingTasks,
        completedTasks,
        inboundLetters,
        outboundLetters,
        recentActivities,
      ];
}

class DashboardLoadFailure extends DashboardState {
  final String message;
  DashboardLoadFailure(this.message);

  @override
  List<Object?> get props => [message];
}
