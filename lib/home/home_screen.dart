import 'package:flutter/material.dart';
import 'package:pathway/global.dart';
import 'package:pathway/home/following/followings_video_screen.dart';
import 'package:pathway/home/for_you/for_you_video_screen.dart';
import 'package:pathway/home/profile/profile_screen.dart';
import 'package:pathway/home/search/search_screen.dart';
import 'package:pathway/home/upload_video.dart/upload_custom_icon.dart';
import 'package:pathway/home/upload_video.dart/upload_video_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int screenIndex = 0;
  List screensList = [
    ForYouVideoScreen(),
    SearchScreen(),
    UploadVideoScreen(),
    FollowingsVideoScreen(),
    ProfileScreen(visitUserID: currentUserID),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        onTap: (index) {
          setState(() {
            screenIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        currentIndex: screenIndex,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: UploadCustomIcon(), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Following'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Me'),
        ],
      ),
      body: screensList[screenIndex],
    );
  }
}
