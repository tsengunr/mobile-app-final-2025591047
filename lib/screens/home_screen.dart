import 'package:flutter/material.dart';

import '../models/category.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../theme/app_theme.dart';
import '../widgets/screen_state.dart';
import '../widgets/category_card.dart';

import 'meal_list_screen.dart';
import 'meal_detail_screen.dart';
import 'about_screen.dart';
import 'area_screen.dart';

class HomeScreen extends StatefulWidget {
  final MealApi? api;
  final bool isDarkMode;
  final Future<void> Function(bool)? onThemeChanged;
  final bool isActive;

  const HomeScreen({
    super.key,
    this.api,
    this.isDarkMode = false,
    this.onThemeChanged,
    this.isActive = true,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final MealApi _api = widget.api ?? MealApi();

  List<Category> _categories = [];
  bool _isLoading = true;
  String? _error;

  bool _isRandomLoading = false;
  int _randomRequestId = 0;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.isActive && !widget.isActive) {
      _invalidateRandomRequest();
    }
  }

  void _invalidateRandomRequest() {
    _randomRequestId++;
    _isRandomLoading = false;
  }

  // Category loading and refreshing.
  Future<void> _loadCategories({bool refresh = false}) async {
    setState(() {
      _isLoading = !refresh;
      _error = null;
    });

    try {
      final categories = await _api.fetchCategories();

      if (!mounted) {
        return;
      }

      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _error = 'Failed to load categories.';
        _isLoading = false;
      });
    }
  }

  // Theme switching.
  Future<void> _changeTheme(bool value) async {
    final callback = widget.onThemeChanged;

    if (callback == null) {
      return;
    }

    try {
      await callback(value);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save theme preference.')),
      );
    }
  }

  // Random recipe discovery.
  Future<void> _openRandomMeal() async {
    if (!mounted ||
        !widget.isActive ||
        _isRandomLoading ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    final requestId = ++_randomRequestId;

    setState(() {
      _isRandomLoading = true;
    });

    Meal? meal;
    try {
      meal = await _api.fetchRandomMeal();
    } catch (_) {
      // A failed request leaves the meal unset.
    }

    if (!mounted || requestId != _randomRequestId) {
      return;
    }

    // Apply any tab selection that is waiting for MainScreen to rebuild.
    await WidgetsBinding.instance.endOfFrame;

    if (!mounted || requestId != _randomRequestId) {
      return;
    }

    setState(() {
      _isRandomLoading = false;
    });

    if (!widget.isActive || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    if (meal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to load a random meal.'),
          action: SnackBarAction(label: 'Retry', onPressed: _openRandomMeal),
        ),
      );
      return;
    }

    _openPage(MealDetailScreen(mealId: meal.id, api: _api));
  }

  void _openPage(Widget page) {
    if (_isRandomLoading) {
      setState(_invalidateRandomRequest);
    }

    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  void _openCategory(Category category) {
    _openPage(MealListScreen(categoryName: category.name, api: _api));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildBody());
  }

  // Application header.
  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'Chrome Plate',
        style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.8),
      ),
      actions: [
        Tooltip(
          message: 'Dark mode',
          child: Switch(
            value: widget.isDarkMode,
            onChanged: widget.onThemeChanged == null ? null : _changeTheme,
            thumbIcon: WidgetStateProperty.resolveWith<Icon?>((states) {
              if (states.contains(WidgetState.selected)) {
                return const Icon(Icons.dark_mode, size: 16);
              }

              return const Icon(Icons.light_mode, size: 16);
            }),
          ),
        ),

        IconButton(
          tooltip: 'Explore cuisines',
          icon: const Icon(Icons.public),
          onPressed: () {
            _openPage(AreaScreen(api: _api));
          },
        ),

        IconButton(
          tooltip: 'About',
          icon: const Icon(Icons.info_outline),
          onPressed: () {
            _openPage(const AboutScreen());
          },
        ),

        const SizedBox(width: AppTheme.spaceXs),
      ],
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingView();
    }

    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _loadCategories);
    }

    return RefreshIndicator(
      onRefresh: () => _loadCategories(refresh: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppTheme.spaceMd,
          12,
          AppTheme.spaceMd,
          AppTheme.spaceLg,
        ),
        children: [
          if (_categories.isEmpty)
            const SizedBox(
              height: 160,
              child: Center(child: Text('No categories found.')),
            )
          else ...[
            _buildIntroduction(),

            const SizedBox(height: 12),

            _buildRandomMealCard(),

            const SizedBox(height: AppTheme.spaceMd),

            _buildCategoryHeading(),

            const SizedBox(height: AppTheme.spaceSm),

            _buildCategoryGrid(),
          ],
        ],
      ),
    );
  }

  // Editorial introduction.
  Widget _buildIntroduction() {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('THE RECIPE COLLECTION / 01', style: textTheme.labelSmall),

        const SizedBox(height: AppTheme.spaceXs),

        Text('Find your next favorite.', style: textTheme.headlineMedium),

        const SizedBox(height: AppTheme.spaceXs),

        Text(
          'A little inspiration for your next meal.',
          style: textTheme.bodySmall,
        ),
      ],
    );
  }

  // Random meal discovery card.
  Widget _buildRandomMealCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.charcoal,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        border: Border.all(color: AppTheme.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'THE DAILY DISCOVERY',
                      style: TextStyle(
                        color: AppTheme.chrome,
                        fontSize: 10,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    SizedBox(height: AppTheme.spaceXs),

                    Text(
                      'Leave it to chance.',
                      style: TextStyle(
                        color: AppTheme.darkText,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.6,
                        height: 1.1,
                      ),
                    ),

                    SizedBox(height: AppTheme.spaceXs),

                    Text(
                      'Something delicious awaits.',
                      style: TextStyle(color: AppTheme.darkMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              _buildPlateGraphic(),
            ],
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isRandomLoading ? null : _openRandomMeal,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.chrome,
                foregroundColor: AppTheme.charcoal,
                disabledBackgroundColor: Colors.white24,
                disabledForegroundColor: Colors.white70,
                elevation: 0,
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
              ),
              child: Row(
                children: [
                  if (_isRandomLoading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  else
                    const Icon(Icons.shuffle, size: 20),

                  const SizedBox(width: AppTheme.spaceSm),

                  Expanded(
                    child: Text(
                      _isRandomLoading ? 'Discovering...' : 'Surprise me',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),

                  const Icon(Icons.arrow_outward, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Decorative chrome plate.
  Widget _buildPlateGraphic() {
    return Container(
      width: 76,
      height: 76,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.darkMuted),
      ),
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF4F4F5),
              Color(0xFF656A73),
              Color(0xFFC5C8CE),
              Color(0xFF555961),
            ],
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.darkElevated,
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.chrome, width: 0.5),
          ),
          child: const Icon(Icons.shuffle, color: AppTheme.chrome, size: 24),
        ),
      ),
    );
  }

  // Category heading and dynamic collection count.
  Widget _buildCategoryHeading() {
    final textTheme = Theme.of(context).textTheme;
    final count = _categories.length;

    return Row(
      children: [
        Expanded(child: Text('Categories', style: textTheme.titleLarge)),

        Text(
          '$count ${count == 1 ? 'collection' : 'collections'}',
          style: textTheme.bodySmall,
        ),
      ],
    );
  }

  // Responsive category grid.
  Widget _buildCategoryGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final int columns;

        if (width >= 900) {
          columns = 4;
        } else if (width >= 600) {
          columns = 3;
        } else {
          columns = 2;
        }

        return GridView.builder(
          shrinkWrap: true,
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _categories.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 144,
          ),
          itemBuilder: (context, index) {
            final category = _categories[index];

            return CategoryCard(
              category: category,
              onTap: () => _openCategory(category),
            );
          },
        );
      },
    );
  }
}
