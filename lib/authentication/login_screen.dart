import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pathway/authentication/authentication_controller.dart';
import 'package:pathway/widgets/input_text_widget.dart';
import 'package:simple_circular_progress_bar/simple_circular_progress_bar.dart';

import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool showProgressBar = false;
  var authenticationController = AuthenticationController.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              SizedBox(height: 100),

              Image.asset("images/pathway.png", width: 200),

              Text(
                "Welcome to Pathways",
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              SizedBox(height: 20),
              Text(
                "Your journey starts here",
                style: GoogleFonts.acme(fontSize: 34, color: Colors.white),
              ),

              SizedBox(height: 25),
              // email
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

              SizedBox(height: 25),

              //password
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
              SizedBox(height: 30),

              // login button
              // not have an account? register
              showProgressBar == false
                  ? Column(
                      children: [
                        //login
                        Container(
                          width: MediaQuery.of(context).size.width - 38,
                          height: 54,
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.all(Radius.circular(16)),
                          ),
                          child: InkWell(
                            onTap: () {
                              //login function
                              if (emailController.text.isNotEmpty &&
                                  passwordController.text.isNotEmpty) {
                                setState(() {
                                  showProgressBar = true;
                                });
                                authenticationController.loginUserNow(
                                  emailController.text,
                                  passwordController.text,
                                );
                              }
                            },
                            child: const Center(
                              child: Text(
                                "Login",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 15),
                        // register
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              "Don't have an account?",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                // navigate to register screen
                                Get.to(() => RegisterScreen());
                              },
                              child: const Text(
                                " Register",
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
                  : Container(
                      child: const SimpleCircularProgressBar(
                        size: 70,
                        progressColors: const [
                          Colors.blue,
                          Colors.green,
                          Colors.yellow,
                          Colors.orange,
                          Colors.red,
                        ],
                        backColor: Colors.grey,
                        animationDuration: 2,
                      ),
                    ), // show animations)
            ],
          ),
        ),
      ),
    );
  }
}
