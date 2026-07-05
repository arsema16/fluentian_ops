import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/dashboard_repository.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRepository repository;

  DashboardBloc({required this.repository}) : super(DashboardInitial()) {
    on<DashboardLoadRequested>(_onLoadRequested);
  }

  Future<void> _onLoadRequested(
      DashboardLoadRequested event, Emitter<DashboardState> emit) async {
    emit(DashboardLoadInProgress());
    try {
      final totalIncome = await repository.getTotalIncome();
      final totalExpenses = await repository.getTotalExpenses();
      final pendingTasks = await repository.getPendingTasksCount();
      final completedTasks = await repository.getCompletedTasksCount();
      final inboundLetters = await repository.getInboundLettersCount();
      final outboundLetters = await repository.getOutboundLettersCount();
      final recentActivities = await repository.getRecentActivities();

      final balance = totalIncome - totalExpenses;

      emit(DashboardLoadSuccess(
        totalIncome: totalIncome,
        totalExpenses: totalExpenses,
        balance: balance,
        pendingTasks: pendingTasks,
        completedTasks: completedTasks,
        inboundLetters: inboundLetters,
        outboundLetters: outboundLetters,
        recentActivities: recentActivities,
      ));
    } catch (e) {
      emit(DashboardLoadFailure(e.toString()));
    }
  }
}
