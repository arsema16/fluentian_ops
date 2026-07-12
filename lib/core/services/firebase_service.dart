// lib/core/services/firebase_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../data/models/budget_model.dart';
import '../../data/models/task_model.dart';
import '../../data/models/letter_model.dart';
import '../../data/models/reference_letter_model.dart';
import '../../data/models/staff_model.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  // Get current user
  static User? get currentUser => _auth.currentUser;

  // Sync budgets to Firestore
  static Future<void> syncBudgets(List<BudgetModel> budgets) async {
    final batch = _firestore.batch();
    for (final budget in budgets) {
      final doc = _firestore.collection('budgets').doc(budget.id);
      batch.set(doc, budget.toMap());
    }
    await batch.commit();
  }

  // Sync tasks to Firestore
  static Future<void> syncTasks(List<TaskModel> tasks) async {
    final batch = _firestore.batch();
    for (final task in tasks) {
      final doc = _firestore.collection('tasks').doc(task.id);
      batch.set(doc, task.toMap());
    }
    await batch.commit();
  }

  // Sync letters to Firestore
  static Future<void> syncLetters(
      List<InboundLetterModel> inbound, List<OutboundLetterModel> outbound) async {
    final batch = _firestore.batch();
    for (final letter in inbound) {
      final doc = _firestore.collection('inboundLetters').doc(letter.id);
      batch.set(doc, letter.toMap());
    }
    for (final letter in outbound) {
      final doc = _firestore.collection('outboundLetters').doc(letter.id);
      batch.set(doc, letter.toMap());
    }
    await batch.commit();
  }

  // Sync reference letters to Firestore
  static Future<void> syncReferenceLetters(List<ReferenceLetterModel> letters) async {
    final batch = _firestore.batch();
    for (final letter in letters) {
      final doc = _firestore.collection('referenceLetters').doc(letter.id);
      batch.set(doc, letter.toMap());
    }
    await batch.commit();
  }

  // Sync staff to Firestore
  static Future<void> syncStaff(List<StaffModel> staff) async {
    final batch = _firestore.batch();
    for (final member in staff) {
      final doc = _firestore.collection('staff').doc(member.id);
      batch.set(doc, member.toMap());
    }
    await batch.commit();
  }

  // Get budgets from Firestore
  static Future<List<BudgetModel>> getBudgets() async {
    final snapshot = await _firestore.collection('budgets').get();
    return snapshot.docs.map((doc) => BudgetModel.fromMap(doc.data())).toList();
  }

  // Get tasks from Firestore
  static Future<List<TaskModel>> getTasks() async {
    final snapshot = await _firestore.collection('tasks').get();
    return snapshot.docs.map((doc) => TaskModel.fromMap(doc.data())).toList();
  }

  // Get inbound letters from Firestore
  static Future<List<InboundLetterModel>> getInboundLetters() async {
    final snapshot = await _firestore.collection('inboundLetters').get();
    return snapshot.docs.map((doc) => InboundLetterModel.fromMap(doc.data())).toList();
  }

  // Get outbound letters from Firestore
  static Future<List<OutboundLetterModel>> getOutboundLetters() async {
    final snapshot = await _firestore.collection('outboundLetters').get();
    return snapshot.docs.map((doc) => OutboundLetterModel.fromMap(doc.data())).toList();
  }

  // Get reference letters from Firestore
  static Future<List<ReferenceLetterModel>> getReferenceLetters() async {
    final snapshot = await _firestore.collection('referenceLetters').get();
    return snapshot.docs.map((doc) => ReferenceLetterModel.fromMap(doc.data())).toList();
  }

  // Get staff from Firestore
  static Future<List<StaffModel>> getStaff() async {
    final snapshot = await _firestore.collection('staff').get();
    return snapshot.docs.map((doc) => StaffModel.fromMap(doc.data())).toList();
  }

  // Sync all data
  static Future<void> syncAll({
    required List<BudgetModel> budgets,
    required List<TaskModel> tasks,
    required List<InboundLetterModel> inboundLetters,
    required List<OutboundLetterModel> outboundLetters,
    required List<ReferenceLetterModel> referenceLetters,
    required List<StaffModel> staff,
  }) async {
    await Future.wait([
      syncBudgets(budgets),
      syncTasks(tasks),
      syncLetters(inboundLetters, outboundLetters),
      syncReferenceLetters(referenceLetters),
      syncStaff(staff),
    ]);
  }

  // Pull all data from Firestore
  static Future<Map<String, dynamic>> pullAll() async {
    final results = await Future.wait([
      getBudgets(),
      getTasks(),
      getInboundLetters(),
      getOutboundLetters(),
      getReferenceLetters(),
      getStaff(),
    ]);

    return {
      'budgets': results[0],
      'tasks': results[1],
      'inboundLetters': results[2],
      'outboundLetters': results[3],
      'referenceLetters': results[4],
      'staff': results[5],
    };
  }
}
