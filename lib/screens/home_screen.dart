import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _recommendedRecipes = [];

  @override
  void initState() {
    super.initState();
    _loadRecommendedRecipes();
  }

  Future<void> _loadRecommendedRecipes() async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      final ingredientSnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('ingredients')
          .get();

      List<String> userIngredients = ingredientSnapshot.docs
          .map((doc) => (doc['name'] as String).toLowerCase())
          .toList();

      final recipeSnapshot =
          await FirebaseFirestore.instance.collection('recipes').get();

      final recipes = recipeSnapshot.docs.map((doc) {
        final data = doc.data();
        final ingredients = List<String>.from(data['ingredients'] ?? []);
        final matchCount = ingredients
            .where((ing) => userIngredients.contains(ing.toLowerCase()))
            .length;
        return {
          'data': data,
          'matchCount': matchCount,
        };
      }).toList();

      recipes.sort((a, b) => ((b['matchCount'] ?? 0) as int)
          .compareTo((a['matchCount'] ?? 0) as int));

      setState(() {
        _recommendedRecipes =
            recipes.map((e) => e['data'] as Map<String, dynamic>).toList();
        _isLoading = false;
      });
    } catch (e) {
      print("❌ ดึงข้อมูลเมนูแนะนำไม่สำเร็จ: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("เมนูอาหารแนะนำ")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _recommendedRecipes.isEmpty
              ? const Center(child: Text("ไม่พบเมนูที่แนะนำ"))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "สำหรับคุณ",
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 200,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _recommendedRecipes.length,
                          itemBuilder: (context, index) {
                            final recipe = _recommendedRecipes[index];
                            return Container(
                              width: 160,
                              margin: const EdgeInsets.only(right: 12),
                              child: GestureDetector(
                                onTap: () {
                                  // TODO: ไปหน้า RecipeDetailScreen
                                },
                                child: Card(
                                  elevation: 3,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      ClipRRect(
                                        borderRadius:
                                            const BorderRadius.vertical(
                                                top: Radius.circular(16)),
                                        child: recipe['imageUrl'] != null
                                            ? CachedNetworkImage(
                                                imageUrl: recipe['imageUrl'],
                                                height: 100,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                              )
                                            : Container(
                                                height: 100,
                                                color: Colors.grey[300],
                                                child: const Icon(Icons.image,
                                                    size: 40),
                                              ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                          recipe['name'] ?? 'ไม่มีชื่อ',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8.0),
                                        child: Text(
                                          recipe['description'] ?? '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 12, color: Colors.grey),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
