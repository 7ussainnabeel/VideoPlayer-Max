import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../constants/styles.dart';
import '../models/media_item.dart';
import '../providers/media_library_manager.dart';
import '../providers/playback_manager.dart';
import 'player_screen.dart';
import 'settings_screen.dart';
import '../widgets/video_preview_widget.dart';
import '../widgets/native_app_bar.dart';

class VideosScreen extends StatefulWidget {
  const VideosScreen({super.key});

  @override
  State<VideosScreen> createState() => _VideosScreenState();
}

class _VideosScreenState extends State<VideosScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToPlayer() {
    final playbackManager = Provider.of<PlaybackManager>(context, listen: false);
    if (playbackManager.currentItem != null) {
      Navigator.push(
        context,
        CupertinoPageRoute(
          builder: (context) => const PlayerScreen(),
        ),
      );
    } else {
      _showSnackbar("No media currently playing", isError: true);
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    if (duration.inHours > 0) {
      return "${duration.inHours}:$twoDigitMinutes:$twoDigitSeconds";
    }
    return "${duration.inMinutes}:$twoDigitSeconds";
  }

  void _showSnackbar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        backgroundColor: isError ? Colors.redAccent.withValues(alpha: 0.9) : Colors.green.withValues(alpha: 0.9),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(bottom: 90, left: 20, right: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Action Menu Bottom Sheet
  void _showVideoActionsMenu(BuildContext context, MediaItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppStyles.getCardColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle indicator
                const SizedBox(height: 8),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppStyles.getDividerColor(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                
                // Header (title of the video)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    children: [
                      Icon(
                        item.isVideo ? Icons.movie_creation_outlined : Icons.music_note_outlined,
                        color: AppStyles.primaryRed,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppStyles.getTextColor(context),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 0.5, color: AppStyles.getDividerColor(context)),
                
                // Actions List
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    physics: const ClampingScrollPhysics(),
                    children: [
                      _buildActionItem(
                        context,
                        icon: Icons.share_outlined,
                        title: 'Share Video',
                        onTap: () {
                          Navigator.pop(context);
                          _shareMedia(item);
                        },
                      ),
                      _buildActionItem(
                        context,
                        icon: Icons.save_alt_outlined,
                        title: 'Save to Gallery',
                        onTap: () {
                          Navigator.pop(context);
                          _saveToGallery(item);
                        },
                      ),
                      _buildActionItem(
                        context,
                        icon: Icons.music_note_outlined,
                        title: 'Convert to MP3',
                        onTap: () {
                          Navigator.pop(context);
                          _convertToMp3(item);
                        },
                      ),
                      _buildActionItem(
                        context,
                        icon: Icons.launch_outlined,
                        title: 'Export / Open In',
                        onTap: () {
                          Navigator.pop(context);
                          _shareMedia(item); 
                        },
                      ),
                      _buildActionItem(
                        context,
                        icon: Icons.edit_outlined,
                        title: 'Rename',
                        onTap: () {
                          Navigator.pop(context);
                          _renameMedia(item);
                        },
                      ),
                      _buildActionItem(
                        context,
                        icon: Icons.playlist_add,
                        title: 'Add to Playlist',
                        onTap: () {
                          Navigator.pop(context);
                          _addToPlaylist(item);
                        },
                      ),
                      _buildActionItem(
                        context,
                        icon: Icons.info_outline,
                        title: 'File Information',
                        onTap: () {
                          Navigator.pop(context);
                          _showMediaInfo(context, item);
                        },
                      ),
                      _buildActionItem(
                        context,
                        icon: Icons.delete_outline,
                        title: 'Delete',
                        textColor: Colors.redAccent,
                        iconColor: Colors.redAccent,
                        onTap: () {
                          Navigator.pop(context);
                          _confirmDelete(item);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
        );
      },
    );
  }

  Widget _buildActionItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    final finalTextColor = textColor ?? AppStyles.getTextColor(context);
    final finalIconColor = iconColor ?? AppStyles.getIconColor(context);

    return ListTile(
      leading: Icon(icon, color: finalIconColor, size: 22),
      title: Text(
        title,
        style: TextStyle(color: finalTextColor, fontSize: 15, fontWeight: FontWeight.w500),
      ),
      onTap: onTap,
    );
  }

  Future<void> _shareMedia(MediaItem item) async {
    try {
      final file = File(item.path);
      if (!await file.exists()) {
        _showSnackbar('File not found on disk', isError: true);
        return;
      }

      // Get temporary directory to copy file into
      final tempDir = await getTemporaryDirectory();

      // Clean the title from invalid OS file characters
      var cleanTitle = item.title.replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');

      // Make sure the title ends with the correct extension
      final extension = item.path.contains('.')
          ? item.path.substring(item.path.lastIndexOf('.'))
          : (item.type == MediaType.video ? '.mp4' : '.mp3');

      if (!cleanTitle.toLowerCase().endsWith(extension.toLowerCase())) {
        cleanTitle = '$cleanTitle$extension';
      }

      final tempFilePath = '${tempDir.path}/$cleanTitle';

      // Perform the file copy
      await file.copy(tempFilePath);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(tempFilePath)],
          text: item.title,
        ),
      );
    } catch (e) {
      _showSnackbar('Error sharing file: $e', isError: true);
    }
  }

  Future<void> _saveToGallery(MediaItem item) async {
    _showSnackbar('Saving video to gallery...');
    try {
      if (item.isVideo) {
        await Gal.putVideo(item.path);
        _showSnackbar('Video saved to photos gallery!');
      } else {
        _showSnackbar('Saving audio files to Gallery is not supported.', isError: true);
      }
    } catch (e) {
      _showSnackbar('Failed to save: $e', isError: true);
    }
  }

  Future<void> _convertToMp3(MediaItem item) async {
    _showSnackbar('Converting to Audio item...');
    try {
      final lib = Provider.of<MediaLibraryManager>(context, listen: false);
      final file = File(item.path);
      if (!await file.exists()) {
        _showSnackbar('Original file not found on disk.', isError: true);
        return;
      }

      final nameWithoutExt = item.title.contains('.') 
          ? item.title.substring(0, item.title.lastIndexOf('.'))
          : item.title;
      
      final newName = '[Audio] $nameWithoutExt.mp3';
      
      final appDir = await getApplicationDocumentsDirectory();
      final newFileName = '${const Uuid().v4()}.mp3';
      final savedFile = File('${appDir.path}/$newFileName');
      
      await file.copy(savedFile.path);

      final newItem = await lib.addMediaItem(
        sourcePath: savedFile.path,
        originalName: newName,
        type: MediaType.audio,
      );

      if (await savedFile.exists() && newItem != null) {
        await savedFile.delete();
      }

      if (newItem != null) {
        _showSnackbar('Successfully converted to Audio item!');
      } else {
        _showSnackbar('Failed to register audio item.', isError: true);
      }
    } catch (e) {
      _showSnackbar('Error converting file: $e', isError: true);
    }
  }

  void _renameMedia(MediaItem item) {
    final controller = TextEditingController(text: item.title);
    showCupertinoDialog(
      context: context,
      builder: (context) {
        return CupertinoAlertDialog(
          title: const Text('Rename File'),
          content: Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: CupertinoTextField(
              controller: controller,
              placeholder: 'Enter new name',
              style: const TextStyle(color: Colors.black),
            ),
          ),
          actions: [
            CupertinoDialogAction(
              child: const Text('Cancel'),
              onPressed: () => Navigator.pop(context),
            ),
            CupertinoDialogAction(
              child: const Text('Save'),
              onPressed: () async {
                final newName = controller.text.trim();
                if (newName.isNotEmpty) {
                  Navigator.pop(context);
                  await Provider.of<MediaLibraryManager>(context, listen: false)
                      .renameMediaItem(item.id, newName);
                  _showSnackbar('File renamed successfully.');
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _addToPlaylist(MediaItem item) {
    final libraryManager = Provider.of<MediaLibraryManager>(context, listen: false);
    if (libraryManager.playlists.isEmpty) {
      _showSnackbar('No playlists available. Create one first.', isError: true);
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppStyles.getCardColor(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Select Playlist',
                    style: TextStyle(
                      color: AppStyles.getTextColor(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Divider(height: 0.5, color: AppStyles.getDividerColor(context)),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: libraryManager.playlists.length,
                    itemBuilder: (context, index) {
                      final playlist = libraryManager.playlists[index];
                      return ListTile(
                        leading: Icon(Icons.playlist_add, color: AppStyles.getIconColor(context)),
                        title: Text(playlist.name, style: TextStyle(color: AppStyles.getTextColor(context))),
                        onTap: () {
                          Navigator.pop(context);
                          libraryManager.addMediaToPlaylist(playlist.id, item);
                          _showSnackbar('Added to: ${playlist.name}');
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
        );
      },
    );
  }

  void _confirmDelete(MediaItem item) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete File'),
        content: Text('Are you sure you want to permanently delete "${item.title}"?'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Delete'),
            onPressed: () {
              Navigator.pop(context);
              Provider.of<MediaLibraryManager>(context, listen: false).deleteMediaItem(item.id);
              _showSnackbar('File deleted.');
            },
          ),
        ],
      ),
    );
  }

  void _showMediaInfo(BuildContext context, MediaItem item) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(item.title),
        content: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Type: ${item.type == MediaType.video ? 'Video' : 'Audio (MP3)'}"),
              const SizedBox(height: 4),
              Text("Duration: ${_formatDuration(item.duration)}"),
              const SizedBox(height: 4),
              Text("Added: ${item.addedDate.toString().substring(0, 10)}"),
              const SizedBox(height: 4),
              Text("Path: ${item.path}", style: const TextStyle(fontSize: 10)),
            ],
          ),
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text("Close"),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final libraryManager = Provider.of<MediaLibraryManager>(context);
    final playbackManager = Provider.of<PlaybackManager>(context);

    // Filter list by search query
    final filteredItems = libraryManager.mediaItems.where((item) {
      return item.title.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    final isIOS = AppStyles.isIOS(context);

    return Scaffold(
      backgroundColor: AppStyles.getScaffoldBackground(context),
      appBar: NativeAppBar(
        title: 'Library',
        automaticallyImplyLeading: false,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            Navigator.push(
              context,
              CupertinoPageRoute(
                builder: (context) => const SettingsScreen(),
              ),
            );
          },
          child: Icon(
            isIOS ? CupertinoIcons.gear : Icons.settings_outlined,
            color: AppStyles.primaryRed,
            size: 24,
          ),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _navigateToPlayer,
          child: const Text(
            'Playing',
            style: TextStyle(
              fontSize: 16,
              color: AppStyles.primaryRed,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Native Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: isIOS
                ? CupertinoSearchTextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    placeholder: 'Search library',
                  )
                : TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: TextStyle(
                      color: AppStyles.getTextColor(context),
                      fontSize: 15,
                    ),
                    decoration: InputDecoration(
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppStyles.getSubtextColor(context),
                      ),
                      hintText: 'Search library',
                      hintStyle: TextStyle(
                        color: AppStyles.getSubtextColor(context),
                        fontSize: 15,
                      ),
                      filled: true,
                      fillColor: AppStyles.getSecondaryFillColor(context),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
          ),

          // Native Shuffle Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: Material(
              color: AppStyles.getCardColor(context),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  playbackManager.toggleShuffle();
                  _showSnackbar(
                    playbackManager.isShuffle
                        ? "Shuffle Enabled"
                        : "Shuffle Disabled",
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 11,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isIOS ? CupertinoIcons.shuffle : Icons.shuffle,
                            color: playbackManager.isShuffle
                                ? AppStyles.primaryRed
                                : AppStyles.getSubtextColor(context),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Shuffle Playback',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: AppStyles.getTextColor(context),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        playbackManager.isShuffle ? 'On' : 'Off',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: playbackManager.isShuffle
                              ? AppStyles.primaryRed
                              : AppStyles.getSubtextColor(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Native Media List
          Expanded(
              child: libraryManager.isLoading
                  ? const Center(child: CircularProgressIndicator.adaptive())
                  : RefreshIndicator.adaptive(
                      onRefresh: () async {
                        await libraryManager.syncItunesFiles();
                      },
                      color: AppStyles.primaryRed,
                      child: filteredItems.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(
                                  height: MediaQuery.of(context).size.height * 0.5,
                                  child: Center(
                                    child: Text(
                                      _searchQuery.isEmpty 
                                          ? 'No media imported yet.\nGo to the Imports tab to add videos or audio!\n\n(Or drag down to scan iTunes files)' 
                                          : 'No matching items found',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: AppStyles.getSubtextColor(context), fontSize: 15),
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(top: 8, bottom: 24),
                              itemCount: filteredItems.length,
                              itemBuilder: (context, index) {
                                final item = filteredItems[index];
                                final isCurrentPlaying = playbackManager.currentItem?.id == item.id;

                                return Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppStyles.getCardColor(context),
                                    borderRadius: BorderRadius.circular(12),
                                    border: isCurrentPlaying
                                        ? Border.all(
                                            color: AppStyles.primaryRed.withValues(alpha: 0.6),
                                            width: 1.0,
                                          )
                                        : null,
                                  ),
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    children: [
                                      // Thumbnail
                                      Container(
                                        width: 70,
                                        height: 70,
                                        decoration: BoxDecoration(
                                          color: Colors.black45,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: item.isVideo
                                              ? VideoPreviewWidget(videoPath: item.path)
                                              : (item.thumbnailPath != null
                                                  ? Image.file(
                                                      File(item.thumbnailPath!),
                                                      fit: BoxFit.cover,
                                                    )
                                                  : _buildThumbnailPlaceholder(item)),
                                        ),
                                      ),
                                      
                                      // Text Details
                                      Expanded(
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.translucent,
                                          onTap: () {
                                            playbackManager.setPlaylist(filteredItems, index);
                                            Navigator.push(
                                              context,
                                              CupertinoPageRoute(
                                                builder: (context) => const PlayerScreen(),
                                              ),
                                            );
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.title,
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: AppStyles.getTextColor(context),
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                Row(
                                                  children: [
                                                    Icon(
                                                      item.isVideo ? Icons.movie_outlined : Icons.audiotrack_outlined,
                                                      size: 14,
                                                      color: AppStyles.getSubtextColor(context),
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      _formatDuration(item.duration),
                                                      style: TextStyle(
                                                        color: AppStyles.getSubtextColor(context),
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),

                                      // Playing dot
                                      if (isCurrentPlaying)
                                        Container(
                                          width: 8,
                                          height: 8,
                                          margin: const EdgeInsets.only(right: 8),
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppStyles.primaryRed,
                                          ),
                                        ),

                                      // More actions info button
                                      IconButton(
                                        icon: Icon(
                                          Icons.more_vert,
                                          color: AppStyles.getIconColor(context),
                                          size: 22,
                                        ),
                                        onPressed: () => _showVideoActionsMenu(context, item),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnailPlaceholder(MediaItem item) {
    final isVideo = item.isVideo;
    final gradient = isVideo
        ? const LinearGradient(
            colors: [Color(0xFF1E293B), Color(0xFF334155)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [Color(0xFFFF5252), Color(0xFFFF7E5F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
      ),
      child: Center(
        child: Icon(
          isVideo ? CupertinoIcons.video_camera_solid : CupertinoIcons.music_note_2,
          color: Colors.white.withValues(alpha: 0.8),
          size: 28,
        ),
      ),
    );
  }
}
