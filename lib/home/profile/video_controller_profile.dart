import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class VideoControllerProfile extends GetxController {
  // ----------------------------
  // 🧩 OBSERVABLE LIST OF VIDEOS
  // Holds all videos related to the clicked video/profile
  // ----------------------------
  var clickedVideoFile = [].obs;

  // Firebase references
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Currently selected video ID
  var currentVideoID = ''.obs;

  // ----------------------------
  // 🧩 SET CURRENT VIDEO ID
  // Called from video_player_profile.dart
  // ----------------------------
  void setVideoID(String videoID) {
    currentVideoID.value = videoID;
    loadClickedVideo(videoID);
  }

  // ----------------------------
  // 🧩 LOAD CLICKED VIDEO(S)
  // Fetches the clicked video and related ones from Firestore
  // ----------------------------
  Future<void> loadClickedVideo(String videoID) async {
    try {
      final snapshot = await _firestore
          .collection('videos')
          .where('videoID', isEqualTo: videoID)
          .get();

      clickedVideoFile.clear();

      for (var doc in snapshot.docs) {
        clickedVideoFile.add(doc.data());
      }

      // Optionally: load more from the same user
      if (clickedVideoFile.isNotEmpty) {
        final userID = clickedVideoFile.first['userID'];

        final userVideos = await _firestore
            .collection('videos')
            .where('userID', isEqualTo: userID)
            .get();

        for (var doc in userVideos.docs) {
          if (!clickedVideoFile.any((v) => v['videoID'] == doc['videoID'])) {
            clickedVideoFile.add(doc.data());
          }
        }
      }
    } catch (e) {
      print("⚠️ Error loading videos: $e");
    }
  }

  // ----------------------------
  // 🧩 LIKE / UNLIKE VIDEO LOGIC
  // ----------------------------
  Future<void> likeOrUnlikeVideo(String videoID) async {
    try {
      final uid = _auth.currentUser!.uid;
      final ref = _firestore.collection('videos').doc(videoID);
      final doc = await ref.get();

      List likesList = doc['likesList'] ?? [];

      if (likesList.contains(uid)) {
        // Unlike
        await ref.update({
          'likesList': FieldValue.arrayRemove([uid]),
        });
      } else {
        // Like
        await ref.update({
          'likesList': FieldValue.arrayUnion([uid]),
        });
      }

      // Refresh video state locally
      await loadClickedVideo(videoID);
    } catch (e) {
      print("⚠️ Error liking/unliking video: $e");
    }
  }

  // ----------------------------
  // 🧩 OPTIONAL PRELOAD SUPPORT
  // If you want to pre-cache the next video when scrolling
  // ----------------------------
  Future<void> preloadNextVideo(int currentIndex) async {
    if (currentIndex + 1 < clickedVideoFile.length) {
      final nextVideoUrl = clickedVideoFile[currentIndex + 1]['videoUrl'];

      // You can integrate BetterPlayer pre-cache here if desired
      // Example:
      // final controller = BetterPlayerController(
      //   BetterPlayerConfiguration(autoPlay: false),
      //   betterPlayerDataSource: BetterPlayerDataSource(
      //     BetterPlayerDataSourceType.network,
      //     nextVideoUrl,
      //   ),
      // );
      // await controller.preCache();
    }
  }
}
