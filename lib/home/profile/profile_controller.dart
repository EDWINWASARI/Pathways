import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:pathway/global.dart';
import 'package:pathway/home/home_screen.dart';

class ProfileController extends GetxController {
  final Rx<Map<String, dynamic>> _userMap = Rx<Map<String, dynamic>>({});
  Map<String, dynamic> get userMap => _userMap.value;
  Rx<String> _userID = "".obs;

  updateCurrentUserID(String visitUserID) {
    _userID.value = visitUserID;

    retrieveUserInformation();
  }

  // GET USER INFO
  retrieveUserInformation() async {
    DocumentSnapshot userDocumentSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(_userID.value)
        .get();

    final userInfo = userDocumentSnapshot.data() as dynamic;

    String userName = userInfo['name'];
    String userEmail = userInfo['email'];
    String userImage = userInfo['image'];
    String userUID = userInfo['uid'];
    String userYoutube = userInfo['youtube'] == null ? "" : userInfo['youtube'];
    String userInstagram = userInfo['instagram'] == null
        ? ""
        : userInfo['instagram'];
    String userX = userInfo['X'] == null ? "" : userInfo['X'];
    String userFacebook = userInfo['facebook'] == null
        ? ""
        : userInfo['facebook'];

    int totalLikes = 0;
    int totalFollowers = 0;
    int totalFollowings = 0;
    bool isFollowing = false;
    List<String> thumbnailsList = [];

    // GET THE USER'S VIDEOS INFO
    var currentUserVideos = await FirebaseFirestore.instance
        .collection('videos')
        .orderBy('publishedDateTime', descending: true)
        .where('userID', isEqualTo: _userID.value)
        .get();

    for (int i = 0; i < currentUserVideos.docs.length; i++) {
      thumbnailsList.add(
        (currentUserVideos.docs[i].data() as dynamic)['thumbnailUrl'],
      );
    }
    // get the total number of likes
    for (var eachVideo in currentUserVideos.docs) {
      totalLikes = totalLikes + (eachVideo.data()['likesList'] as List).length;
    }
    // get the total number of followers
    var followersNumDocument = await FirebaseFirestore.instance
        .collection('users')
        .doc(_userID.value)
        .collection('followers')
        .get();

    totalFollowers = followersNumDocument.docs.length;

    // get the total number of followings
    var followingsNumDocument = await FirebaseFirestore.instance
        .collection('users')
        .doc(_userID.value)
        .collection('following')
        .get();

    totalFollowings = followingsNumDocument.docs.length;

    // get the isFollowing true or false value
    // check if online currentUserID exists inside the followers List visited profilePerson
    FirebaseFirestore.instance
        .collection('users')
        .doc(_userID.value)
        .collection('followers')
        .doc(currentUserID)
        .get()
        .then((value) {
          if (value.exists) {
            isFollowing = true;
          } else {
            isFollowing = false;
          }
        });

    _userMap.value = {
      'userName': userName,
      'userEmail': userEmail,
      'userImage': userImage,
      'userUID': userUID,
      'userYoutube': userYoutube,
      'userInstagram': userInstagram,
      'userX': userX,
      'userFacebook': userFacebook,
      'totalLikes': totalLikes.toString(),
      'totalFollowers': totalFollowers.toString(),
      'totalFollowings': totalFollowings.toString(),
      'isFollowing': isFollowing,
      'thumbnailsList': thumbnailsList,
    };

    update();
  }

  followUnfollowUser() async {
    //1. currentUser = already logged-in online user
    // who is going to search and the visit someone's profile

    //2. other user = [visitor's profile]
    //currentUser is now on the profile page of otherUser
    var document = await FirebaseFirestore.instance
        .collection('users')
        .doc(_userID.value)
        .collection('followers')
        .doc(currentUserID)
        .get();

    //currentUser is Already following other user
    if (document.exists) {
      // remove follower
      // remove following

      //1. remove currentUser as a follower from visitorPerson's followersList
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_userID.value)
          .collection('followers')
          .doc(currentUserID)
          .delete();

      //2. remove the visitorProfile's person from the current user's followingList
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUserID)
          .collection('following')
          .doc(_userID.value)
          .delete();

      // decrement - update totalFollowers number
      _userMap.value.update(
        'totalFollowers',
        (value) => (int.parse(value) - 1).toString(),
      );
    } else {
      // add new follower
      // add now following
      //1. add currentUser as a new follower to visitor's followersList
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_userID.value)
          .collection('followers')
          .doc(currentUserID)
          .set({});
      //2. add that visitProfile person as a new following to the current user's followingList
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUserID)
          .collection('following')
          .doc(_userID.value)
          .set({});

      // increment - update totalFollowers number
      _userMap.value.update(
        'totalFollowers',
        (value) => (int.parse(value) + 1).toString(),
      );
    }
    _userMap.value.update('isFollowing', (value) => !value);
    update();
  }

  updateUserSocialLinks(
    String facebook,
    String instagram,
    String X,
    String youtube,
  ) async {
    try {
      final Map<String, dynamic> userSocialLinksMap = {
        'facebook': facebook,
        'instagram': instagram,
        'X': X,
        'youtube': youtube,
      };
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUserID)
          .update(userSocialLinksMap);
      Get.snackbar(
        "Success",
        "Your social links have been updated",
        snackPosition: SnackPosition.BOTTOM,
      );
      Get.to(HomeScreen());
    } catch (e) {
      Get.snackbar(
        "Error updating user social links",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
