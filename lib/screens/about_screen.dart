import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String studentName = 'Bayarsaikhan Tsenguun';
  static const String studentId = '2025591047';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBrandCard(),

            const SizedBox(height: 28),

            _sectionTitle('01 / THE DEVELOPER'),

            const SizedBox(height: 16),

            _buildDeveloperProfile(),

            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),

            _sectionTitle('02 / THE PROJECT'),

            const SizedBox(height: 12),

            const Text(
              'A recipe discovery application built to '
              'explore the world of food through a simple '
              'mobile experience.',
              style: TextStyle(fontSize: 15, height: 1.5),
            ),

            const SizedBox(height: 20),

            _infoRow(
              Icons.school_outlined,
              'University',
              'Kyungsung University',
            ),

            _infoRow(Icons.menu_book_outlined, 'Course', 'Mobile App Design'),

            _infoRow(Icons.code, 'Built with', 'Flutter & Dart'),

            _infoRow(Icons.storage_outlined, 'Recipe data', 'TheMealDB API'),

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),

            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('BUSAN, SOUTH KOREA', style: TextStyle(fontSize: 10)),
                Text('EST. 2026', style: TextStyle(fontSize: 10)),
              ],
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF202226),
        borderRadius: BorderRadius.circular(16),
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
                    color: Color(0xFFBFC3CA),
                    fontSize: 10,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Icon(Icons.restaurant_menu, color: Color(0xFFBFC3CA), size: 28),
            ],
          ),

          const SizedBox(height: 24),

          const Text(
            'Chrome\nPlate.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 38,
              height: 1.05,
              fontWeight: FontWeight.bold,
              letterSpacing: -1.5,
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Discover. Cook. Enjoy.',
            style: TextStyle(color: Color(0xFFBFC3CA), fontSize: 14),
          ),

          const SizedBox(height: 16),

          const Divider(color: Colors.white24),

          const SizedBox(height: 8),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'RECIPE EXPLORER',
                style: TextStyle(
                  color: Color(0xFFBFC3CA),
                  fontSize: 10,
                  letterSpacing: 1,
                ),
              ),
              Text(
                'V1.0',
                style: TextStyle(color: Color(0xFFBFC3CA), fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeveloperProfile() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            'assets/images/profile.jpg',
            width: 100,
            height: 120,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                width: 100,
                height: 120,
                color: Colors.grey.shade300,
                child: const Icon(
                  Icons.person_outline,
                  size: 48,
                  color: Colors.grey,
                ),
              );
            },
          ),
        ),

        const SizedBox(width: 16),

        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                studentName,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 4),

              Text('Student developer', style: TextStyle(fontSize: 14)),

              SizedBox(height: 10),

              Text('Student ID: $studentId', style: TextStyle(fontSize: 13)),

              SizedBox(height: 4),

              Text('Global IT Engineering', style: TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 24),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12)),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
