part of 'loans_bloc.dart';

sealed class LoansState {
  const LoansState();
}
class LoansInitial extends LoansState {
  const LoansInitial();
}
class LoansLoading extends LoansState {
  const LoansLoading();
}
class LoansError extends LoansState {
  final String message;
  const LoansError(this.message);
}
class LoansLoaded extends LoansState {
  final List<Loan> loans;
  final LoanDirection direction;
  final LoanFilter filter;
  final LoanSort sort;
  final String query;

  const LoansLoaded({
    required this.loans,
    this.direction = LoanDirection.lent,
    this.filter = LoanFilter.active,
    this.sort = LoanSort.dueDate,
    this.query = '',
  });

  LoansLoaded copyWith({
    List<Loan>? loans,
    LoanDirection? direction,
    LoanFilter? filter,
    LoanSort? sort,
    String? query,
  }) {
    return LoansLoaded(
      loans: loans ?? this.loans,
      direction: direction ?? this.direction,
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
      query: query ?? this.query,
    );
  }

  List<Loan> visible(String Function(String contactId) nameOf) {
    final q = query.trim().toLowerCase();

    final result = loans.where((l) {
      if (l.direction != direction) return false;

      final matchesFilter = switch (filter) {
        LoanFilter.active => !l.isReturned,
        LoanFilter.overdue => l.isOverdue(),
        LoanFilter.archive => l.isReturned,
      };
      if (!matchesFilter) return false;

      if (q.isEmpty) return true;
      return l.title.toLowerCase().contains(q) ||
          nameOf(l.contactId).toLowerCase().contains(q);
    }).toList();

    result.sort((a, b) => switch (sort) {
          LoanSort.dueDate => a.dueDate.compareTo(b.dueDate),
          LoanSort.title =>
            a.title.toLowerCase().compareTo(b.title.toLowerCase()),
          LoanSort.issueDate => b.issueDate.compareTo(a.issueDate),
        });
    return result;
  }

  int get lentCount => loans
      .where((l) => !l.isReturned && l.direction == LoanDirection.lent)
      .length;

  int get borrowedCount => loans
      .where((l) => !l.isReturned && l.direction == LoanDirection.borrowed)
      .length;

  List<Loan> get overdueLoans =>
      loans.where((l) => l.isOverdue()).toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  List<Loan> get upcomingLoans =>
      loans.where((l) => !l.isReturned && !l.isOverdue()).toList()
        ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
}