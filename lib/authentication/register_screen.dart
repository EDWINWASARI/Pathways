import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pathway/authentication/authentication_controller.dart';
import 'package:pathway/authentication/login_screen.dart';
import 'package:pathway/global.dart';
import 'package:pathway/widgets/input_text_widget.dart';
import 'package:simple_circular_progress_bar/simple_circular_progress_bar.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  TextEditingController userNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  var authenticationController = AuthenticationController.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 100),

              // Title
              const Text(
                "Create an Account",
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                "and get started!",
                style: GoogleFonts.acme(fontSize: 34, color: Colors.white),
              ),

              const SizedBox(height: 25),

              // Profile picture
              GestureDetector(
                onTap: () {
                  // pick image from gallery
                  authenticationController.chooseImageFromGallery();
                },
                child: const CircleAvatar(
                  radius: 60,
                  backgroundImage: AssetImage(
                    "images/President-William-Ruto.png",
                  ),
                  backgroundColor: Colors.grey,
                  child: Icon(Icons.camera_alt, color: Colors.white, size: 40),
                ),
              ),

              const SizedBox(height: 25),

              // Username input
              Container(
                width: MediaQuery.of(context).size.width,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: InputTextWidget(
                  textEditingController: userNameController,
                  icon: Icons.person,
                  labelString: "Username",
                  isObscure: false,
                ),
              ),

              const SizedBox(height: 25),

              // Email input
              Container(
                width: MediaQuery.of(context).size.width,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: InputTextWidget(
                  textEditingController: emailController,
                  icon: Icons.email,
                  labelString: "Email",
                  isObscure: false,
                ),
              ),

              const SizedBox(height: 25),

              // Password input
              Container(
                width: MediaQuery.of(context).size.width,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                child: InputTextWidget(
                  textEditingController: passwordController,
                  icon: Icons.lock_outline,
                  labelString: "Password",
                  isObscure: true,
                ),
              ),

              const SizedBox(height: 30),

              // Sign up button / Progress bar
              showProgressBar == false
                  ? Column(
                      children: [
                        // Sign up button
                        Container(
                          width: MediaQuery.of(context).size.width - 38,
                          height: 54,
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.all(Radius.circular(16)),
                          ),
                          child: InkWell(
                            onTap: () {
                              if (authenticationController.profileImage !=
                                      null &&
                                  userNameController.text.isNotEmpty &&
                                  emailController.text.isNotEmpty &&
                                  passwordController.text.isNotEmpty) {
                                setState(() {
                                  showProgressBar = true;
                                });
                                // Create account
                                authenticationController
                                    .createAccountForNewUser(
                                      userNameController.text,
                                      emailController.text,
                                      passwordController.text,
                                      authenticationController.profileImage,
                                    );
                              }
                            },
                            child: const Center(
                              child: Text(
                                "SignUp",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),

                        // Login redirect
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              "Already have an account?",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                // navigate to login screen
                                Get.to(LoginScreen());
                              },
                              child: const Text(
                                "Login Now",
                                style: TextStyle(
                                  color: Colors.blue,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : const SimpleCircularProgressBar(
                      size: 70,
                      progressColors: [
                        Colors.blue,
                        Colors.green,
                        Colors.yellow,
                        Colors.orange,
                        Colors.red,
                      ],
                      backColor: Colors.grey,
                      animationDuration: 2,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
