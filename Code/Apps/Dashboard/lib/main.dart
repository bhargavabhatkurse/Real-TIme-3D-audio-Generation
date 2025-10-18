import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:soundscape_dashboard/const/constant.dart';
import 'package:soundscape_dashboard/pages/mainPage.dart';
import 'package:soundscape_dashboard/const/constant.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Future<void> _fetchIpFuture;

  Future<void> fetchIpAddress() async {
    try {
      // Reference to the Firestore document
      DocumentReference documentReference = FirebaseFirestore.instance
          .collection('ip')
          .doc('dashboardip'); // Replace with your document ID

      // Fetch the document
      DocumentSnapshot documentSnapshot = await documentReference.get();

      // Extract the 'ip' field
      if (documentSnapshot.exists) {
        Map<String, dynamic> data =
            documentSnapshot.data() as Map<String, dynamic>;
        setState(() {
          ipAddress = data['ipDash1'] ?? 'IP not found';
          ipAddress2 = data['ipDash2'] ?? 'IP not found';
        });
        print("Fetched IP: $ipAddress $ipAddress2");
      } else {
        print("Document does not exist");
      }
    } catch (e) {
      print("Fetched IP: $ipAddress $ipAddress2");
      print("Error fetching IP: $e");
    }
  }

  @override
  void initState() {
    _fetchIpFuture = fetchIpAddress();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SOUNDSCAPE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: backgroundColor,
        brightness: Brightness.dark,
      ),
      home: FutureBuilder<void>(
        future: _fetchIpFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            return const MainScreen();
          }
        },
      ),
    );
  }
}
