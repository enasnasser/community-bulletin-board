import 'package:flutter/material.dart';

class DetailsPage extends StatelessWidget {
  final String title;
  final String category;
  final String description;
  final String date;
  final IconData icon;

  const DetailsPage({
    super.key,
    required this.title,
    required this.category,
    required this.description,
    required this.date,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Announcement Details'),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Icon(
                icon,
                size: 65,
                color: const Color(0xFF4059A8),
              ),
            ),
            const SizedBox(height: 25),
            Text(
              category,
              style: const TextStyle(
                color: Color(0xFF4059A8),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 22),
            const Divider(),
            const SizedBox(height: 15),
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 25),
            const Text(
              'Date',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: Color(0xFF4059A8),
                ),
                const SizedBox(width: 10),
                Text(date),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
