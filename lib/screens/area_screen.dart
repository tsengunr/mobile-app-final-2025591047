import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import 'meal_detail_screen.dart';

class AreaScreen extends StatefulWidget {
  final MealApi? api;

  const AreaScreen({super.key, this.api});

  @override
  State<AreaScreen> createState() => _AreaScreenState();
}

class _AreaScreenState extends State<AreaScreen> {
  late final MealApi _api = widget.api ?? MealApi();

  List<String> _areas = [];
  List<Meal> _meals = [];

  String? _selectedArea;

  bool _isLoadingAreas = true;
  bool _isLoadingMeals = false;

  String? _areasError;
  String? _mealsError;

  @override
  void initState() {
    super.initState();
    _loadAreas();
  }

  Future<void> _loadAreas() async {
    setState(() {
      _isLoadingAreas = true;
      _areasError = null;
    });

    try {
      final areas = await _api.fetchAreas();

      if (!mounted) {
        return;
      }

      setState(() {
        _areas = areas;
        _isLoadingAreas = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _areasError = 'Failed to load cuisines.';
        _isLoadingAreas = false;
      });
    }
  }

  Future<void> _loadMeals(String area) async {
    if (_isLoadingMeals) {
      return;
    }

    setState(() {
      _selectedArea = area;
      _isLoadingMeals = true;
      _mealsError = null;
      _meals = [];
    });

    try {
      final meals = await _api.fetchMealsByArea(area);

      if (!mounted) {
        return;
      }

      setState(() {
        _meals = meals;
        _isLoadingMeals = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _mealsError = 'Failed to load meals.';
        _isLoadingMeals = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Explore cuisines')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoadingAreas) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_areasError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_areasError!),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _loadAreas, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (_areas.isEmpty) {
      return const Center(child: Text('No cuisines available.'));
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),

              const SizedBox(height: 20),

              const Text(
                'Select an area',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              _buildDropdown(),
            ],
          ),
        ),

        Expanded(child: _buildResults()),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF202226),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.public, color: Color(0xFFBFC3CA), size: 28),

          SizedBox(height: 12),

          Text(
            'A world of flavors.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 6),

          Text(
            'Explore recipes by their origin.',
            style: TextStyle(color: Color(0xFFBFC3CA)),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedArea,
          hint: const Text('Choose a cuisine'),
          isExpanded: true,
          items: _areas.map((area) {
            return DropdownMenuItem<String>(value: area, child: Text(area));
          }).toList(),
          onChanged: _isLoadingMeals
              ? null
              : (area) {
                  if (area != null) {
                    _loadMeals(area);
                  }
                },
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_isLoadingMeals) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_mealsError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_mealsError!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                _loadMeals(_selectedArea!);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_selectedArea == null) {
      return const Center(child: Text('Choose a cuisine to explore meals.'));
    }

    if (_meals.isEmpty) {
      return const Center(child: Text('No meals found.'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(
            '${_meals.length} meals found',
            style: const TextStyle(fontSize: 13),
          ),
        ),

        Expanded(
          child: ListView.builder(
            itemCount: _meals.length,
            itemBuilder: (context, index) {
              final meal = _meals[index];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
        ),
      ],
    );
  }
}
