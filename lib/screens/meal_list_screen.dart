import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import 'meal_detail_screen.dart';

class MealListScreen extends StatefulWidget {
  final String categoryName;
  final MealApi? api;

  const MealListScreen({super.key, required this.categoryName, this.api});

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  late final MealApi _api = widget.api ?? MealApi();

  List<Meal> _meals = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals({bool refresh = false}) async {
    setState(() {
      _isLoading = !refresh;
      _error = null;
    });

    try {
      final meals = await _api.fetchMealsByCategory(widget.categoryName);

      if (!mounted) {
        return;
      }

      setState(() {
        _meals = meals;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _error = 'Failed to load meals.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.categoryName)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadMeals, child: const Text('Retry')),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadMeals(refresh: true),
      child: _meals.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(
                  height: 160,
                  child: Center(child: Text('No meals found.')),
                ),
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: _meals.length,
              itemBuilder: (context, index) {
                final meal = _meals[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: SizedBox(
                      width: 60,
                      height: 60,
                      child: meal.imageUrl.isEmpty
                          ? const Icon(Icons.restaurant)
                          : Image.network(
                              meal.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(Icons.broken_image);
                              },
                            ),
                    ),
                    title: Text(meal.name),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              MealDetailScreen(mealId: meal.id, api: _api),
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
