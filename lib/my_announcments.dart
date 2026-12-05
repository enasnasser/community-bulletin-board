import 'package:flutter/material.dart';
import 'announcment_data.dart';
import 'details_page.dart';
import 'edit_announcment.dart';

class MyAnnouncementsPage extends StatefulWidget {
  const MyAnnouncementsPage({super.key});

  @override
  State<MyAnnouncementsPage> createState() => _MyAnnouncementsPageState();
}

class _MyAnnouncementsPageState extends State<MyAnnouncementsPage> {
  Future<void> deleteAnnouncement(Map<String, dynamic> item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Announcement'),
        content: const Text(
          'Are you sure you want to delete this announcement?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      setState(() {
        announcements.remove(item);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Announcement deleted successfully!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final myAnnouncements =
        announcements.where((item) => item['isMine'] == true).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Announcements'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: myAnnouncements.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.campaign_outlined,
                    size: 65,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'You have not published any announcements yet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: myAnnouncements.length,
              itemBuilder: (context, index) {
                final item = myAnnouncements[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Icon(
                      item['icon'] as IconData,
                      color: Colors.teal,
                      size: 30,
                    ),
                    title: Text(item['title']),
                    subtitle: Text(
                      '${item['category']} • ${item['date']}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.teal,
                          ),
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditAnnouncementPage(
                                  announcement: item,
                                ),
                              ),
                            );

                            if (result != null && mounted) {
                              setState(() {
                                item['title'] = result['title'];
                                item['category'] = result['category'];
                                item['description'] = result['description'];
                                item['date'] = result['date'];
                              });
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            deleteAnnouncement(item);
                          },
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailsPage(
                            title: item['title'],
                            category: item['category'],
                            description: item['description'],
                            date: item['date'],
                            icon: item['icon'],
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
