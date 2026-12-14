import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String studentName = 'Bayarsaikhan Tsenguun';
  static const String studentId = '2025591047';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBrandCard(context),

                  const SizedBox(height: AppTheme.spaceXl),

                  _sectionLabel(context, '01 / THE DEVELOPER'),

                  const SizedBox(height: 12),

                  _buildDeveloperProfile(context),

                  const SizedBox(height: AppTheme.spaceXl),

                  _sectionLabel(context, '02 / THE PROJECT'),

                  const SizedBox(height: AppTheme.spaceSm),

                  Text(
                    'Good food. Made simple.',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),

                  const SizedBox(height: AppTheme.spaceSm),

                  Text(
                    'A recipe discovery application built '
                    'to make exploring and preparing meals '
                    'a little easier.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),

                  const SizedBox(height: AppTheme.spaceLg),

                  _buildProjectInfo(context),

                  const SizedBox(height: AppTheme.spaceLg),

                  const Divider(),

                  _buildFooter(context),

                  const SizedBox(height: AppTheme.spaceMd),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrandCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.charcoal,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        border: Border.all(color: AppTheme.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'INDEPENDENT STUDENT PROJECT',
                  style: TextStyle(
                    color: AppTheme.chrome,
                    fontSize: 10,
                    letterSpacing: 1,
                  ),
                ),
              ),

              SizedBox(width: 8),

              Text(
                '2026',
                style: TextStyle(color: AppTheme.chrome, fontSize: 11),
              ),
            ],
          ),

          const SizedBox(height: AppTheme.spaceLg),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chrome\nPlate.',
                      style: textTheme.displaySmall?.copyWith(
                        color: AppTheme.darkText,
                        height: 1.05,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Discover. Cook. Enjoy.',
                      style: TextStyle(color: AppTheme.darkMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              _buildBrandGraphic(),
            ],
          ),

          const SizedBox(height: AppTheme.spaceLg),

          const Divider(color: Colors.white24),

          const SizedBox(height: AppTheme.spaceSm),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'RECIPE EXPLORER',
                style: TextStyle(
                  color: AppTheme.darkMuted,
                  fontSize: 10,
                  letterSpacing: 1,
                ),
              ),

              Text(
                'V1.0',
                style: TextStyle(color: AppTheme.chrome, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBrandGraphic() {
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
            shape: BoxShape.circle,
            color: AppTheme.darkElevated,
            border: Border.all(color: AppTheme.chrome, width: 0.5),
          ),
          child: const Icon(
            Icons.restaurant_menu,
            size: 26,
            color: AppTheme.chrome,
          ),
        ),
      ),
    );
  }

  Widget _buildDeveloperProfile(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildProfileImage(context),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(studentName, style: theme.textTheme.titleLarge),

                  const SizedBox(height: 4),

                  Text('STUDENT DEVELOPER', style: theme.textTheme.labelSmall),

                  const Divider(),

                  Text(
                    'Student ID: $studentId',
                    style: theme.textTheme.bodyMedium,
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'Global IT Engineering',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImage(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      child: SizedBox(
        width: 92,
        height: 120,
        child: ColoredBox(
          color: colors.surfaceContainerHighest,
          child: Image.asset(
            'assets/images/profile.jpg',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                Icons.person_outline,
                size: 44,
                color: colors.onSurfaceVariant,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildProjectInfo(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spaceMd),
        child: Column(
          children: [
            _infoRow(
              context,
              Icons.school_outlined,
              'University',
              'Kyungsung University',
            ),

            const Divider(),

            _infoRow(
              context,
              Icons.menu_book_outlined,
              'Course',
              'Mobile App Programming',
            ),

            const Divider(),

            _infoRow(context, Icons.code, 'Built with', 'Flutter & Dart'),

            const Divider(),

            _infoRow(
              context,
              Icons.storage_outlined,
              'Recipe data',
              'TheMealDB API',
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String label) {
    return Text(label, style: Theme.of(context).textTheme.labelSmall);
  }

  Widget _infoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 24, color: theme.colorScheme.onSurfaceVariant),

        const SizedBox(width: 16),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodySmall),

              const SizedBox(height: 2),

              Text(value, style: theme.textTheme.titleMedium),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall;

    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        runSpacing: 8,
        children: [
          Text('BUSAN, SOUTH KOREA', style: style),

          Text('EST. 2026', style: style),
        ],
      ),
    );
  }
}
