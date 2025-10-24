import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pathway/home/comments/comments_screen.dart';
import 'package:pathway/home/profile/video_controller_profile.dart';
import 'package:pathway/widgets/circular_image_animation.dart';
import 'package:pathway/widgets/custom_video_player.dart';

class VideoPlayerProfile extends StatefulWidget {
  String clickedVideoID;

  VideoPlayerProfile({super.key, required this.clickedVideoID});

  @override
  State<VideoPlayerProfile> createState() => _VideoPlayerProfileState();
}

class _VideoPlayerProfileState extends State<VideoPlayerProfile> {
  final VideoControllerProfile controllerVideoProfile = Get.put(
    VideoControllerProfile(),
  );

  // 🟢 FIX: Create a single persistent PageController instead of a new one every rebuild.
  // Creating it inside build() (as before) caused lag and hard scroll resistance.
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();

    // 🟢 FIX: Initialize PageController once with full-screen viewport for smoother scroll.
    _pageController = PageController(initialPage: 0, viewportFraction: 1.0);
  }

  @override
  void dispose() {
    // 🟢 FIX: Properly dispose controller to prevent memory leaks.
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    controllerVideoProfile.setVideoID(widget.clickedVideoID.toString());
    return Scaffold(
      body: Obx(() {
        return PageView.builder(
          // 🟢 FIX: Use the persistent controller instead of creating new each build.
          controller: _pageController,

          // 🟢 FIX: Use ClampingScrollPhysics for smoother Android-like motion.
          // You can also try BouncingScrollPhysics() if you want a slightly elastic feel.
          physics: const ClampingScrollPhysics(),

          // 🟢 FIX: Enable pageSnapping to allow one-video-per-swipe behavior like TikTok.
          pageSnapping: true,

          scrollDirection: Axis.vertical,
          itemCount: controllerVideoProfile.clickedVideoFile.length,
          itemBuilder: (context, index) {
            final clickedVideoInfo =
                controllerVideoProfile.clickedVideoFile[index];
            return Stack(
              children: [
                CustomVideoPlayer(
                  videoFileUrl: clickedVideoInfo['videoUrl'].toString(),
                ),

                // Left right - panels
                Column(
                  children: [
                    const SizedBox(height: 100),

                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.max,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          //left panel
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.only(left: 18),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  //username
                                  Text(
                                    "@" +
                                        clickedVideoInfo['userName'].toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 6),

                                  //caption + description
                                  Text(
                                    clickedVideoInfo['descriptionTags']
                                        .toString(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.normal,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  //song name
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.music_note,
                                        size: 15,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 3),
                                      Expanded(
                                        child: Text(
                                          clickedVideoInfo['artistSongName']
                                              .toString(),
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // right panel
                          Container(
                            width: 100,
                            margin: EdgeInsets.only(
                              top: MediaQuery.of(context).size.height / 5,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                //profile
                                Padding(
                                  padding: const EdgeInsets.only(left: 8.0),
                                  child: SizedBox(
                                    width: 62,
                                    height: 62,
                                    child: Stack(
                                      children: [
                                        Positioned(
                                          left: 4,
                                          child: Container(
                                            width: 52,
                                            height: 52,
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(26),
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(26),
                                              child: Image.network(
                                                clickedVideoInfo['userProfileImage']
                                                    .toString(),
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                //likes button - total likes
                                Column(
                                  children: [
                                    // LIKE BUTTON
                                    IconButton(
                                      onPressed: () {
                                        controllerVideoProfile
                                            .likeOrUnlikeVideo(
                                              clickedVideoInfo['videoID']
                                                  .toString(),
                                            );
                                      },
                                      icon: Icon(
                                        Icons.favorite,
                                        size: 38,
                                        color:
                                            clickedVideoInfo['likesList']!
                                                .contains(
                                                  FirebaseAuth
                                                      .instance
                                                      .currentUser!
                                                      .uid,
                                                )
                                            ? Colors.red
                                            : Colors.white,
                                      ),
                                    ),

                                    // TOTAL LIKES
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8.0),
                                      child: Text(
                                        clickedVideoInfo['likesList']!.length
                                            .toString(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                //comments button - total comments
                                Column(
                                  children: [
                                    // COMMENT BUTTON
                                    IconButton(
                                      onPressed: () {
                                        // open comments screen
                                        Get.to(
                                          () => CommentsScreen(
                                            videoID: clickedVideoInfo['videoID']
                                                .toString(),
                                          ),
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.add_comment,
                                        size: 38,
                                        color: Colors.white,
                                      ),
                                    ),

                                    // TOTAL COMMENTS
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8.0),
                                      child: Text(
                                        clickedVideoInfo['totalComments']
                                            .toString(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                //share button - total shares
                                Column(
                                  children: [
                                    // SHARE BUTTON
                                    IconButton(
                                      onPressed: () {},
                                      icon: const Icon(
                                        Icons.share,
                                        size: 38,
                                        color: Colors.white,
                                      ),
                                    ),

                                    // TOTAL SHARES
                                    Padding(
                                      padding: const EdgeInsets.only(left: 8.0),
                                      child: Text(
                                        clickedVideoInfo['totalShares']
                                            .toString(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                // profile circular animation
                                Padding(
                                  padding: const EdgeInsets.only(left: 8.0),
                                  child: CircularImageAnimation(
                                    widgetAnimation: SizedBox(
                                      width: 62,
                                      height: 62,
                                      child: Column(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            height: 52,
                                            width: 52,
                                            decoration: BoxDecoration(
                                              gradient: const LinearGradient(
                                                colors: [
                                                  Colors.grey,
                                                  Colors.white,
                                                ],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(26),
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(26),
                                              child: Image.network(
                                                clickedVideoInfo['userProfileImage']
                                                    .toString(),
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      }),
    );
  }
}
