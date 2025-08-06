import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart'; // สำหรับจัดรูปแบบวันที่
import 'package:my_new_app/screens/add_ingredient_screen.dart';
import '../services/ingredient_service.dart';

class IngredientListScreen extends StatelessWidget {
  const IngredientListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    String? userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) {
      return Scaffold(
        appBar: AppBar(title: Text("วัตถุดิบของฉัน")),
        body: Center(
          child: Text("กรุณาเข้าสู่ระบบ", style: TextStyle(fontSize: 18)),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text("วัตถุดิบของฉัน")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(userId)
            .collection("ingredients")
            .orderBy("createdAt", descending: true)
            .snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("เกิดข้อผิดพลาดในการโหลดข้อมูล"));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text("ยังไม่มีวัตถุดิบ", style: TextStyle(fontSize: 18)),
            );
          }

          return ListView(
            children: snapshot.data!.docs.map((doc) {
              String id = doc.id;
              String name = doc["name"];
              String category = doc["category"];
              String expirationDateStr = doc["expirationDate"];
              double? weight = doc.data().toString().contains('weight')
                  ? (doc["weight"] as num).toDouble()
                  : null;
              String? unit =
                  doc.data().toString().contains('unit') ? doc["unit"] : null;

              String formattedDate;
              try {
                DateTime parsedDate = DateTime.parse(expirationDateStr);
                formattedDate = DateFormat('dd/MM/yyyy').format(parsedDate);
              } catch (e) {
                formattedDate = expirationDateStr; // fallback
              }

              return ListTile(
                title:
                    Text(name, style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                  "หมวดหมู่: $category | "
                  "${weight != null && unit != null ? "น้ำหนัก: $weight $unit | " : ""}"
                  "หมดอายุ: $formattedDate",
                ),
                trailing: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    bool confirmDelete = await _showDeleteDialog(context, name);
                    if (confirmDelete) {
                      await IngredientService().deleteIngredient(id);
                    }
                  },
                ),
              );
            }).toList(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddIngredientScreen()),
          );
        },
      ),
    );
  }

  Future<bool> _showDeleteDialog(
      BuildContext context, String ingredientName) async {
    return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text("ยืนยันการลบ"),
            content: Text("คุณแน่ใจหรือไม่ว่าต้องการลบ '$ingredientName' ?"),
            actions: [
              TextButton(
                child: Text("ยกเลิก"),
                onPressed: () => Navigator.pop(context, false),
              ),
              TextButton(
                child: Text("ลบ", style: TextStyle(color: Colors.red)),
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
        ) ??
        false;
  }
}
