import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import 'meal_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final MealApi? api;

  const SearchScreen({super.key, this.api});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final MealApi _api = widget.api ?? MealApi();

  final TextEditingController _controller = TextEditingController();

  List<Meal> _meals = [];
  bool _isLoading = false;
  String? _error;
  String _lastQuery = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String input) async {
    if (_isLoading) {
      return;
    }

    final query = input.trim();

    if (query.isEmpty) {
      setState(() {
        _meals = [];
        _error = null;
        _lastQuery = '';
      });
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _error = null;
      _lastQuery = query;
      _meals = [];
    });

    try {
      final meals = await _api.searchMeals(query);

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
        _error = 'Failed to search meals.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              enabled: !_isLoading,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              decoration: InputDecoration(
                labelText: 'Meal name',
                hintText: 'Enter meal name',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Search meals',
                  onPressed: _isLoading
                      ? null
                      : () => _search(_controller.text),
                  icon: const Icon(Icons.search),
                ),
              ),
            ),
          ),
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  Widget _buildResults() {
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
            ElevatedButton(
              onPressed: () => _search(_lastQuery),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_lastQuery.isEmpty) {
      return const Center(child: Text('Enter a meal name to search.'));
    }

    if (_meals.isEmpty) {
      return const Center(child: Text('No meals found.'));
    }

    return ListView.builder(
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
    );
  }
}
