import 'dart:convert';
import 'package:http/http.dart' as http;

class RecipeService {
  final String apiKey = '1946b4d34ac840de9c3dbf3903e1cba4';
  final String baseUrl = 'https://api.spoonacular.com';

  /// ดึงเมนูอาหารที่สามารถทำได้จากวัตถุดิบที่ระบุ
  Future<List<Map<String, dynamic>>> getRecipes(
      List<String> ingredients) async {
    if (ingredients.isEmpty) return [];

    final ingredientsString = ingredients.join(',');
    final url = Uri.parse(
      '$baseUrl/recipes/findByIngredients?ingredients=$ingredientsString&number=10&ranking=1&ignorePantry=true&apiKey=$apiKey',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      throw Exception(
          '❌ ไม่สามารถโหลดเมนูอาหารได้ (HTTP ${response.statusCode})');
    }
  }

  /// ดึงขั้นตอนการทำอาหารจาก recipeId
  Future<String?> getRecipeInstructions(int recipeId) async {
    final url = Uri.parse(
      '$baseUrl/recipes/$recipeId/analyzedInstructions?apiKey=$apiKey',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      if (data.isEmpty || data[0]['steps'] == null) return null;

      final steps = data[0]['steps'] as List<dynamic>;

      return steps
          .map((step) => "• ${step['step']}".trim())
          .join('\n')
          .toString();
    } else {
      throw Exception(
          '❌ ไม่สามารถโหลดขั้นตอนทำอาหารได้ (HTTP ${response.statusCode})');
    }
  }

  /// ดึงจำนวนสูตรอาหารทั้งหมดที่มีในระบบ
  Future<int> getTotalRecipeCount() async {
    final url = Uri.parse(
      '$baseUrl/recipes/complexSearch?number=1&apiKey=$apiKey',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      return data['totalResults'] ?? 0;
    } else {
      throw Exception(
          '❌ ไม่สามารถดึงจำนวนเมนูทั้งหมดได้ (HTTP ${response.statusCode})');
    }
  }
}
