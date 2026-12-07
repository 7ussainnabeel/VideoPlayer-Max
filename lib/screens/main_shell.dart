import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import '../constants/styles.dart';
import 'imports_screen.dart';
import 'videos_screen.dart';
import 'playlists_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 1; // Default to Videos tab (middle)

  final List<Widget> _screens = const [
    ImportsScreen(),
    VideosScreen(),
    PlaylistsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isIOS = AppStyles.isIOS(context);

    return Scaffold(
      backgroundColor: AppStyles.getScaffoldBackground(context),
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: isIOS
          ? CupertinoTabBar(
              currentIndex: _currentIndex,
              activeColor: AppStyles.primaryRed,
              inactiveColor: AppStyles.getSubtextColor(context),
              backgroundColor: AppStyles.getNavBarColor(context),
              onTap: (index) => setState(() => _currentIndex = index),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(CupertinoIcons.cloud_download),
                  activeIcon: Icon(CupertinoIcons.cloud_download_fill),
                  label: 'Imports',
                ),
                BottomNavigationBarItem(
                  icon: Icon(CupertinoIcons.play_rectangle),
                  activeIcon: Icon(CupertinoIcons.play_rectangle_fill),
                  label: 'Library',
                ),
                BottomNavigationBarItem(
                  icon: Icon(CupertinoIcons.music_note_list),
                  activeIcon: Icon(CupertinoIcons.music_note_list),
                  label: 'Playlists',
                ),
              ],
            )
          : NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) =>
                  setState(() => _currentIndex = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.cloud_download_outlined),
                  selectedIcon: Icon(Icons.cloud_download),
                  label: 'Imports',
                ),
                NavigationDestination(
                  icon: Icon(Icons.video_library_outlined),
                  selectedIcon: Icon(Icons.video_library),
                  label: 'Library',
                ),
                NavigationDestination(
                  icon: Icon(Icons.playlist_play_outlined),
                  selectedIcon: Icon(Icons.playlist_play),
                  label: 'Playlists',
                ),
              ],
            ),
    );
  }
}
