import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  // Default (old) bucket - optional
  final FirebaseStorage defaultStorage = FirebaseStorage.instance;

  // Africa-based bucket
  final FirebaseStorage africaStorage = FirebaseStorage.instanceFor(
    bucket: 'gs://pathways_app',
  );

  // Upload video to Africa bucket
  Future<String> uploadVideoToAfrica(File videoFile, String fileName) async {
    final ref = africaStorage.ref().child('videos/$fileName');
    await ref.putFile(videoFile);
    return await ref.getDownloadURL();
  }

  // Download video URL from Africa bucket
  Future<String> getVideoURL(String fileName) async {
    final ref = africaStorage.ref().child('videos/$fileName');
    return await ref.getDownloadURL();
  }
}
