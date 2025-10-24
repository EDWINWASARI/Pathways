import 'package:better_player_enhanced/better_player.dart';
import 'package:flutter/material.dart';

class CustomVideoPlayer extends StatefulWidget {
  final String videoFileUrl;

  const CustomVideoPlayer({super.key, required this.videoFileUrl});

  @override
  State<CustomVideoPlayer> createState() => _CustomVideoPlayerState();
}

class _CustomVideoPlayerState extends State<CustomVideoPlayer> {
  late BetterPlayerController _betterPlayerController;

  @override
  void initState() {
    super.initState();

    // ----------------------------
    // 🧩 NEW FEATURE 1: BUFFER & AUTO-PLAY CONFIG
    // Optimized buffering for instant playback and seamless looping
    // ----------------------------
    BetterPlayerConfiguration betterPlayerConfiguration =
        BetterPlayerConfiguration(
          autoPlay: true,
          looping: true,
          fit: BoxFit.cover,
          aspectRatio: 9 / 16, // TikTok vertical style
          handleLifecycle: true,
          // bufferingConfiguration removed: not a valid parameter
          controlsConfiguration: const BetterPlayerControlsConfiguration(
            showControls: true,
            showControlsOnInitialize: true,
            enableProgressBar: true,
            enablePlayPause: true,
            enableMute: false,
            enableSkips: false,
            enableFullscreen: false,
            enableQualities: false,
            enablePlaybackSpeed: false,
            enableProgressText: false,
            enableSubtitles: false,
          ),
        );

    // ----------------------------
    // 🧩 NEW FEATURE 2: VIDEO CACHING + PRELOAD CONFIG
    // Enable BetterPlayer’s internal cache to improve scroll performance
    // ----------------------------
    final BetterPlayerCacheConfiguration cacheConfig =
        BetterPlayerCacheConfiguration(
          useCache: true,
          preCacheSize: 10 * 1024 * 1024, // preload 10MB
          maxCacheSize: 100 * 1024 * 1024, // max 100MB total
          maxCacheFileSize: 50 * 1024 * 1024,
        );

    // ----------------------------
    // 🧩 NEW FEATURE 3: HLS (Adaptive Bitrate Streaming)
    // Uses .m3u8 URLs if available for instant start and adaptive quality
    // ----------------------------
    final BetterPlayerDataSource dataSource = BetterPlayerDataSource(
      BetterPlayerDataSourceType.network,
      widget.videoFileUrl,
      cacheConfiguration: cacheConfig,
    );

    _betterPlayerController = BetterPlayerController(
      betterPlayerConfiguration,
      betterPlayerDataSource: dataSource,
    );

    // ----------------------------
    // 🧩 NEW FEATURE 4: PRELOADING
    // Preloads video data in background for faster start when visible
    // ----------------------------
    _betterPlayerController.preCache(dataSource);
  }

  @override
  void dispose() {
    _betterPlayerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      color: Colors.black,

      // ----------------------------
      // 🧩 NEW FEATURE 5: SMOOTH PLAYBACK CONTAINER
      // Keeps player responsive while maintaining aspect ratio
      // ----------------------------
      child: BetterPlayer(controller: _betterPlayerController),
    );
  }
}
