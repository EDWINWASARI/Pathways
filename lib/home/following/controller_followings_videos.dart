import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:pathway/global.dart';
import 'package:pathway/home/upload_video.dart/video.dart';

class ControllerFollowingVideos extends GetxController {
  final Rx<List<Video>> followingVideosList = Rx<List<Video>>([]);

  List<Video> get followingAllVideosList => followingVideosList.value;

  List<String> followingKeysList = [];

  @override
  void onInit() {
    super.onInit();
    getFollowingUsersVideos();
  }

  getFollowingUsersVideos() async {
    // get the list of following users
    var followingDocument = await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUserID)
        .collection('following')
        .get();

    for (int i = 0; i < followingDocument.docs.length; i++) {
      followingKeysList.add(followingDocument.docs[i].id);
    }

    // get videos of that following videos
    followingVideosList.bindStream(
      FirebaseFirestore.instance
          .collection('videos')
          .orderBy('publishedDateTime', descending: true)
          .snapshots()
          .map((QuerySnapshot snapshotVideos) {
            List<Video> followingPersonsVideos = [];

            for (var eachVideo in snapshotVideos.docs) {
              for (int i = 0; i < followingKeysList.length; i++) {
                String followingPersonID = followingKeysList[i];
                if (eachVideo['userID'] == followingPersonID) {
                  followingPersonsVideos.add(
                    Video.fromDocumentSnapshot(eachVideo),
                  );
                }
              }
            }

            return followingPersonsVideos;
          }),
    );
  }

  likeOrUnlikeVideo(String videoID) async {
    var currentUserID = FirebaseAuth.instance.currentUser!.uid;
    DocumentSnapshot snapshotDoc = await FirebaseFirestore.instance
        .collection('videos')
        .doc(videoID)
        .get();

    // if already liked
    if ((snapshotDoc.data() as dynamic)['likesList'].contains(currentUserID)) {
      await FirebaseFirestore.instance.collection('videos').doc(videoID).update(
        {
          'likesList': FieldValue.arrayRemove([currentUserID]),
        },
      );

      // if not liked
    } else {
      await FirebaseFirestore.instance.collection('videos').doc(videoID).update(
        {
          'likesList': FieldValue.arrayUnion([currentUserID]),
        },
      );
    }
  }
}
