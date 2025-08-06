import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:my_new_app/services/auth_service.dart'; // ✅ 1. Import AuthService
import 'register_screen.dart';
import 'main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService =
      AuthService(); // ✅ 2. สร้าง instance ของ AuthService

  String? _errorMessage;
  bool _isLoading = false;

  // --- ฟังก์ชันสำหรับล็อกอินด้วย Email/Password (ปรับปรุงใหม่) ---
  Future<void> _signInWithEmail() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _errorMessage = "กรุณากรอกอีเมลและรหัสผ่าน");
      return;
    }
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      User? user = await _authService.signIn(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
      if (user != null && mounted) {
        _navigateToMainScreen();
      }
    } catch (e) {
      setState(() => _errorMessage = "อีเมลหรือรหัสผ่านไม่ถูกต้อง");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // --- ✅ 3. ฟังก์ชันใหม่สำหรับ Social Logins ---
  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      User? user = await _authService.signInWithGoogle();
      if (user != null && mounted) {
        _navigateToMainScreen();
      }
    } catch (e) {
      setState(() => _errorMessage = "ไม่สามารถเข้าสู่ระบบด้วย Google ได้");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _signInWithFacebook() async {
    setState(() => _isLoading = true);
    try {
      User? user = await _authService.signInWithFacebook();
      if (user != null && mounted) {
        _navigateToMainScreen();
      }
    } catch (e) {
      setState(() => _errorMessage = "ไม่สามารถเข้าสู่ระบบด้วย Facebook ได้");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _navigateToMainScreen() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => MainScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 166, 192, 158), // สีพื้นหลัง
      body: Center(
        child: SingleChildScrollView(
          // ใช้ SingleChildScrollView เพื่อกันหน้าจอล้น
          padding: EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --- ส่วนโลโก้และชื่อแอป ---
              Image.asset('assets/logo.png',
                  height: 100), // ตรวจสอบว่ามีไฟล์ logo.png ใน assets
              SizedBox(height: 10),
              Text(
                "HealMe",
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800]),
              ),
              Text("Healthy meals for a healthier life",
                  style: TextStyle(color: Colors.green[700])),
              SizedBox(height: 30),

              // --- ช่องกรอกข้อมูล ---
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: "อีเมล", // ปรับให้รับเฉพาะอีเมลเพื่อความปลอดภัย
                  prefixIcon: Icon(Icons.email),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
              ),
              SizedBox(height: 15),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "รหัสผ่าน",
                  prefixIcon: Icon(Icons.lock),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
              ),
              if (_errorMessage != null) ...[
                SizedBox(height: 15),
                Text(_errorMessage!, style: TextStyle(color: Colors.red[700])),
              ],
              SizedBox(height: 20),

              // --- ส่วนของปุ่ม ---
              if (_isLoading)
                CircularProgressIndicator()
              else ...[
                // --- ปุ่มล็อกอินด้วยอีเมล ---
                ElevatedButton(
                  onPressed: _signInWithEmail,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(vertical: 15),
                    minimumSize:
                        Size(double.infinity, 50), // ทำให้ปุ่มเต็มความกว้าง
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text("เข้าสู่ระบบ",
                      style: TextStyle(fontSize: 18, color: Colors.white)),
                ),
                SizedBox(height: 20),

                // ✅ 4. UI ใหม่สำหรับ Social Login ---
                Row(
                  children: <Widget>[
                    Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text("หรือ",
                          style: TextStyle(color: Colors.grey[700])),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // --- ปุ่ม Google ---
                    InkWell(
                      onTap: _signInWithGoogle,
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 4,
                                  offset: Offset(0, 2))
                            ]),
                        child:
                            Image.asset('assets/google_logo.png', height: 32),
                      ),
                    ),
                    SizedBox(width: 25),
                    // --- ปุ่ม Facebook ---
                    InkWell(
                      onTap: _signInWithFacebook,
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 4,
                                  offset: Offset(0, 2))
                            ]),
                        child:
                            Image.asset('assets/facebook_logo.png', height: 32),
                      ),
                    ),
                  ],
                ),
              ],
              SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => RegisterScreen()),
                  );
                },
                child: Text(
                  "ยังไม่มีบัญชี? ลงทะเบียนตอนนี้",
                  style: TextStyle(color: Colors.blue[700]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
