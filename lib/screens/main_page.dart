import 'package:flutter/material.dart';
import '../services/theme_service.dart';
import 'about_tab.dart';
import 'home_tab.dart';
import 'stories_tab.dart';
import 'professions_tab.dart';
import 'vote_tab.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  // ❗ DO NOT use 'const' here because these are not const widgets
  final List<Widget> _tabs = [
    HomeTab(),
    StoriesTab(),
    ProfessionsTab(),
    VoteTab(),
    AboutTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _tabs[_selectedIndex],

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: ListenableBuilder(
          listenable: ThemeService(),
          builder: (context, child) {
            final themeService = ThemeService();
            return BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: (index) {
                setState(() => _selectedIndex = index);
              },
              type: BottomNavigationBarType.fixed,
              backgroundColor: themeService.cardColor,
              selectedItemColor: Colors.purple,
              unselectedItemColor: Colors.grey.withOpacity(0.6),
              selectedLabelStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 11,
              ),
              elevation: 0,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: "Home",
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.book),
                  label: "Stories",
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.work),
                  label: "Professions",
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.how_to_vote),
                  label: "Vote",
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.info),
                  label: "About",
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
