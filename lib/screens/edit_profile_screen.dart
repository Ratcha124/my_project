import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EditProfileScreen extends StatefulWidget {
  final String currentName; // ✅ รับค่าชื่อปัจจุบันจากหน้าโปรไฟล์

  const EditProfileScreen({super.key, required this.currentName});

  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
  }

  Future<void> _updateProfile() async {
    try {
      String userId = FirebaseAuth.instance.currentUser!.uid;

      // ✅ อัปเดตชื่อใน Firestore
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'username': _nameController.text.trim(),
      });

      print("✅ อัปเดตชื่อสำเร็จ");

      // ✅ ส่งค่าชื่อใหม่กลับไปที่ `profile_screen.dart`
      Navigator.pop(context, _nameController.text.trim());
    } catch (e) {
      print("❌ เกิดข้อผิดพลาดในการอัปเดตโปรไฟล์: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Edit Profile')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'User Name'),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _updateProfile, // ✅ กดแล้วอัปเดต Firebase
              child: Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
