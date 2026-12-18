part of 'loans_bloc.dart';

enum LoanFilter {
  active('Активні'),
  overdue('Прострочені'),
  archive('Архів');

  final String label;
  const LoanFilter(this.label);
}

enum LoanSort {
  dueDate('за датою повернення'),
  title('за назвою'),
  issueDate('за датою видачі');

  final String label;
  const LoanSort(this.label);
}

sealed class LoansEvent {
  const LoansEvent();
}
class LoansStarted extends LoansEvent {
  const LoansStarted();
}


class _LoansReceived extends LoansEvent {
  final List<Loan> loans;
  const _LoansReceived(this.loans);
}


class _LoansFailed extends LoansEvent {
  final String message;
  const _LoansFailed(this.message);
}

class LoanAdded extends LoansEvent {
  final Loan loan;
  const LoanAdded(this.loan);
}
class LoanDeleted extends LoansEvent {
  final String id;
  const LoanDeleted(this.id);
}
class LoanReturnToggled extends LoansEvent {
  final String id;
  const LoanReturnToggled(this.id);
}
class LoansDirectionChanged extends LoansEvent {
  final LoanDirection direction;
  const LoansDirectionChanged(this.direction);
}
class LoansFilterChanged extends LoansEvent {
  final LoanFilter filter;
  const LoansFilterChanged(this.filter);
}
class LoansSortChanged extends LoansEvent {
  final LoanSort sort;
  const LoansSortChanged(this.sort);
}
class LoansSearchChanged extends LoansEvent {
  final String query;
  const LoansSearchChanged(this.query);
}