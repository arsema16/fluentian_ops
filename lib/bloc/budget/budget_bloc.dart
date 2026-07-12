import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/services/session_service.dart';
import '../../data/store/app_store.dart';
import '../../data/models/budget_model.dart';
import '../../data/repositories/budget_repository.dart';

part 'budget_event.dart';
part 'budget_state.dart';

class BudgetBloc extends Bloc<BudgetEvent, BudgetState> {
  final BudgetRepository _repo;

  BudgetBloc({BudgetRepository? repo})
      : _repo = repo ?? BudgetRepository(),
        super(BudgetInitial()) {
    on<BudgetLoadRequested>(_onLoad);
    on<BudgetAddRequested>(_onAdd);
    on<BudgetUpdateRequested>(_onUpdate);
    on<BudgetDeleteRequested>(_onDelete);
  }

  Future<void> _onLoad(BudgetLoadRequested event, Emitter<BudgetState> emit) async {
    emit(BudgetLoading());
    try {
      final items = await _repo.getAll(
        type: event.type,
        category: event.category,
        from: event.from,
        to: event.to,
      );
      final filtered = event.search != null && event.search!.isNotEmpty
          ? items.where((i) =>
              i.category.toLowerCase().contains(event.search!.toLowerCase()) ||
              (i.note?.toLowerCase().contains(event.search!.toLowerCase()) ?? false) ||
              i.addedBy.toLowerCase().contains(event.search!.toLowerCase())).toList()
          : items;
      final income = await _repo.getTotalIncome();
      final expenses = await _repo.getTotalExpenses();
      emit(BudgetLoaded(items: filtered, totalIncome: income, totalExpenses: expenses));
    } catch (e) {
      emit(BudgetError(e.toString()));
    }
  }

  Future<void> _onAdd(BudgetAddRequested event, Emitter<BudgetState> emit) async {
    try {
      await _repo.insert(event.model);
        await AppStore.instance.logActivity(
        actionType: 'Created',
        module: 'Budget',
        recordTitle: '${event.model.type.label}: ${event.model.amount}',
        performedBy: SessionService.currentUser?.name ?? '',
      );
      emit(BudgetActionSuccess('Record added'));
      add(BudgetLoadRequested());
    } catch (e) {
      emit(BudgetError(e.toString()));
    }
  }

  Future<void> _onUpdate(BudgetUpdateRequested event, Emitter<BudgetState> emit) async {
    try {
      await _repo.update(event.model);
        await AppStore.instance.logActivity(
        actionType: 'Updated',
        module: 'Budget',
        recordTitle: '${event.model.type.label}: ${event.model.amount}',
        performedBy: SessionService.currentUser?.name ?? '',
      );
      emit(BudgetActionSuccess('Record updated'));
      add(BudgetLoadRequested());
    } catch (e) {
      emit(BudgetError(e.toString()));
    }
  }

  Future<void> _onDelete(BudgetDeleteRequested event, Emitter<BudgetState> emit) async {
    try {
      await _repo.delete(event.id);
        await AppStore.instance.logActivity(
        actionType: 'Deleted',
        module: 'Budget',
        recordTitle: event.label,
        performedBy: SessionService.currentUser?.name ?? '',
      );
      emit(BudgetActionSuccess('Record deleted'));
      add(BudgetLoadRequested());
    } catch (e) {
      emit(BudgetError(e.toString()));
    }
  }
}
