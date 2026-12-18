import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/loan.dart';
import '../../../core/repositories/loan_repository.dart';
import '../../../core/repositories/storage_repository.dart';
import '../../../core/services/analytics_service.dart';

class LoanPhoto {
  final Uint8List bytes;
  final String extension;

  const LoanPhoto({required this.bytes, required this.extension});
}

sealed class LoanFormEvent {
  const LoanFormEvent();
}

/// Створити нову позику (з фото або без).
class LoanCreateRequested extends LoanFormEvent {
  final Loan loan;
  final LoanPhoto? photo;
  const LoanCreateRequested(this.loan, {this.photo});
}

class LoanUpdateRequested extends LoanFormEvent {
  final Loan loan;
  final LoanPhoto? photo;
  const LoanUpdateRequested(this.loan, {this.photo});
}


sealed class LoanFormState {
  const LoanFormState();
}

class LoanFormInitial extends LoanFormState {
  const LoanFormInitial();
}

class LoanFormSaving extends LoanFormState {
  const LoanFormSaving();
}

class LoanFormSuccess extends LoanFormState {
  final bool isNew;
  const LoanFormSuccess({required this.isNew});
}


class LoanFormFailure extends LoanFormState {
  final String message;
  const LoanFormFailure(this.message);
}

class LoanFormBloc extends Bloc<LoanFormEvent, LoanFormState> {
  final LoanRepository _loans;
  final StorageRepository _storage;

  LoanFormBloc(this._loans, this._storage) : super(const LoanFormInitial()) {
    on<LoanCreateRequested>(
      (e, emit) => _save(emit, e.loan, e.photo, isNew: true),
    );
    on<LoanUpdateRequested>(
      (e, emit) => _save(emit, e.loan, e.photo, isNew: false),
    );
  }

  Future<void> _save(
    Emitter<LoanFormState> emit,
    Loan loan,
    LoanPhoto? photo, {
    required bool isNew,
  }) async {
    if (state is LoanFormSaving) return; 
    emit(const LoanFormSaving());

    try {
      var result = loan;
      if (photo != null) {
        final url = await _storage.uploadImage(
          bytes: photo.bytes,
          folder: 'loans',
          fileExtension: photo.extension,
        );
        result = result.copyWith(photoUrl: url);
      }

      if (isNew) {
        await _loans.addLoan(result);
      } else {
        await _loans.updateLoan(result);
      }

      AnalyticsService.logEvent(isNew ? 'loan_created' : 'loan_updated');
      emit(LoanFormSuccess(isNew: isNew));
    } on StorageFailure catch (e) {
      emit(LoanFormFailure(e.message));
    } catch (_) {
      emit(LoanFormFailure(
        isNew ? 'Не вдалося створити позику' : 'Не вдалося оновити позику',
      ));
    }
  }
}