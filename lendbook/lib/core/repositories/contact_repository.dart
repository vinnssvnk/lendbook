import '../data/mock_data.dart';
import '../models/contact.dart';

abstract interface class ContactRepository {
  Future<List<Contact>> getContacts();
  Future<void> addContact(Contact contact);
  Future<void> updateContact(Contact contact);
  Future<void> deleteContact(String id);
}

class MockContactRepository implements ContactRepository {
  final List<Contact> _contacts = List.of(seedContacts);
  @override
  Future<List<Contact>> getContacts() async {
    return List.unmodifiable(_contacts);
  }
  @override
  Future<void> addContact(Contact contact) async {
    _contacts.add(contact);
  }
  @override
  Future<void> updateContact(Contact contact) async {
    final i = _contacts.indexWhere((c) => c.id == contact.id);
    if (i != -1) _contacts[i] = contact;
  }
  @override
  Future<void> deleteContact(String id) async {
    _contacts.removeWhere((c) => c.id == id);
  }
}