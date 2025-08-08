import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- Autenticación ---

  Future<User?> register(String name, String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final user = credential.user;
    if (user != null) {
      await _firestore.collection('users').doc(user.uid).set({
        'name': name,
        'email': email,
        'profilePicIndex': 0, // Default pic index
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    return user;
  }

  Future<User?> login(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(email: email, password: password);
    return credential.user;
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  User? get currentUser => _auth.currentUser;

  // --- Usuario ---

  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserStream() {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('Usuario no autenticado');
    return _firestore.collection('users').doc(uid).snapshots();
  }

  Future<void> updateUserName(String newName) async {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('Usuario no autenticado');
    await _firestore.collection('users').doc(uid).update({'name': newName});
  }

  Future<void> updateUserProfilePic(int picIndex) async {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('Usuario no autenticado');
    await _firestore.collection('users').doc(uid).update({'profilePicIndex': picIndex});
  }

  // --- Categorías ---

  Stream<QuerySnapshot<Map<String, dynamic>>> getCategoriesStream() {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('Usuario no autenticado');
    return _firestore.collection('categories')
      .where('uid', isEqualTo: uid)
      .snapshots();
  }

  Future<void> addCategory(String name, String description) async {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('Usuario no autenticado');
    await _firestore.collection('categories').add({
      'name': name,
      'description': description,
      'uid': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateCategory(String categoryId, String name, String description) async {
    await _firestore.collection('categories').doc(categoryId).update({
      'name': name,
      'description': description,
    });
  }

  Future<void> deleteCategory(String categoryId) async {
    await _firestore.collection('categories').doc(categoryId).delete();
  }

  // --- Gastos ---

  Stream<QuerySnapshot<Map<String, dynamic>>> getExpensesStream(String categoryId) {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('Usuario no autenticado');
    return _firestore.collection('expenses')
      .where('uid', isEqualTo: uid)
      .where('categoryId', isEqualTo: categoryId)
      .orderBy('timestamp', descending: true)
      .snapshots();
  }

  Future<void> addExpense({
    required String categoryId,
    required String name,
    required double amount,
    required DateTime timestamp,
  }) async {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('Usuario no autenticado');
    await _firestore.collection('expenses').add({
      'uid': uid,
      'categoryId': categoryId,
      'name': name,
      'amount': amount,
      'timestamp': Timestamp.fromDate(timestamp),
    });
  }

  Future<void> updateExpense({
    required String expenseId,
    required String name,
    required double amount,
    required DateTime timestamp,
  }) async {
    await _firestore.collection('expenses').doc(expenseId).update({
      'name': name,
      'amount': amount,
      'timestamp': Timestamp.fromDate(timestamp),
    });
  }

  Future<void> deleteExpense(String expenseId) async {
    await _firestore.collection('expenses').doc(expenseId).delete();
  }

  // --- Presupuesto ---

  Stream<DocumentSnapshot<Map<String, dynamic>>> getBudgetStream() {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('Usuario no autenticado');
    return _firestore.collection('user_budget').doc(uid).snapshots();
  }

  Future<void> setBudget({
    required double income,
    required double savingGoal,
  }) async {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('Usuario no autenticado');

    final remaining = income - savingGoal;
    final weeklyBudget = remaining / 4;

    await _firestore.collection('user_budget').doc(uid).set({
      'income': income,
      'savingGoal': savingGoal,
      'weeklyBudget': weeklyBudget,
      'remainingBudget': weeklyBudget,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateRemainingBudget(double newRemaining) async {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('Usuario no autenticado');

    await _firestore.collection('user_budget').doc(uid).update({
      'remainingBudget': newRemaining,
    });
  }
}
