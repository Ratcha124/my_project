import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? user;
  Map<String, dynamic>? userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    user = _auth.currentUser;
    if (user != null) {
      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();

      setState(() {
        userData = userDoc.data() as Map<String, dynamic>?;
        _isLoading = false;
      });
    }
  }

  void _signOut() async {
    await _auth.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _editProfile() async {
    if (userData == null) return;

    final newName = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          currentName: userData!["username"] ?? "ไม่มีชื่อ",
        ),
      ),
    );

    if (newName != null && newName != userData!["username"]) {
      setState(() {
        userData!["username"] = newName; // ✅ อัปเดตชื่อใหม่ใน UI
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("ตั้งค่าบัญชีผู้ใช้"),
        backgroundColor: Colors.green[200],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : userData == null
              ? Center(child: Text("ไม่พบข้อมูลผู้ใช้"))
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: userData!["profileImage"] != null
                            ? NetworkImage(userData!["profileImage"])
                            : null,
                        backgroundColor: Colors.grey[300],
                        child: userData!["profileImage"] == null
                            ? Icon(Icons.person, size: 50, color: Colors.white)
                            : null,
                      ),
                      SizedBox(height: 10),
                      Text(
                        userData!["username"] ?? "ผู้ใช้ไม่ระบุชื่อ",
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 5),
                      ElevatedButton(
                        onPressed: _editProfile, // ✅ แก้ไขให้รับค่ากลับมา
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[300]),
                        child: Text("แก้ไขโปรไฟล์"),
                      ),
                      SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: _signOut,
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[300]),
                        child: Text("ออกจากระบบ"),
                      ),
                    ],
                  ),
                ),
    );
  }
}
