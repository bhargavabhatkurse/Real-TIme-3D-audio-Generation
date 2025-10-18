import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:soundscape/Service/Auth_Service.dart';
import 'package:soundscape/constants/constant.dart';
import 'package:soundscape/pages/aboutus.dart';
import 'package:soundscape/pages/documentation.dart';
import 'package:soundscape/pages/heropage.dart';
import 'package:soundscape/pages/signup.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Widget currentPage = SignupPage();
  AuthClass authClass = AuthClass();

  Future<void> fetchIpAddress() async {
    try {
      // Reference to the Firestore document
      DocumentReference documentReference = FirebaseFirestore.instance
          .collection('ip')
          .doc('n9IjGQkiMswLwAUCba66'); // Replace with your document ID

      // Fetch the document
      DocumentSnapshot documentSnapshot = await documentReference.get();

      // Extract the 'ip' field
      if (documentSnapshot.exists) {
        Map<String, dynamic> data =
            documentSnapshot.data() as Map<String, dynamic>;
        setState(() {
          ip = data['ip'] ?? 'IP not found';
        });
        print("Fetched IP: $ip");
      } else {
        print("Document does not exist");
      }
    } catch (e) {
      print("Error fetching IP: $e");
    }
  }

  // firebase_auth.FirebaseAuth firebaseAuth = firebase_auth.FirebaseAuth.instance;

  // void signup() async {
  //   try {
  //     await firebaseAuth.createUserWithEmailAndPassword(
  //         email: "hello@gmail.com", password: "123456");
  //   } catch (e) {
  //     print(e);
  //   }
  // }
  @override
  void initState() {
    // final player = AudioPlayer();
    // player.setAsset('assets/audios/bgm.m4a'); // Replace with your asset path
    // player.setLoopMode(LoopMode.all); // Enable looping

    //player.play();

    super.initState();
    fetchIpAddress();
    checkLogin();
  }

  void checkLogin() async {
    String? token = await authClass.getToken();
    if (token != null) {
      setState(() {
        currentPage = HeroPage();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.amber),
        useMaterial3: true,
      ),
      home: currentPage, //HeroPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
