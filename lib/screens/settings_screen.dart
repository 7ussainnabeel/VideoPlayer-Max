import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../constants/styles.dart';
import '../providers/media_library_manager.dart';
import '../widgets/native_app_bar.dart';
import 'pin_lock_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final libraryManager = Provider.of<MediaLibraryManager>(context);
    final themeMode = libraryManager.themeMode;
    final isPinSet = libraryManager.appLockPin != null && libraryManager.appLockPin!.isNotEmpty;

    final isIOS = AppStyles.isIOS(context);

    return Scaffold(
      backgroundColor: AppStyles.getScaffoldBackground(context),
      appBar: const NativeAppBar(title: 'Settings'),
      body: ListView(
        padding: const EdgeInsets.only(top: 16, bottom: 40, left: 16, right: 16),
        children: [
          // --- APPEARANCE SECTION ---
          _buildSectionHeader(context, "Appearance"),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppStyles.getCardColor(context),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Theme",
                  style: TextStyle(
                    fontSize: 15,
                    color: AppStyles.getTextColor(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                if (isIOS)
                  CupertinoSlidingSegmentedControl<ThemeMode>(
                    groupValue: themeMode,
                    onValueChanged: (ThemeMode? mode) {
                      if (mode != null) {
                        libraryManager.setThemeMode(mode);
                      }
                    },
                    children: const {
                      ThemeMode.system: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('System', style: TextStyle(fontSize: 14)),
                      ),
                      ThemeMode.light: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('Light', style: TextStyle(fontSize: 14)),
                      ),
                      ThemeMode.dark: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('Dark', style: TextStyle(fontSize: 14)),
                      ),
                    },
                  )
                else
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(value: ThemeMode.system, label: Text('System')),
                      ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                      ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (Set<ThemeMode> selection) {
                      libraryManager.setThemeMode(selection.first);
                    },
                  ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // --- SECURITY SECTION ---
          _buildSectionHeader(context, "Security & Privacy"),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppStyles.getCardColor(context),
              borderRadius: BorderRadius.circular(12),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                        // Toggle Switch for Passcode Lock
                        ListTile(
                          leading: Icon(
                            isPinSet ? Icons.lock : Icons.lock_open,
                            color: AppStyles.getIconColor(context),
                          ),
                          title: Text(
                            "Passcode Lock",
                            style: TextStyle(
                              color: AppStyles.getTextColor(context),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          trailing: Switch.adaptive(
                            value: isPinSet,
                            activeTrackColor: AppStyles.primaryRed,
                            onChanged: (val) {
                              if (val) {
                                // Transition to setup PIN mode
                                Navigator.push(
                                  context,
                                  CupertinoPageRoute(
                                    builder: (context) => PinLockScreen(
                                      forceSetupMode: true,
                                      onUnlocked: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Passcode Lock Enabled'),
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                );
                              } else {
                                // Verify current PIN to disable
                                Navigator.push(
                                  context,
                                  CupertinoPageRoute(
                                    builder: (context) => PinLockScreen(
                                      onUnlocked: () async {
                                        await libraryManager.disableAppLock();
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Passcode Lock Disabled'),
                                              behavior: SnackBarBehavior.floating,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        ),

                        // If PIN is enabled, display extra controls
                        if (isPinSet) ...[
                          Divider(
                            height: 0.5,
                            thickness: 0.5,
                            indent: 56,
                            color: AppStyles.getDividerColor(context),
                          ),
                          ListTile(
                            leading: Icon(
                              Icons.pin,
                              color: AppStyles.getIconColor(context),
                            ),
                            title: Text(
                              "Change Passcode",
                              style: TextStyle(
                                color: AppStyles.getTextColor(context),
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            trailing: Icon(
                              CupertinoIcons.chevron_forward,
                              color: AppStyles.getChevronColor(context),
                              size: 16,
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (context) => PinLockScreen(
                                    forceSetupMode: true,
                                    onUnlocked: () {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Passcode Changed Successfully'),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                          Divider(
                            height: 0.5,
                            thickness: 0.5,
                            indent: 56,
                            color: AppStyles.getDividerColor(context),
                          ),
                          ListTile(
                            leading: const Icon(
                              Icons.security,
                              color: AppStyles.primaryRed,
                            ),
                            title: const Text(
                              "Lock App Now",
                              style: TextStyle(
                                color: AppStyles.primaryRed,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            trailing: Icon(
                              CupertinoIcons.chevron_forward,
                              color: AppStyles.getChevronColor(context),
                              size: 16,
                            ),
                            onTap: () {
                              Navigator.pop(context); // Pop settings
                              libraryManager.lockApp(); // Secure app
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: AppStyles.getSubtextColor(context),
          ),
        ),
      ),
    );
  }
}
