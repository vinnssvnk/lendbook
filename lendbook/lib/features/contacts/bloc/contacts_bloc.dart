import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/models/contact.dart';
import '../../../../core/repositories/contact_repository.dart';

sealed class ContactsEvent {
  const ContactsEvent();
}

class ContactsStarted extends ContactsEvent {
  const ContactsStarted();
}

class ContactAdded extends ContactsEvent {
  final Contact contact;
  const ContactAdded(this.contact);
}

class ContactUpdated extends ContactsEvent {
  final Contact contact;
  const ContactUpdated(this.contact);
}

class ContactDeleted extends ContactsEvent {
  final String id;
  const ContactDeleted(this.id);
}

class ContactsSearchChanged extends ContactsEvent {
  final String query;
  const ContactsSearchChanged(this.query);
}
sealed class ContactsState {
  const ContactsState();
  String nameOf(String id) => 'Невідомий контакт';
}

class ContactsInitial extends ContactsState {
  const ContactsInitial();
}

class ContactsLoading extends ContactsState {
  const ContactsLoading();
}

class ContactsError extends ContactsState {
  final String message;
  const ContactsError(this.message);
}

class ContactsLoaded extends ContactsState {
  final List<Contact> contacts;
  final String query;

  const ContactsLoaded({required this.contacts, this.query = ''});

  ContactsLoaded copyWith({List<Contact>? contacts, String? query}) {
    return ContactsLoaded(
      contacts: contacts ?? this.contacts,
      query: query ?? this.query,
    );
  }

  Contact? byId(String id) {
    for (final c in contacts) {
      if (c.id == id) return c;
    }
    return null;
  }

  @override
  String nameOf(String id) => byId(id)?.name ?? 'Невідомий контакт';

  List<Contact> get visible {
    final q = query.trim().toLowerCase();
    final result = contacts
        .where((c) =>
            q.isEmpty ||
            c.name.toLowerCase().contains(q) ||
            c.phone.replaceAll(' ', '').contains(q.replaceAll(' ', '')))
        .toList();
    result.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return result;
  }
}

class ContactsBloc extends Bloc<ContactsEvent, ContactsState> {
  final ContactRepository _repository;

  ContactsBloc(this._repository) : super(const ContactsInitial()) {
    on<ContactsStarted>(_onStarted);
    on<ContactAdded>(
      (e, emit) => _run(
        emit,
        () => _repository.addContact(e.contact),
        (list) => [...list, e.contact],
        'Не вдалося зберегти контакт',
      ),
    );
    on<ContactUpdated>(
      (e, emit) => _run(
        emit,
        () => _repository.updateContact(e.contact),
        (list) => [for (final c in list) c.id == e.contact.id ? e.contact : c],
        'Не вдалося оновити контакт',
      ),
    );
    on<ContactDeleted>(
      (e, emit) => _run(
        emit,
        () => _repository.deleteContact(e.id),
        (list) => list.where((c) => c.id != e.id).toList(),
        'Не вдалося видалити контакт',
      ),
    );
    on<ContactsSearchChanged>((e, emit) {
      final s = state;
      if (s is ContactsLoaded) emit(s.copyWith(query: e.query));
    });
  }

  Future<void> _onStarted(
    ContactsStarted event,
    Emitter<ContactsState> emit,
  ) async {
    emit(const ContactsLoading());
    try {
      emit(ContactsLoaded(contacts: await _repository.getContacts()));
    } catch (_) {
      emit(const ContactsError('Не вдалося завантажити контакти'));
    }
  }

  Future<void> _run(
    Emitter<ContactsState> emit,
    Future<void> Function() action,
    List<Contact> Function(List<Contact> current) change,
    String errorMessage,
  ) async {
    try {
      await action();
      final s = state;
      if (s is ContactsLoaded) emit(s.copyWith(contacts: change(s.contacts)));
    } catch (_) {
      emit(ContactsError(errorMessage));
    }
  }
}