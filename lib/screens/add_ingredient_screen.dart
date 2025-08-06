import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/ingredient_service.dart';

class AddIngredientScreen extends StatefulWidget {
  const AddIngredientScreen({super.key});

  @override
  _AddIngredientScreenState createState() => _AddIngredientScreenState();
}

class _AddIngredientScreenState extends State<AddIngredientScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _weightController =
      TextEditingController(); // ✅ เพิ่ม
  String _weightUnit = 'g'; // ✅ หน่วยน้ำหนัก
  String _selectedCategory = "ผัก";
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveIngredient() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("กรุณากรอกชื่อวัตถุดิบ")),
      );
      return;
    }

    final double? weight = double.tryParse(_weightController.text.trim());
    if (weight == null || weight <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("กรุณากรอกน้ำหนักที่ถูกต้อง")),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      print("🔄 กำลังบันทึกวัตถุดิบ...");

      await IngredientService().addIngredient(
        _nameController.text.trim(),
        _selectedCategory,
        _selectedDate,
        weight,
        _weightUnit,
      );

      print("✅ บันทึกวัตถุดิบสำเร็จ!");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("บันทึกวัตถุดิบเรียบร้อย!")),
      );

      // รีเซ็ตค่า
      _nameController.clear();
      _weightController.clear();
      _selectedCategory = "ผัก";
      _weightUnit = "g";
      _selectedDate = DateTime.now();

      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        print("⚠️ ไม่สามารถ pop ได้");
      }
    } catch (e) {
      print("❌ เกิดข้อผิดพลาด: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("เกิดข้อผิดพลาด: $e")),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("เพิ่มวัตถุดิบ")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: "ชื่อวัตถุดิบ"),
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ["ผัก", "เนื้อสัตว์", "ผลไม้", "อื่นๆ"]
                  .map((category) => ChoiceChip(
                        label: Text(category),
                        selected: _selectedCategory == category,
                        onSelected: (bool selected) {
                          setState(() {
                            _selectedCategory = category;
                          });
                        },
                      ))
                  .toList(),
            ),
            SizedBox(height: 10),

            // ✅ กรอกน้ำหนัก + หน่วย
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _weightController,
                    keyboardType:
                        TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(labelText: "น้ำหนัก"),
                  ),
                ),
                SizedBox(width: 8),
                DropdownButton<String>(
                  value: _weightUnit,
                  items: ['g', 'kg'].map((unit) {
                    return DropdownMenuItem(
                      value: unit,
                      child: Text(unit),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _weightUnit = value!;
                    });
                  },
                ),
              ],
            ),

            SizedBox(height: 10),
            Row(
              children: [
                Text(
                    "วันหมดอายุ: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}"),
                IconButton(
                  icon: Icon(Icons.calendar_today),
                  onPressed: () => _pickDate(context),
                ),
              ],
            ),
            SizedBox(height: 20),
            _isLoading
                ? CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _saveIngredient,
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: Text("บันทึกวัตถุดิบ"),
                  ),
          ],
        ),
      ),
    );
  }
}
