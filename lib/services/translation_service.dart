import 'package:translator/translator.dart';

class TranslationService {
  final GoogleTranslator translator = GoogleTranslator();

  /// 🔁 ใช้สำหรับแปลข้อความทั่วไป เช่น วิธีปรุง
  /// จาก "อังกฤษ → ไทย"
  Future<String> translateText(String text) async {
    try {
      var translation = await translator.translate(text, from: 'en', to: 'th');
      return translation.text;
    } catch (e) {
      print("❌ แปลข้อความไม่สำเร็จ: $e");
      return text;
    }
  }

  /// 🌐 ใช้สำหรับแปลวัตถุดิบที่ผู้ใช้กรอก
  /// จาก "ไทย → อังกฤษ"
  Future<String> translateToEnglish(String text) async {
    try {
      var translation = await translator.translate(text, from: 'th', to: 'en');
      return translation.text;
    } catch (e) {
      print("❌ แปลวัตถุดิบไม่สำเร็จ: $e");
      return text;
    }
  }

  /// 🥬 แปลวัตถุดิบทั้งหมดที่ผู้ใช้กรอกทีละรายการ
  Future<List<String>> translateIngredients(List<String> ingredients) async {
    return await Future.wait(ingredients.map(translateToEnglish));
  }
}
