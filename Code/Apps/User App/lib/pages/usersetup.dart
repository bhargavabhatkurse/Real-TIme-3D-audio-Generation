import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:soundscape/Service/firestore.dart';
import 'package:soundscape/pages/roomsetup.dart';
import 'package:soundscape/constants/constant.dart';

class UserSetupContent extends StatefulWidget {
  final List<bool> pageCompletionStatus;

  const UserSetupContent(this.pageCompletionStatus, {Key? key})
      : super(key: key);

  @override
  State<UserSetupContent> createState() => _UserSetupContentState();
}

class _UserSetupContentState extends State<UserSetupContent> {
  final UserDataService _firestoreService = UserDataService();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _hairTypeController = TextEditingController();
  final TextEditingController _genderController = TextEditingController();
  int setValue = 0;

  @override
  void initState() {
    super.initState();
    checkUserSetup();
    print("user ip:$ip");
  }

  void reloadPage() {
    setState(() {});
  }

  Future<void> checkUserSetup() async {
    DocumentSnapshot snapshot = await FirebaseFirestore.instance
        .collection('UsersData')
        .doc(FirebaseAuth.instance.currentUser?.email)
        .get();
    setState(() {
      setValue = snapshot.exists ? 1 : 0;
      if (setValue == 1) widget.pageCompletionStatus[1] = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return setValue == 1 ? DisplayUserData() : EnterUserData();
  }

  Future<http.Response> postUserCharacteristics(
      String ip, String gender, String hairType, String height) async {
    final url = Uri.parse(ip + '/user_characteristics/');
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };

    final body = jsonEncode({
      'sex': gender,
      'hairstyle': hairType,
      'description': height,
    });

    return await http.post(url, headers: headers, body: body);
  }

  SingleChildScrollView EnterUserData() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(80.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "USER",
                      style: TextStyle(
                        fontFamily: "Oswald",
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 35,
                      ),
                    ),
                    Text(
                      "CONFIGURATION",
                      style: TextStyle(
                        fontFamily: "Oswald",
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              textItem("DESCRIPTION", _heightController, false),
              const SizedBox(height: 10),
              textItem("HAIRSTYLE", _hairTypeController, false),
              const SizedBox(height: 10),
              textItem("SEX", _genderController, false),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () async {
                  if (_heightController.text.isEmpty ||
                      _hairTypeController.text.isEmpty ||
                      _genderController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please fill in all the fields.'),
                      ),
                    );
                  } else {
                    await _firestoreService.addUserData(
                      _heightController.text,
                      _hairTypeController.text,
                      _genderController.text,
                    );

                    //fastapi post request
                    final response = await postUserCharacteristics(
                      ip,
                      _genderController.text,
                      _hairTypeController.text,
                      _heightController.text,
                    );

                    Map<String, dynamic> responseBody =
                        jsonDecode(response.body);

                    if (response.statusCode == 200) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(responseBody['message']),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Failed to set the configuration.'),
                        ),
                      );
                    }
                    setState(() {
                      setValue = 1;
                      widget.pageCompletionStatus[1] = true;
                    });

                    reloadPage();
                    DisplayUserData();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  minimumSize: const Size(150, 50),
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  textStyle: const TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                child: Center(
                  child: const Text(
                    "SET THE CONFIGURATION",
                    style: TextStyle(fontFamily: "Oswald", color: Colors.black),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  StreamBuilder<DocumentSnapshot> DisplayUserData() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('UsersData')
          .doc(FirebaseAuth.instance.currentUser?.email)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(
            child: Text('No data found.'),
          );
        }

        var data = snapshot.data!.data();

        return Padding(
          padding: const EdgeInsets.all(80.0),
          child: Center(
            child: ListView(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        "USER",
                        style: TextStyle(
                          fontFamily: "Oswald",
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 35,
                        ),
                      ),
                      Text(
                        "CONFIGURATION",
                        style: TextStyle(
                          fontFamily: "Oswald",
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: ListTile(
                    tileColor: Colors.amber,
                    title: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontFamily: "Kalra",
                          color: Colors
                              .black, // You can customize the color if needed
                        ),
                        children: [
                          TextSpan(
                            text: 'DESCRIPTION \n',
                            style: const TextStyle(
                              fontSize: 18.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextSpan(
                            text:
                                '${(data as Map<String, dynamic>)?['Description']}',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ListTile(
                  tileColor: Colors.amber,
                  title: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontFamily: "Kalra",
                        color: Colors
                            .black, // You can customize the color if needed
                      ),
                      children: [
                        TextSpan(
                          text: 'HAIRSTYLE \n',
                          style: const TextStyle(
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: '${(data as Map<String, dynamic>)?['Hair']}',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ListTile(
                  tileColor: Colors.amber,
                  title: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        fontFamily: "Kalra",
                        color: Colors
                            .black, // You can customize the color if needed
                      ),
                      children: [
                        TextSpan(
                          text: 'SEX\n ',
                          style: const TextStyle(
                            fontSize: 18.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: '${(data as Map<String, dynamic>)?['Sex']}',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () async {
                    final response = await postUserCharacteristics(
                      ip,
                      data?['Sex'],
                      data?['Hair'],
                      data?['Description'],
                    );

                    Map<String, dynamic> responseBody =
                        jsonDecode(response.body);

                    if (response.statusCode == 200) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(responseBody['message']),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Failed to set the configuration.'),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    minimumSize: const Size(150, 50),
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    textStyle: const TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: Center(
                    child: const Text(
                      "SET THE CONFIGURATION",
                      style:
                          TextStyle(fontFamily: "Oswald", color: Colors.black),
                    ),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
