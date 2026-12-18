import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/contact.dart';

abstract interface class ContactRepository {
  Stream<List<Contact>> watchContacts();
  Future<void> addContact(Contact contact);
  Future<void> updateContact(Contact contact);
  Future<void> deleteContact(String id);
}

class FirestoreContactRepository implements ContactRepository {
  FirestoreContactRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> _contacts(String uid) =>
      _db.collection('users').doc(uid).collection('contacts');

  String _requireUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Користувач не увійшов в акаунт');
    return uid;
  }

  @override
  Stream<List<Contact>> watchContacts() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const <Contact>[]);

    return _contacts(uid)
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Contact.fromFirestore).toList());
  }

  @override
  Future<void> addContact(Contact contact) {
    final collection = _contacts(_requireUid());
    final doc =
        contact.id.isEmpty ? collection.doc() : collection.doc(contact.id);
    return doc.set(contact.toFirestore());
  }

  @override
  Future<void> updateContact(Contact contact) {
    return _contacts(_requireUid())
        .doc(contact.id)
        .update(contact.toFirestore());
  }

  @override
  Future<void> deleteContact(String id) {
    return _contacts(_requireUid()).doc(id).delete();
  }
}