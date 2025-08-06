import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> addIngredient(
      String name, String category, DateTime expirationDate) async {
    try {
      String uid = _auth.currentUser!.uid; // ดึง UID ของผู้ใช้ที่ล็อกอินอยู่

      await _firestore
          .collection('users')
          .doc(uid)
          .collection('ingredients')
          .add({
        'name': name,
        'category': category,
        'expiration_date': expirationDate.toIso8601String(),
        'created_at': FieldValue.serverTimestamp(),
      });

      print("✅ วัตถุดิบถูกบันทึกเรียบร้อย!");
    } catch (error) {
      print("❌ เกิดข้อผิดพลาด: $error");
    }
  }

  Future<List<Map<String, dynamic>>> getIngredients() async {
    try {
      String uid = _auth.currentUser!.uid;

      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('ingredients')
          .orderBy('created_at', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();
    } catch (error) {
      print("❌ เกิดข้อผิดพลาด: $error");
      return [];
    }
  }
}
