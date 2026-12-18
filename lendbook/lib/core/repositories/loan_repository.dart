import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/loan.dart';


abstract interface class LoanRepository {
  Stream<List<Loan>> watchLoans();
  Future<void> addLoan(Loan loan);
  Future<void> updateLoan(Loan loan);
  Future<void> deleteLoan(String id);
}


class FirestoreLoanRepository implements LoanRepository {
  FirestoreLoanRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> _loans(String uid) =>
      _db.collection('users').doc(uid).collection('loans');

  String _requireUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Користувач не увійшов в акаунт');
    return uid;
  }

  @override
  Stream<List<Loan>> watchLoans() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const <Loan>[]);

    return _loans(uid)
        .orderBy('dueDate')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(Loan.fromFirestore).toList());
  }

  @override
  Future<void> addLoan(Loan loan) {
    final collection = _loans(_requireUid());
    final doc = loan.id.isEmpty ? collection.doc() : collection.doc(loan.id);
    return doc.set(loan.toFirestore());
  }

  @override
  Future<void> updateLoan(Loan loan) {
    return _loans(_requireUid()).doc(loan.id).update(loan.toFirestore());
  }

  @override
  Future<void> deleteLoan(String id) {
    return _loans(_requireUid()).doc(id).delete();
  }
}