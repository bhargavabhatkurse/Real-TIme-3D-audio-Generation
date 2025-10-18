import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:soundscape/pages/heropage.dart';
import 'package:soundscape/pages/login.dart';
import 'package:soundscape/Service/Auth_Service.dart';
import 'package:soundscape/pages/heropage.dart';
import 'package:soundscape/pages/login.dart';
import 'package:google_sign_in/google_sign_in.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  firebase_auth.FirebaseAuth firebaseAuth = firebase_auth.FirebaseAuth.instance;
  TextEditingController _emailController = TextEditingController();
  TextEditingController _pwdController = TextEditingController();
  bool circular = false;

  // AuthClass authClass = AuthClass();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          color: Colors.black,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Center(
                child: Image.asset(
                  'assets/images/soundscapename.png', // Replace with your image asset path
                  fit: BoxFit.contain, // Adjust image fit as needed
                  height: 40, // Adjust image height as needed
                ),
              ),
              // Text(
              //   "Sign Up",
              //   style: TextStyle(
              //       color: Colors.white,
              //       fontWeight: FontWeight.bold,
              //       fontSize: 35),
              // ),
              SizedBox(
                height: 20,
              ),
              buttonItem('assets/svg/google.svg', "Continue with Google", 25,
                  () async {
                //why context?
                AuthClass authClass = AuthClass(); // Instantiate the AuthClass
                await authClass.googLeSignIn(context);
              }),
              SizedBox(
                height: 15,
              ),
              // buttonItem('assets/phone.svg', "Continue with Mobile", 25, () {}),
              // SizedBox(
              //   height: 15,
              // ),
              Text(
                "Or",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
              SizedBox(
                height: 15,
              ),
              textItem("Email...", _emailController, false),
              SizedBox(
                height: 15,
              ),
              textItem("Password..", _pwdController, true),
              SizedBox(
                height: 20,
              ),
              colorButton(),
              SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "If you already have an Account?",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (builder) => LoginPage()),
                          (route) => false);
                    },
                    child: Text(
                      " Sign In",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget buttonItem(
      String imagepath, String buttonname, double size, Function() onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(left: 40, right: 40),
        width: MediaQuery.of(context).size.width,
        height: 60,
        child: Card(
          color: Colors.black,
          elevation: 8,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
              side: BorderSide(
                width: 1,
                color: Colors.grey,
              )),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                imagepath,
                height: 25,
                width: 25,
              ),
              SizedBox(
                width: 35,
              ),
              Text(
                buttonname,
                style: TextStyle(color: Colors.white, fontSize: 17),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget colorButton() {
    return InkWell(
      onTap: () async {
        setstate() {
          circular = true;
        }

        try {
          // Attempt to create a new user account
          await firebaseAuth.createUserWithEmailAndPassword(
              email: _emailController.text, password: _pwdController.text);

          // If user creation is successful, set circular to true
          setState(() {
            circular = true;
          });

          // Navigate to the HeroPage
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (builder) => HeroPage()),
            (route) => false,
          );
        } catch (e) {
          // Error occurred during user creation, show error message
          String errorMessage = 'An error occurred during registration.';

          // Customize error message based on the type of error
          if (e is FirebaseAuthException) {
            switch (e.code) {
              case 'weak-password':
                errorMessage = 'The password provided is too weak.';
                break;
              case 'email-already-in-use':
                errorMessage = 'The account already exists for that email.';
                break;
              case 'invalid-email':
                errorMessage = 'The email address is invalid.';
                break;
              // Add more cases for other possible error codes
              default:
                errorMessage = 'An error occurred (${e.code}).';
                break;
            }
          }

          // Show snackbar with the customized error message
          final snackbar = SnackBar(content: Text(errorMessage));
          ScaffoldMessenger.of(context).showSnackBar(snackbar);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(left: 40, right: 40),
        width: MediaQuery.of(context).size.width,
        height: 60,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(colors: [
              Colors.orange, // Amber
              Colors.orangeAccent,
            ])),
        child: Center(
          child: circular
              ? CircularProgressIndicator()
              : Text(
                  "Sign Up",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                  ),
                ),
        ),
      ),
    );
  }

  Widget textItem(
      String LabelTExt, TextEditingController controller, bool obscureText) {
    return Container(
      margin: const EdgeInsets.only(left: 40, right: 40),
      width: MediaQuery.of(context).size.width,
      height: 55,
      child: TextFormField(
        obscureText: obscureText,
        controller: controller,
        style: TextStyle(
          fontSize: 17,
          color: Colors.white,
        ),
        decoration: InputDecoration(
          labelText: LabelTExt,
          labelStyle: TextStyle(
            fontSize: 17,
            color: Colors.white,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              width: 1.5,
              color: Colors.amber,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              width: 1,
              color: Colors.grey,
            ),
          ),
        ),
      ),
    );
  }
}
