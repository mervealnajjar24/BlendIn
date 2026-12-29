// ALT MENÜ
// Beş sekme arasında geçiş yapar: Home, Discover, Create, Messages, Profile.
// عربي: الشريط السفلي.
// The bottom navigation bar and its five tabs.
import 'package:blendin/screens/home/home_screen.dart';
import 'package:blendin/screens/messages/messages_screen.dart';
import 'package:blendin/screens/profile/profile_screen.dart';
import 'package:blendin/screens/projects/create_screen.dart';
import 'package:blendin/screens/projects/discover_screen.dart';
import 'package:blendin/theme/app_colors.dart';
import 'package:flutter/material.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedTab = 0;

  final List<Widget> pages = const [
    HomeScreen(),
    DiscoverScreen(),
    CreateScreen(),
    MessagesScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack: sekme değişince sayfanın durumu kaybolmaz.
      // عربي: الصفحات بتضل محفوظة وقت التنقل.
      body: IndexedStack(index: selectedTab, children: pages),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: lightBlue,
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() {
            selectedTab = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: 'Create',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
