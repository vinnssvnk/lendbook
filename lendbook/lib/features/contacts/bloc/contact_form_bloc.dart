import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/models/contact.dart';
import '../../../core/repositories/contact_repository.dart';

sealed class ContactFormEvent {
  const ContactFormEvent();
}
class ContactCreateRequested extends ContactFormEvent {
  final Contact contact;
  const ContactCreateRequested(this.contact);
}

class ContactUpdateRequested extends ContactFormEvent {
  final Contact contact;
  const ContactUpdateRequested(this.contact);
}

sealed class ContactFormState {
  const ContactFormState();
}

class ContactFormInitial extends ContactFormState {
  const ContactFormInitial();
}

class ContactFormSaving extends ContactFormState {
  const ContactFormSaving();
}

class ContactFormSuccess extends ContactFormState {
  final bool isNew;
  const ContactFormSuccess({required this.isNew});
}

class ContactFormFailure extends ContactFormState {
  final String message;
  const ContactFormFailure(this.message);
}

class ContactFormBloc extends Bloc<ContactFormEvent, ContactFormState> {
  final ContactRepository _repository;

  ContactFormBloc(this._repository) : super(const ContactFormInitial()) {
    on<ContactCreateRequested>(
      (e, emit) => _save(
        emit,
        () => _repository.addContact(e.contact),
        isNew: true,
      ),
    );
    on<ContactUpdateRequested>(
      (e, emit) => _save(
        emit,
        () => _repository.updateContact(e.contact),
        isNew: false,
      ),
    );
  }

  Future<void> _save(
    Emitter<ContactFormState> emit,
    Future<void> Function() action, {
    required bool isNew,
  }) async {
    if (state is ContactFormSaving) return;
    emit(const ContactFormSaving());
    try {
      await action();
      emit(ContactFormSuccess(isNew: isNew));
    } catch (_) {
      emit(ContactFormFailure(
        isNew ? 'Не вдалося створити контакт' : 'Не вдалося оновити контакт',
      ));
    }
  }
}