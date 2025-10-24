import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pathway/global.dart';
import 'package:pathway/home/home_screen.dart';
import 'package:pathway/home/upload_video.dart/video.dart';
import 'package:video_compress/video_compress.dart';

class UploadController extends GetxController {
  compressVideoFile(String videoFilePath) async {
    final compressedVideoFilePath = await VideoCompress.compressVideo(
      videoFilePath,
      quality: VideoQuality.LowQuality,
    );

    return compressedVideoFilePath!.file;
  }

  uploadCompressedVideoFileToFirebaseStorage(
    String videoID,
    String videoFilePath,
  ) async {
    UploadTask videoUploadTask = FirebaseStorage.instance
        .ref()
        .child("All Videos")
        .child(videoID)
        .putFile(await compressVideoFile(videoFilePath));
    TaskSnapshot snapshot = await videoUploadTask;
    String downloadUrlOfUploadedVideo = await snapshot.ref.getDownloadURL();
    return downloadUrlOfUploadedVideo;
  }

  getThumbnailImage(String videoFilePath) async {
    final thumbnailImage = await VideoCompress.getFileThumbnail(videoFilePath);
    return thumbnailImage;
  }

  uploadThumbnailImageToFirebaseStorage(
    String videoID,
    String videoFilePath,
  ) async {
    UploadTask thumbnailUploadTask = FirebaseStorage.instance
        .ref()
        .child("All Thumbnails")
        .child(videoID)
        .putFile(await getThumbnailImage(videoFilePath));
    TaskSnapshot snapshot = await thumbnailUploadTask;
    String downloadUrlOfUploadedThumbnail = await snapshot.ref.getDownloadURL();
    return downloadUrlOfUploadedThumbnail;
  }

  saveVideoInformationToFirestoreDatabase(
    String artistSongName,
    String descriptionTags,
    String videoFilePath,
    BuildContext context,
  ) async {
    // To be implemented
    try {
      DocumentSnapshot userDocumentSnapshot = await FirebaseFirestore.instance
          .collection("users")
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .get();
      // Implementation goes here
      String videoID = DateTime.now().millisecondsSinceEpoch.toString();

      // Upload video file to Firebase Storage
      String videoDownloadUrl =
          await uploadCompressedVideoFileToFirebaseStorage(
            videoID,
            videoFilePath,
          );
      // Upload thumbnail image to Firebase Storage
      String thumbnailDownloadUrl = await uploadThumbnailImageToFirebaseStorage(
        videoID,
        videoFilePath,
      );
      // Save video information to Firestore Database
      Video videoObject = Video(
        userID: FirebaseAuth.instance.currentUser!.uid,
        userName: (userDocumentSnapshot.data() as Map<String, dynamic>)['name'],
        userProfileImage:
            (userDocumentSnapshot.data() as Map<String, dynamic>)['image'],
        videoID: videoID,
        totalComments: 0,
        likesList: [],
        totalShares: 0,
        artistSongName: artistSongName,
        descriptionTags: descriptionTags,
        videoUrl: videoDownloadUrl,
        thumbnailUrl: thumbnailDownloadUrl,
        publishedDateTime: DateTime.now().millisecondsSinceEpoch,
      );
      await FirebaseFirestore.instance
          .collection("videos")
          .doc(videoID)
          .set(videoObject.toJson());

      showProgressBar = false;
      Get.to(HomeScreen());
      Get.snackbar("Video Uploaded Successfully", "Thank you for sharing!");
    } catch (e) {
      Get.snackbar("Error Uploading Video", e.toString());
    }
  }
}
