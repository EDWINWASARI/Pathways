import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pathway/global.dart';
import 'package:pathway/home/profile/followersScreen/followers_screen.dart';
import 'package:pathway/home/profile/followingScreen/following_screen.dart';
import 'package:pathway/home/profile/profile_controller.dart';
import 'package:pathway/home/profile/video_player_profile.dart';
import 'package:pathway/settings/account_settings_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends StatefulWidget {
  String? visitUserID;
  ProfileScreen({this.visitUserID});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ProfileController controllerProfile = Get.put(ProfileController());
  bool isFollowingUser = false;

  @override
  void initState() {
    super.initState();

    controllerProfile.updateCurrentUserID(widget.visitUserID.toString());
  }

  getIsFollowingValue() {
    FirebaseFirestore.instance
        .collection('users')
        .doc(widget.visitUserID.toString())
        .collection('followers')
        .doc(currentUserID)
        .get()
        .then((value) {
          if (value.exists) {
            isFollowingUser = true;
          } else {
            isFollowingUser = false;
          }
        });
  }

  Future<void> launchUserSocialProfile(String socialLink) async {
    if (!await launchUrl(Uri.parse('https://' + socialLink))) {
      throw Exception('Could not launch' + socialLink);
    }
  }

  handleClickEvent(String choiceClicked) {
    switch (choiceClicked) {
      case "Settings":
        Get.to(AccountSettingsScreen());
        break;

      case "Logout":
        FirebaseAuth.instance.signOut();
        Get.snackbar("Logged Out", "You are logged out successfully");
        break;
    }
  }

  readClickedThumbnailInfo(String clickedThumbnailUrl) async {
    var allVideosDocs = await FirebaseFirestore.instance
        .collection('videos')
        .get();
    for (int i = 0; i < allVideosDocs.docs.length; i++) {
      if ((allVideosDocs.docs[i].data() as dynamic)['thumbnailUrl'] ==
          clickedThumbnailUrl) {
        Get.to(
          () => VideoPlayerProfile(
            clickedVideoID:
                (allVideosDocs.docs[i].data() as dynamic)["videoID"],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      init: ProfileController(),
      builder: (controllerProfile) {
        if (controllerProfile.userMap.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.black,
            leading: IconButton(onPressed: () {}, icon: Icon(Icons.arrow_back)),
            title: Text(
              controllerProfile.userMap['userName'],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            centerTitle: true,
            actions: [
              widget.visitUserID.toString() == currentUserID
                  ? PopupMenuButton<String>(
                      onSelected: handleClickEvent,
                      itemBuilder: (BuildContext context) {
                        return {"Settings", "Logout"}.map((
                          String choiceClicked,
                        ) {
                          return PopupMenuItem<String>(
                            value: choiceClicked,
                            child: Text(choiceClicked),
                          );
                        }).toList();
                      },
                    )
                  : Container(),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // user profile image
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: NetworkImage(
                      controllerProfile.userMap['userImage'],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // followers - following - likes
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // following
                      GestureDetector(
                        onTap: () {
                          Get.to(
                            () => FollowingScreen(
                              visitedProfileUserID: widget.visitUserID
                                  .toString(),
                            ),
                          );
                        },
                        child: Column(
                          children: [
                            Text(
                              controllerProfile.userMap['totalFollowings'],
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Following',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        color: Colors.black54,
                        width: 1,
                        height: 15,
                        margin: const EdgeInsets.symmetric(horizontal: 15),
                      ),

                      // Followers
                      GestureDetector(
                        onTap: () {
                          Get.to(
                            () => FollowersScreen(
                              visitedProfileUserID: widget.visitUserID
                                  .toString(),
                            ),
                          );
                        },
                        child: Column(
                          children: [
                            Text(
                              controllerProfile.userMap['totalFollowers'],
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Followers',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        color: Colors.black54,
                        width: 1,
                        height: 15,
                        margin: const EdgeInsets.symmetric(horizontal: 15),
                      ),

                      // Likes
                      GestureDetector(
                        onTap: () {},
                        child: Column(
                          children: [
                            Text(
                              controllerProfile.userMap['totalLikes'],
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text('Likes', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // user social links
                  const SizedBox(height: 16),
                  // social links
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // facebook
                      GestureDetector(
                        onTap: () {
                          if (controllerProfile.userMap['userFacebook'] == '') {
                            Get.snackbar(
                              'Facebook Profile',
                              'This user has not connected his/her facebook yet',
                            );
                          } else {
                            launchUserSocialProfile(
                              controllerProfile.userMap['userFacebook'],
                            );
                          }
                        },
                        child: Image.asset('images/facebook.png', width: 50),
                      ),
                      const SizedBox(width: 16),
                      // instagram
                      GestureDetector(
                        onTap: () {
                          if (controllerProfile.userMap['userInstagram'] ==
                              '') {
                            Get.snackbar(
                              'Instagram Profile',
                              'This user has not connected his/her instagram yet',
                            );
                          } else {
                            launchUserSocialProfile(
                              controllerProfile.userMap['userInstagram'],
                            );
                          }
                        },
                        child: Image.asset('images/instagram.jpeg', width: 50),
                      ),
                      const SizedBox(width: 16),
                      // X
                      GestureDetector(
                        onTap: () {
                          if (controllerProfile.userMap['userX'] == '') {
                            Get.snackbar(
                              'X Profile',
                              'This user has not connected his/her X yet',
                            );
                          } else {
                            launchUserSocialProfile(
                              controllerProfile.userMap['userX'],
                            );
                          }
                        },
                        child: Image.asset('images/X.png', width: 50),
                      ),
                      const SizedBox(width: 16),
                      // Youtube
                      GestureDetector(
                        onTap: () {
                          if (controllerProfile.userMap['userYoutube'] == '') {
                            Get.snackbar(
                              'Youtube Profile',
                              'This user has not connected his/her youtube yet',
                            );
                          } else {
                            launchUserSocialProfile(
                              controllerProfile.userMap['userYoutube'],
                            );
                          }
                        },
                        child: Image.asset('images/youtube.png', width: 50),
                      ),
                      const SizedBox(width: 16),
                    ],
                  ),
                  // follow - unfollow - signOut
                  ElevatedButton(
                    onPressed: () {
                      // if it is the user own profile - USER VIEW HIS/HER OWN PROFILE
                      // //SignOut
                      if (widget.visitUserID.toString() == currentUserID) {
                        FirebaseAuth.instance.signOut();
                        Get.snackbar(
                          'Logged Out',
                          'you are logged out successfully',
                        );
                        // USER VIEW SOMEONE ELSE'S PROFILE
                        // FOLLOW - UNFOLLOW BUTTONS
                      } else {
                        // if currentUser is Already following other user
                        // UNFOLLOW BUTTON
                        if (isFollowingUser == true) {
                          setState(() {
                            isFollowingUser = false;
                          });
                          // If currentUser is NOT Already following other user
                          // FOLLOW BUTTON
                        } else {
                          setState(() {
                            isFollowingUser = true;
                          });
                        }
                        controllerProfile.followUnfollowUser();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      padding: EdgeInsets.symmetric(horizontal: 90),
                      shape: widget.visitUserID.toString() == currentUserID
                          ? RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: const BorderSide(color: Colors.red),
                            )
                          : isFollowingUser == true
                          ? RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: const BorderSide(color: Colors.red),
                            )
                          : RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: const BorderSide(color: Colors.green),
                            ),
                    ),
                    child: Text(
                      widget.visitUserID.toString() == currentUserID
                          ? 'Sign Out'
                          : isFollowingUser == true
                          ? 'Unfollow'
                          : 'Follow',
                    ),
                  ),
                  // user's videos - thumbnails
                  GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount:
                        controllerProfile.userMap['thumbnailsList'].length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: .7,
                          crossAxisSpacing: 2,
                        ),
                    itemBuilder: (context, index) {
                      String eachThumbnailUrl =
                          controllerProfile.userMap['thumbnailsList'][index];

                      return GestureDetector(
                        onTap: () {
                          readClickedThumbnailInfo(eachThumbnailUrl);
                        },
                        child: Image.network(
                          eachThumbnailUrl,
                          fit: BoxFit.cover,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
