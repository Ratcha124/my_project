import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RecipeDetailScreen extends StatelessWidget {
  final String name;
  final String image;
  final String description;
  final String? instructions;

  const RecipeDetailScreen({
    super.key,
    required this.name,
    required this.image,
    required this.description,
    this.instructions,
  });

  Future<void> _consumeIngredients(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final lines = description.split('\n');
    final usedLine = lines.firstWhere(
      (line) => line.contains('✅ วัตถุดิบที่มีแล้ว:'),
      orElse: () => '',
    );

    if (usedLine.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ไม่มีข้อมูลวัตถุดิบที่ใช้')),
      );
      return;
    }

    final rawIngredients =
        usedLine.replaceAll('✅ วัตถุดิบที่มีแล้ว: ', '').split(',');
    final userDoc =
        FirebaseFirestore.instance.collection('users').doc(user.uid);
    final ingredientsSnapshot = await userDoc.collection('ingredients').get();

    final batch = FirebaseFirestore.instance.batch();

    for (final item in rawIngredients) {
      final parts = item.trim().split(' ');
      if (parts.length < 3) continue;

      final amount = double.tryParse(parts[0]) ?? 0;
      final unit = parts[1];
      final name = parts.sublist(2).join(' ').toLowerCase();

      QueryDocumentSnapshot<Map<String, dynamic>>? doc;
      try {
        doc = ingredientsSnapshot.docs.firstWhere(
          (d) => (d['name'] as String).toLowerCase() == name,
        );
      } catch (e) {
        continue;
      }

      double currentWeight = (doc['weight'] as num?)?.toDouble() ?? 0;
      String currentUnit = doc['unit'] ?? 'g';

      double usedAmount = unit == 'kg' ? amount * 1000 : amount;
      double storedAmount =
          currentUnit == 'kg' ? currentWeight * 1000 : currentWeight;

      double newAmount = storedAmount - usedAmount;
      if (newAmount < 0) newAmount = 0;

      double finalWeight = currentUnit == 'kg' ? newAmount / 1000 : newAmount;

      batch.update(doc.reference, {'weight': finalWeight});
    }

    await batch.commit();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('ทำเมนูนี้สำเร็จ และหักวัตถุดิบเรียบร้อย')),
    );
  }

  // ฟังก์ชันจำลองการแปล instructions เป็นภาษาไทย
  String _translateInstructions(String input) {
    // จริงๆ ควรแปลผ่าน Google Translate API แต่ตอนนี้ mock ไว้ก่อน
    return "👉 ขั้นตอนการปรุง (แปลแล้ว):\n$input\n\n*หมายเหตุ: ข้อความนี้เป็นเพียงตัวอย่างการแปล";
  }

  @override
  Widget build(BuildContext context) {
    final lines = description.split('\n');
    final hasIngredients = lines.isNotEmpty ? lines[0] : '';
    final missedIngredients = lines.length > 1 ? lines[1] : '';

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _consumeIngredients(context),
        label: const Text("ทำเมนูนี้เลย"),
        icon: const Icon(Icons.local_dining),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: image.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: image,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            const CircularProgressIndicator(),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error, size: 60),
                      ),
                    )
                  : const Icon(Icons.image_not_supported, size: 60),
            ),
            const SizedBox(height: 16),
            Text(name,
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: const [
                Icon(Icons.check, color: Colors.green),
                SizedBox(width: 6),
                Text("วัตถุดิบที่มีแล้ว",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 32, top: 4, bottom: 12),
              child: Text(
                hasIngredients.replaceAll('✅ วัตถุดิบที่มีแล้ว: ', ''),
                style: const TextStyle(color: Colors.black87),
              ),
            ),
            Row(
              children: const [
                Icon(Icons.close, color: Colors.red),
                SizedBox(width: 6),
                Text("วัตถุดิบที่ยังขาด",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 32, top: 4, bottom: 12),
              child: Text(
                missedIngredients.replaceAll('❌ วัตถุดิบที่ยังขาด: ', ''),
                style: const TextStyle(color: Colors.black87),
              ),
            ),
            const Divider(height: 32),
            Row(
              children: const [
                Icon(Icons.menu_book, color: Colors.blueAccent),
                SizedBox(width: 6),
                Text("วิธีปรุงอาหาร",
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 8),
            instructions != null && instructions!.trim().isNotEmpty
                ? Text(_translateInstructions(instructions!))
                : const Text(
                    "ไม่มีข้อมูลวิธีปรุงจาก API",
                    style: TextStyle(color: Colors.grey),
                  ),
          ],
        ),
      ),
    );
  }
}
