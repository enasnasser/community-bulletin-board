import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'updates_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String searchQuery = '';
  String selectedCategory = '';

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
        return Icons.help_outline;
      default:
        return Icons.campaign;
    }
  }

  List<Map<String, dynamic>> filterAnnouncements(
    List<Map<String, dynamic>> announcements,
  ) {
    return announcements.where((announcement) {
      final title =
          announcement['title'].toString().toLowerCase();
      final description =
          announcement['description'].toString().toLowerCase();
      final category =
          announcement['category'].toString().toLowerCase();
      final query = searchQuery.toLowerCase();

      final matchesSearch = query.isEmpty ||
          title.contains(query) ||
          description.contains(query) ||
          category.contains(query);

      final matchesCategory = selectedCategory.isEmpty ||
          (selectedCategory == 'News' && category.contains('news')) ||
          (selectedCategory == 'Events' && category.contains('event')) ||
          (selectedCategory == 'Announcements' &&
              category.contains('announcement')) ||
          (selectedCategory == 'Lost & Found' &&
              category.contains('lost'));

      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Neighborhood Board',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF25345C),
          ),
        ),
        centerTitle: false,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(
              Icons.notifications_outlined,
              color: Color(0xFF25345C),
            ),
          ),
        ],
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

          final announcements = snapshot.data?.docs.map((doc) {
                final item = doc.data();
                final category = item['category'] ?? 'Announcement';

                return {
                  'title': item['title'] ?? '',
                  'category': category,
                  'description': item['description'] ?? '',
                  'date': formatDate(item['date']),
                  'icon': getAnnouncementIcon(category),
                };
              }).toList() ??
              [];

          final filteredAnnouncements =
              filterAnnouncements(announcements);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome to your community!',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF25345C),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Stay connected with what is happening around you.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 22),
                TextField(
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search announcements...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Categories',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF25345C),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    CategoryItem(
                      icon: Icons.newspaper,
                      name: 'News',
                      isSelected: selectedCategory == 'News',
                      onTap: () {
                        setState(() {
                          selectedCategory =
                              selectedCategory == 'News' ? '' : 'News';
                        });
                      },
                    ),
                    CategoryItem(
                      icon: Icons.event,
                      name: 'Events',
                      isSelected: selectedCategory == 'Events',
                      onTap: () {
                        setState(() {
                          selectedCategory =
                              selectedCategory == 'Events' ? '' : 'Events';
                        });
                      },
                    ),
                    CategoryItem(
                      icon: Icons.campaign,
                      name: 'Announcements',
                      isSelected: selectedCategory == 'Announcements',
                      onTap: () {
                        setState(() {
                          selectedCategory =
                              selectedCategory == 'Announcements'
                                  ? ''
                                  : 'Announcements';
                        });
                      },
                    ),
                    CategoryItem(
                      icon: Icons.help_outline,
                      name: 'Lost & Found',
                      isSelected: selectedCategory == 'Lost & Found',
                      onTap: () {
                        setState(() {
                          selectedCategory =
                              selectedCategory == 'Lost & Found'
                                  ? ''
                                  : 'Lost & Found';
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const Text(
                  'Latest Updates',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF25345C),
                  ),
                ),
                const SizedBox(height: 15),
                if (filteredAnnouncements.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('No announcements found'),
                    ),
                  ),
                ...filteredAnnouncements.map((announcement) {
                  return AnnouncementCard(
                    icon: announcement['icon'] as IconData,
                    category: announcement['category'],
                    title: announcement['title'],
                    description: announcement['description'],
                    date: announcement['date'],
                  );
                }),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: const Color(0xFF4059A8),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const UpdatesPage(),
              ),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProfilePage(),
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.campaign_outlined),
            label: 'Updates',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class CategoryItem extends StatelessWidget {
  final IconData icon;
  final String name;
  final VoidCallback? onTap;
  final bool isSelected;

  const CategoryItem({
    super.key,
    required this.icon,
    required this.name,
    this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Chip(
        avatar: Icon(
          icon,
          size: 18,
          color: const Color(0xFF4059A8),
        ),
        label: Text(name),
        backgroundColor:
            isSelected ? const Color(0xFFDCE4FA) : Colors.white,
        side: BorderSide.none,
        padding: const EdgeInsets.all(7),
      ),
    );
  }
}

class AnnouncementCard extends StatelessWidget {
  final IconData icon;
  final String category;
  final String title;
  final String description;
  final String date;

  const AnnouncementCard({
    super.key,
    required this.icon,
    required this.category,
    required this.title,
    required this.description,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: const Color(0xFF4059A8),
                ),
                const SizedBox(width: 8),
                Text(
                  category,
                  style: const TextStyle(
                    color: Color(0xFF4059A8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              description,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              date,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}