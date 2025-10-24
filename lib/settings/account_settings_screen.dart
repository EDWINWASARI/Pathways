import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pathway/global.dart';
import 'package:pathway/home/profile/profile_controller.dart';
import 'package:pathway/widgets/input_text_widget.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  String facebook = "";
  String instagram = "";
  String X = "";
  String youtube = "";
  String userImageUrl = "";

  TextEditingController facebookTextEditingController = TextEditingController();
  TextEditingController instagramTextEditingController =
      TextEditingController();
  TextEditingController XTextEditingController = TextEditingController();
  TextEditingController youtubeTextEditingController = TextEditingController();
  TextEditingController userImageUrlTextEditingController =
      TextEditingController();

  ProfileController controllerProfile = Get.put(ProfileController());

  getCurrentUserData() async {
    DocumentSnapshot snapshotUser = await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUserID)
        .get();

    facebook = (snapshotUser['facebook'] ?? "") as String;
    instagram = (snapshotUser['instagram'] ?? "") as String;
    X = (snapshotUser['X'] ?? "") as String;
    youtube = (snapshotUser['youtube'] ?? "") as String;
    userImageUrl = (snapshotUser['image'] ?? "") as String;

    setState(() {
      facebookTextEditingController.text = facebook;
      instagramTextEditingController.text = instagram;
      XTextEditingController.text = X;
      youtubeTextEditingController.text = youtube;
    });
  }

  @override
  void initState() {
    super.initState();
    getCurrentUserData();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileController>(
      init: ProfileController(),
      builder: (controllerProfile) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.black,
            automaticallyImplyLeading: false,
            title: Text(
              "Account Settings",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            child: Center(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  // profile image
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: NetworkImage(
                      controllerProfile.userMap['userImage'],
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Text(
                    "Update your profile social links:",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),
                  // facebook
                  Container(
                    width: MediaQuery.of(context).size.width,
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    child: InputTextWidget(
                      textEditingController: facebookTextEditingController,
                      labelString: "facebook.com/username",
                      assetReference: "images/facebook.png",
                      isObscure: false,
                      icon: Icons.facebook, // Added required icon parameter
                    ),
                  ),
                  const SizedBox(height: 20),
                  // instagram
                  Container(
                    width: MediaQuery.of(context).size.width,
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    child: InputTextWidget(
                      textEditingController: instagramTextEditingController,
                      labelString: "instagram.com/username",
                      assetReference: "images/instagram.jpeg",
                      isObscure: false,
                      icon: Icons
                          .camera_alt, // Used camera_alt as Instagram icon is not available
                    ),
                  ),
                  const SizedBox(height: 20),
                  // X
                  Container(
                    width: MediaQuery.of(context).size.width,
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    child: InputTextWidget(
                      textEditingController: XTextEditingController,
                      labelString: "X.com/username",
                      assetReference: "images/X.png",
                      isObscure: false,
                      icon: Icons
                          .alternate_email, // Used alternate_email as X icon is not available
                    ),
                  ),
                  const SizedBox(height: 20),
                  // youtube
                  Container(
                    width: MediaQuery.of(context).size.width,
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    child: InputTextWidget(
                      textEditingController: youtubeTextEditingController,
                      labelString: "youtube.com/username",
                      assetReference: "images/youtube.png",
                      isObscure: false,
                      icon: Icons
                          .play_arrow, // Used play_arrow as YouTube icon is not available
                    ),
                  ),

                  const SizedBox(height: 20),
                  // update button
                  ElevatedButton(
                    child: const Text(
                      'Update Now',
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () {
                      controllerProfile.updateUserSocialLinks(
                        facebookTextEditingController.text,
                        instagramTextEditingController.text,
                        XTextEditingController.text,
                        youtubeTextEditingController.text,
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
