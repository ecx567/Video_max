import 'package:flutter/material.dart';
import '../presentation/folder_browser/folder_browser.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/main_navigation_hub/main_navigation_hub.dart';
import '../presentation/video_editor/video_editor.dart';
import '../presentation/playlist_management/playlist_management.dart';
import '../presentation/video_player/video_player.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String folderBrowser = '/folder-browser';
  static const String splash = '/splash-screen';
  static const String mainNavigationHub = '/main-navigation-hub';
  static const String videoEditor = '/video-editor';
  static const String playlistManagement = '/playlist-management';
  static const String videoPlayer = '/video-player';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    folderBrowser: (context) => const FolderBrowser(),
    splash: (context) => const SplashScreen(),
    mainNavigationHub: (context) => const MainNavigationHub(),
    videoEditor: (context) => const VideoEditor(),
    playlistManagement: (context) => const PlaylistManagement(),
    videoPlayer: (context) => const VideoPlayer(),
    // TODO: Add your other routes here
  };
}
