import '../data/mock_data.dart';
import '../models/loan.dart';
abstract interface class LoanRepository {
  Future<List<Loan>> getLoans();
  Future<void> addLoan(Loan loan);
  Future<void> updateLoan(Loan loan);
  Future<void> deleteLoan(String id);
}

class MockLoanRepository implements LoanRepository {
  final List<Loan> _loans = List.of(seedLoans);

  @override
  Future<List<Loan>> getLoans() async {
    return List.unmodifiable(_loans);
  }

  @override
  Future<void> addLoan(Loan loan) async {
    _loans.add(loan);
  }

  @override
  Future<void> updateLoan(Loan loan) async {
    final i = _loans.indexWhere((l) => l.id == loan.id);
    if (i != -1) _loans[i] = loan;
  }

  @override
  Future<void> deleteLoan(String id) async {
    _loans.removeWhere((l) => l.id == id);
  }
}