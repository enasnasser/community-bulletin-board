import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'details_page.dart';
import 'add_announcment_page.dart';

class UpdatesPage extends StatefulWidget {
  const UpdatesPage({super.key});

  @override
  State<UpdatesPage> createState() => _UpdatesPageState();
}

class _UpdatesPageState extends State<UpdatesPage> {
  Future<void> addNewAnnouncement() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddAnnouncementPage(),
      ),
    );

    if (!mounted) return;

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Announcement published successfully!'),
        ),
      );
    }
  }

  String formatDate(dynamic date) {
    if (date is Timestamp) {
      final value = date.toDate();
      return '${value.day}/${value.month}/${value.year}';
    }
    return date?.toString() ?? '';
  }

  IconData getAnnouncementIcon(String category) {
    switch (category) {
      case 'Events':
        return Icons.event;
      case 'News':
        return Icons.newspaper;
      case 'Lost & Found':
        return Icons.search;
      default:
        return Icons.campaign;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Updates'),
        backgroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('announcements')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Unable to load announcements'),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          if (documents.isEmpty) {
            return const Center(
              child: Text('No announcements yet'),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const Text(
                'All Announcements',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF25345C),
                ),
              ),
              const SizedBox(height: 18),

              ...documents.map((document) {
                final item = document.data();
                final category = item['category'] ?? 'Announcement';
                final icon = getAnnouncementIcon(category);

                final title = item['title'] ?? '';
                final description = item['description'] ?? '';
                final date = formatDate(item['date']);

                return Card(
                  margin: const EdgeInsets.only(bottom: 15),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: Icon(
                      icon,
                      color: const Color(0xFF4059A8),
                      size: 30,
                    ),
                    title: Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '$category\n$description\n$date',
                      ),
                    ),
                    isThreeLine: true,
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailsPage(
                            title: title,
                            category: category,
                            description: description,
                            date: date,
                            icon: icon,
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addNewAnnouncement,
        backgroundColor: const Color(0xFF4059A8),
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),
    );
  }
}