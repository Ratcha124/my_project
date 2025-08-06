import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../services/recipe_service.dart';
import '../services/translation_service.dart';
import 'recipe_detail_screen.dart';

class RecommendedRecipesScreen extends StatefulWidget {
  final List<String> userIngredients;

  const RecommendedRecipesScreen({super.key, required this.userIngredients});

  @override
  _RecommendedRecipesScreenState createState() =>
      _RecommendedRecipesScreenState();
}

class _RecommendedRecipesScreenState extends State<RecommendedRecipesScreen> {
  final _translationService = TranslationService();
  List<Map<String, dynamic>> _recipes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchRecipes();
  }

  Future<void> _fetchRecipes() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final translatedIngredients = await _translationService
          .translateIngredients(widget.userIngredients);

      final rawRecipes =
          await RecipeService().getRecipes(translatedIngredients);
      final limitedRecipes = rawRecipes.take(10).toList();

      List<Map<String, dynamic>> results = [];

      for (var r in limitedRecipes) {
        if (!mounted) return;

        final used = (r['usedIngredients'] as List).cast<Map>();
        final missed = (r['missedIngredients'] as List).cast<Map>();

        final usedNames = used.map((e) => e['name']?.toString() ?? '').toList();
        final missedNames =
            missed.map((e) => e['name']?.toString() ?? '').toList();

        final translatedUsed =
            await _translationService.translateIngredients(usedNames);
        if (!mounted) return;
        final translatedMissed =
            await _translationService.translateIngredients(missedNames);
        if (!mounted) return;
        final translatedTitle = await _translationService
            .translateText(r['title']?.toString() ?? 'ไม่มีชื่อเมนู');
        if (!mounted) return;

        results.add({
          ...r,
          'translatedTitle': translatedTitle,
          'translatedUsed': translatedUsed,
          'translatedMissed': translatedMissed,
        });
      }

      if (!mounted) return;
      setState(() {
        _recipes = results;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'เกิดข้อผิดพลาด: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('เมนูที่คุณทำได้')),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('กำลังโหลดเมนู... โปรดรอสักครู่'),
                ],
              ),
            )
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('❌ $_error'),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: _fetchRecipes,
                        child: const Text('ลองใหม่'),
                      ),
                    ],
                  ),
                )
              : _recipes.isEmpty
                  ? const Center(child: Text('ไม่พบเมนูแนะนำ'))
                  : ListView.builder(
                      itemCount: _recipes.length,
                      itemBuilder: (context, index) {
                        final r = _recipes[index];
                        final title = r['translatedTitle'] ??
                            r['title'] ??
                            'ไม่มีชื่อเมนู';
                        final image = r['image'] ?? '';
                        final id = r['id'] ?? 0;

                        final usedTranslated =
                            (r['translatedUsed'] as List).join(', ');
                        final missedTranslated =
                            (r['translatedMissed'] as List).join(', ');

                        final isComplete =
                            (r['missedIngredients'] as List).isEmpty;

                        final description =
                            '✅ วัตถุดิบที่มีแล้ว: $usedTranslated\n❌ วัตถุดิบที่ยังขาด: $missedTranslated';

                        return Card(
                          margin: const EdgeInsets.symmetric(
                              vertical: 6, horizontal: 12),
                          child: ListTile(
                            leading: image.isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: CachedNetworkImage(
                                      imageUrl: image,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) =>
                                          const CircularProgressIndicator(
                                              strokeWidth: 2),
                                      errorWidget: (context, url, error) =>
                                          const Icon(Icons.error, size: 50),
                                    ),
                                  )
                                : const Icon(Icons.image_not_supported,
                                    size: 50),
                            title: Text(title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Row(
                              children: [
                                Icon(
                                  isComplete
                                      ? Icons.check_circle
                                      : Icons.warning_amber_rounded,
                                  color:
                                      isComplete ? Colors.green : Colors.orange,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  isComplete
                                      ? 'วัตถุดิบครบแล้ว'
                                      : 'ยังขาดวัตถุดิบบางอย่าง',
                                  style: TextStyle(
                                      color: isComplete
                                          ? Colors.green
                                          : Colors.orange),
                                ),
                              ],
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios,
                                size: 16, color: Colors.grey),
                            onTap: () async {
                              final rawInstructions = await RecipeService()
                                  .getRecipeInstructions(id);
                              if (!mounted) return;
                              final translatedInstructions =
                                  await _translationService.translateText(
                                      rawInstructions ?? 'ไม่มีขั้นตอน');
                              if (!mounted) return;
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RecipeDetailScreen(
                                    name: title,
                                    image: image,
                                    description: description,
                                    instructions: translatedInstructions,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
    );
  }
}
