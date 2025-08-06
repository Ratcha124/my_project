// เพิ่ม import ที่จำเป็น 3 บรรทัดนี้ที่ด้านบนของไฟล์
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
// -----------------------------------------

import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // เพิ่ม Firestore instance เพื่อใช้สร้างข้อมูล user
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🔹 ลงทะเบียนผู้ใช้ใหม่ (โค้ดเดิมของคุณ)
  Future<User?> signUp(String email, String password) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print("🔥 Firebase Error: ${e.code} - ${e.message}");
      return null;
    } catch (e) {
      print("⚠️ Unknown Error: $e");
      return null;
    }
  }

  // 🔹 เข้าสู่ระบบ (โค้ดเดิมของคุณ)
  Future<User?> signIn(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print("🔥 Firebase Error: ${e.code} - ${e.message}");
      return null;
    } catch (e) {
      print("⚠️ Unknown Error: $e");
      return null;
    }
  }

  // ===================================================================
  // == ฟังก์ชันใหม่ที่เพิ่มเข้ามาสำหรับ Social Login ==
  // ===================================================================

  // 🔹 เข้าสู่ระบบด้วย Google
  Future<User?> signInWithGoogle() async {
    try {
      // 1. เริ่มกระบวนการ Google Sign In
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        return null; // ผู้ใช้กดยกเลิก
      }

      // 2. ขอ Authentication Details จาก Google
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 3. นำ Credential ไปล็อกอินใน Firebase Auth
      UserCredential userCredential =
          await _auth.signInWithCredential(credential);
      User? user = userCredential.user;

      // 4. (สำคัญมาก) ตรวจสอบว่าถ้าเป็นผู้ใช้ใหม่ ให้สร้างข้อมูลใน Firestore ด้วย
      if (user != null && userCredential.additionalUserInfo!.isNewUser) {
        await _firestore.collection('users').doc(user.uid).set({
          'username': user.displayName ?? 'Google User',
          'email': user.email,
          'createdAt': FieldValue.serverTimestamp(),
          // เพิ่ม field เริ่มต้นอื่นๆ ตามต้องการ เช่น weight, height เป็นค่าว่าง
          'weight': null,
          'height': null,
          'bmi': null,
        });
      }

      return user;
    } catch (e) {
      print("⚠️ Google Sign-In Error: $e");
      return null;
    }
  }

  // 🔹 เข้าสู่ระบบด้วย Facebook
  Future<User?> signInWithFacebook() async {
    try {
      // 1. เริ่มกระบวนการ Facebook Login
      final LoginResult result = await FacebookAuth.instance.login();

      if (result.status == LoginStatus.success) {
        final AccessToken accessToken = result.accessToken!;
        // ใช้ accessToken.token แทน tokenString
        final AuthCredential credential =
            FacebookAuthProvider.credential(accessToken.token);

        // 2. นำ Credential ไปล็อกอินใน Firebase Auth
        UserCredential userCredential =
            await _auth.signInWithCredential(credential);
        User? user = userCredential.user;

        // 3. (สำคัญมาก) ตรวจสอบว่าถ้าเป็นผู้ใช้ใหม่ ให้สร้างข้อมูลใน Firestore ด้วย
        if (user != null && userCredential.additionalUserInfo!.isNewUser) {
          await _firestore.collection('users').doc(user.uid).set({
            'username': user.displayName ?? 'Facebook User',
            'email': user.email,
            'createdAt': FieldValue.serverTimestamp(),
            // เพิ่ม field เริ่มต้นอื่นๆ ตามต้องการ
            'weight': null,
            'height': null,
            'bmi': null,
          });
        }
        return user;
      } else {
        return null; // ผู้ใช้กดยกเลิก
      }
    } catch (e) {
      print("⚠️ Facebook Sign-In Error: $e");
      return null;
    }
  }

  // 🔹 ออกจากระบบ (โค้ดเดิมของคุณ)
  Future<void> signOut() async {
    // เพิ่มการ sign out จาก google และ facebook ด้วยเผื่อไว้
    await GoogleSignIn().signOut();
    await FacebookAuth.instance.logOut();
    await _auth.signOut();
  }

  // 🔹 ตรวจสอบสถานะผู้ใช้ปัจจุบัน (โค้ดเดิมของคุณ)
  User? getCurrentUser() {
    return _auth.currentUser;
  }
}

// *** ลบ extension tokenString ที่ไม่จำเป็นออกไป ***
