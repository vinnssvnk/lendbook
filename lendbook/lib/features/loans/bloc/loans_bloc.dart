import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/loan.dart';
import '../../../core/repositories/loan_repository.dart';
import '../../../core/utils/formatters.dart';

part 'loans_events.dart';
part 'loans_states.dart';

class LoansBloc extends Bloc<LoansEvent, LoansState> {
  final LoanRepository _repository;

  LoansBloc(this._repository) : super(const LoansInitial()) {
    on<LoansStarted>(_onStarted);
    on<LoanAdded>(_onAdded);
    on<LoanUpdated>(_onUpdated);
    on<LoanDeleted>(_onDeleted);
    on<LoanReturnToggled>(_onReturnToggled);

    on<LoansDirectionChanged>(
      (e, emit) => _setView(emit, direction: e.direction),
    );
    on<LoansFilterChanged>((e, emit) => _setView(emit, filter: e.filter));
    on<LoansSortChanged>((e, emit) => _setView(emit, sort: e.sort));
    on<LoansSearchChanged>((e, emit) => _setView(emit, query: e.query));
  }

  Future<void> _onStarted(LoansStarted event, Emitter<LoansState> emit) async {
    emit(const LoansLoading());
    try {
      final loans = await _repository.getLoans();
      emit(LoansLoaded(loans: loans));
    } catch (_) {
      emit(const LoansError('Не вдалося завантажити позики'));
    }
  }

  Future<void> _onAdded(LoanAdded e, Emitter<LoansState> emit) {
    return _run(
      emit,
      () => _repository.addLoan(e.loan),
      (list) => [...list, e.loan],
      'Не вдалося зберегти позику',
    );
  }

  Future<void> _onUpdated(LoanUpdated e, Emitter<LoansState> emit) {
    return _run(
      emit,
      () => _repository.updateLoan(e.loan),
      (list) => [for (final l in list) l.id == e.loan.id ? e.loan : l],
      'Не вдалося оновити позику',
    );
  }

    Future<void> _onDeleted(LoanDeleted e, Emitter<LoansState> emit) async {
    final s = state;
    if (s is! LoansLoaded) return;

    emit(s.copyWith(loans: s.loans.where((l) => l.id != e.id).toList()));
    try {
      await _repository.deleteLoan(e.id);
    } catch (_) {
      emit(const LoansError('Не вдалося видалити позику'));
    }
  }

  Future<void> _onReturnToggled(
    LoanReturnToggled e,
    Emitter<LoansState> emit,
  ) {
    final current = state;
    if (current is! LoansLoaded) return Future.value();

    final loan = current.loans.firstWhere((l) => l.id == e.id);
    final updated = loan.isReturned
        ? loan.copyWith(clearReturnedAt: true)
        : loan.copyWith(returnedAt: dateOnly(DateTime.now()));

    return _run(
      emit,
      () => _repository.updateLoan(updated),
      (list) => [for (final l in list) l.id == updated.id ? updated : l],
      'Не вдалося оновити позику',
    );
  }
  Future<void> _run(
    Emitter<LoansState> emit,
    Future<void> Function() action,
    List<Loan> Function(List<Loan> current) change,
    String errorMessage,
  ) async {
    try {
      await action();
      final s = state;
      if (s is LoansLoaded) emit(s.copyWith(loans: change(s.loans)));
    } catch (_) {
      emit(LoansError(errorMessage));
    }
  }
  void _setView(
    Emitter<LoansState> emit, {
    LoanDirection? direction,
    LoanFilter? filter,
    LoanSort? sort,
    String? query,
  }) {
    final s = state;
    if (s is LoansLoaded) {
      emit(s.copyWith(
        direction: direction,
        filter: filter,
        sort: sort,
        query: query,
      ));
    }
  }
}