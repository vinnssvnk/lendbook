import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/loan.dart';
import '../../../core/repositories/loan_repository.dart';
import '../../../core/utils/formatters.dart';

part 'loans_events.dart';
part 'loans_states.dart';


class LoansBloc extends Bloc<LoansEvent, LoansState> {
  final LoanRepository _repository;
  StreamSubscription<List<Loan>>? _subscription;

  LoansBloc(this._repository) : super(const LoansInitial()) {
    on<LoansStarted>(_onStarted);
    on<_LoansReceived>(_onReceived);
    on<_LoansFailed>((e, emit) => emit(LoansError(e.message)));

    on<LoanAdded>(
      (e, emit) => _run(
        emit,
        () => _repository.addLoan(e.loan),
        'Не вдалося відновити позику',
      ),
    );
    on<LoanDeleted>(
      (e, emit) => _run(
        emit,
        () => _repository.deleteLoan(e.id),
        'Не вдалося видалити позику',
      ),
    );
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
    await _subscription?.cancel();
    _subscription = _repository.watchLoans().listen(
          (loans) => add(_LoansReceived(loans)),
          onError: (_) =>
              add(const _LoansFailed('Не вдалося завантажити позики')),
        );
  }

  void _onReceived(_LoansReceived e, Emitter<LoansState> emit) {
    final s = state;
    emit(
      s is LoansLoaded
          ? s.copyWith(loans: e.loans)
          : LoansLoaded(loans: e.loans),
    );
  }

  Future<void> _onReturnToggled(
    LoanReturnToggled e,
    Emitter<LoansState> emit,
  ) async {
    final s = state;
    if (s is! LoansLoaded) return;

    final loan = s.loans.firstWhere((l) => l.id == e.id);
    final updated = loan.isReturned
        ? loan.copyWith(clearReturnedAt: true)
        : loan.copyWith(returnedAt: dateOnly(DateTime.now()));

    await _run(
      emit,
      () => _repository.updateLoan(updated),
      'Не вдалося оновити позику',
    );
  }


  Future<void> _run(
    Emitter<LoansState> emit,
    Future<void> Function() action,
    String errorMessage,
  ) async {
    try {
      await action();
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

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}