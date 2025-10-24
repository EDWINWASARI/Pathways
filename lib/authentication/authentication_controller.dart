import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pathway/authentication/login_screen.dart';
import 'package:pathway/global.dart';
import 'package:pathway/home/home_screen.dart';
import 'user.dart' as user_model;

class AuthenticationController extends GetxController {
  // ✅ Safer way: use Get.find() dynamically when you actually need it
  static AuthenticationController get instance =>
      Get.find<AuthenticationController>();

  late Rx<User?> _currentUser;

  // ✅ Initialize picked file with null so it won’t throw LateInitializationError
  late Rx<File?> _pickedFile = Rx<File?>(null);
  File? get profileImage => _pickedFile.value;

  /// Choose image from gallery
  Future<void> chooseImageFromGallery() async {
    final pickedImageFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedImageFile != null) {
      _pickedFile.value = File(pickedImageFile.path);
      Get.snackbar(
        'Profile Picture',
        'You have successfully selected your profile picture',
      );
    }
  }

  /// Capture image with camera
  Future<void> captureImageWithCamera() async {
    final pickedImageFile = await ImagePicker().pickImage(
      source: ImageSource.camera,
    );
    if (pickedImageFile != null) {
      _pickedFile.value = File(pickedImageFile.path);
      Get.snackbar(
        'Profile Picture',
        'You have successfully captured your profile picture',
      );
    }
  }

  /// Create a new user account
  Future<void> createAccountForNewUser(
    String userName,
    String email,
    String password,
    File? image,
  ) async {
    try {
      UserCredential credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      // ✅ Handle null image gracefully
      if (image == null) {
        Get.snackbar('Error', 'Please select a profile image');
        return;
      }

      String imageDownloadUrl = await uploadImageToStorage(image);

      user_model.User user = user_model.User(
        name: userName,
        email: email,
        uid: credential.user!.uid,
        image: imageDownloadUrl,
        youtube: '',
        facebook: '',
        twitter: '',
        instagram: '',
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(credential.user!.uid)
          .set(user.toJson());

      Get.snackbar(
        'Account Created',
        'Your account has been created successfully',
      );
      showProgressBar = false;
      // Get.to(LoginScreen());
    } catch (e) {
      Get.snackbar('Account Creation Failed', e.toString());
      showProgressBar = false;
      Get.to(() => LoginScreen());
    }
  }

  Future<String> uploadImageToStorage(File image) async {
    Reference reference = FirebaseStorage.instance.ref().child(
      'profileImages/${FirebaseAuth.instance.currentUser!.uid}',
    );

    UploadTask uploadTask = reference.putFile(image);
    TaskSnapshot taskSnapshot = await uploadTask;

    return await taskSnapshot.ref.getDownloadURL();
  }

  // Login existing user
  void loginUserNow(String userEmail, String userPassword) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: userEmail,
        password: userPassword,
      );
      Get.snackbar('Login Successful', 'You have successfully logged in');
      showProgressBar = false;
      // Get.to(() => const HomeScreen());
    } catch (e) {
      Get.snackbar('Login Failed', e.toString());
      showProgressBar = false;
      Get.to(() => LoginScreen());
    }
  }

  goToScreen(User? currentUser) {
    // if the user is not logged in, go to login screen
    // when user click on signOut button
    if (currentUser == null) {
      Get.offAll(LoginScreen());
    } else {
      // if the user is logged in, go to home screen
      Get.offAll(HomeScreen());
    }
  }

  @override
  void onReady() {
    super.onReady();

    _currentUser = Rx<User?>(FirebaseAuth.instance.currentUser);
    _currentUser.bindStream(FirebaseAuth.instance.authStateChanges());
    ever(_currentUser, goToScreen);
  }
}
