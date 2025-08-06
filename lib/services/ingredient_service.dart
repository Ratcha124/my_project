import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class IngredientService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// ✅ เพิ่มวัตถุดิบ
  Future<void> addIngredient(
    String name,
    String category,
    DateTime expirationDate,
    double weight, // ✅ เพิ่ม
    String unit, // ✅ เพิ่ม
  ) async {
    String? userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _firestore
        .collection("users")
        .doc(userId)
        .collection("ingredients")
        .add({
      "name": name,
      "category": category,
      "expirationDate": expirationDate.toIso8601String(),
      "weight": weight, // ✅ บันทึกน้ำหนัก
      "unit": unit, // ✅ บันทึกหน่วย
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  /// ✅ แก้ไขวัตถุดิบ
  Future<void> updateIngredient(
    String ingredientId,
    String name,
    String category,
    DateTime expirationDate,
    double weight, // ✅ เพิ่ม
    String unit, // ✅ เพิ่ม
  ) async {
    String? userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _firestore
        .collection("users")
        .doc(userId)
        .collection("ingredients")
        .doc(ingredientId)
        .update({
      "name": name,
      "category": category,
      "expirationDate": expirationDate.toIso8601String(),
      "weight": weight, // ✅ แก้ไขน้ำหนัก
      "unit": unit, // ✅ แก้ไขหน่วย
    });
  }

  /// ✅ ลบวัตถุดิบ
  Future<void> deleteIngredient(String ingredientId) async {
    String? userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _firestore
        .collection("users")
        .doc(userId)
        .collection("ingredients")
        .doc(ingredientId)
        .delete();
  }

  /// ✅ ดึงชื่อวัตถุดิบทั้งหมดของผู้ใช้
  Future<List<String>> getIngredientNames() async {
    String? userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    try {
      final snapshot = await _firestore
          .collection("users")
          .doc(userId)
          .collection("ingredients")
          .get();

      return snapshot.docs
          .map((doc) => doc.data()['name'] as String? ?? '')
          .where((name) => name.isNotEmpty)
          .toList();
    } catch (e) {
      print('❌ ดึงวัตถุดิบไม่สำเร็จ: $e');
      return [];
    }
  }
}
