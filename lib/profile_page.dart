import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'edit_profile.dart';
import 'my_announcments.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late String name;
  late String email;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;

    name = user?.displayName ?? 'Community Member';
    email = user?.email ?? '';
  }

 Future<void> editProfile() async {
   final result = await Navigator.push(
     context,
     MaterialPageRoute(
       builder: (context) => EditProfilePage(
         currentName: name,
         currentEmail: email,
       ),
     ),
   );

   if (result == null || !mounted) return;

   try {
     final user = FirebaseAuth.instance.currentUser;

     if (user == null) return;

     final newName = result['name'].toString().trim();
     final newEmail = result['email'].toString().trim();

     bool emailChanged = newEmail != email;

     // Update display name in Firebase
     if (newName != name) {
       await user.updateDisplayName(newName);
     }

     // Send verification email if the email address changed
     if (emailChanged) {
       await user.verifyBeforeUpdateEmail(newEmail);
     }

     await user.reload();

     final updatedUser = FirebaseAuth.instance.currentUser;

     if (!mounted) return;

     setState(() {
       name = updatedUser?.displayName ?? newName;
       email = updatedUser?.email ?? email;
     });

     ScaffoldMessenger.of(context).showSnackBar(
       SnackBar(
         content: Text(
           emailChanged
               ? 'Name updated. Please verify your new email address.'
               : 'Profile updated successfully!',
         ),
       ),
     );
   } catch (e) {
     if (!mounted) return;

     ScaffoldMessenger.of(context).showSnackBar(
       SnackBar(content: Text('Update failed: $e')),
     );
   }
 }

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginPage(),
        ),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.teal,
              child: Icon(Icons.person, size: 55, color: Colors.white),
            ),
            const SizedBox(height: 15),
            Text(
              name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              email,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),
            ProfileOption(
              icon: Icons.campaign,
              title: 'My Announcements',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyAnnouncementsPage(),
                  ),
                );
              },
            ),
            ProfileOption(
              icon: Icons.edit,
              title: 'Edit Profile',
              onTap: editProfile,
            ),
            ProfileOption(
              icon: Icons.info_outline,
              title: 'About the App',
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'Community Bulletin Board',
                  applicationVersion: '1.0.0',
                  applicationLegalese: 'A community sharing app',
                );
              },
            ),
            ProfileOption(
              icon: Icons.logout,
              title: 'Log Out',
              onTap: logout,
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ProfileOption({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: Colors.teal),
        title: Text(title),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }
}