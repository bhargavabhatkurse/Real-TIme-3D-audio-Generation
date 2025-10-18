import 'package:flutter/material.dart';
import 'package:soundscape/constants/constant.dart';
import 'package:soundscape/pages/pdfpage.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:swipeable_button_view/swipeable_button_view.dart';

class DocumentationPage extends StatefulWidget {
  const DocumentationPage({Key? key}) : super(key: key);

  @override
  State<DocumentationPage> createState() => _DocumentationPageState();
}

class _DocumentationPageState extends State<DocumentationPage> {
  bool isFinished1 = false;
  bool isFinished2 = false;
  bool isFinished3 = false;
  bool isFinished4 = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: Colors.transparent,
        centerTitle: true,
      ),
      body: Container(
        child: Stack(
          children: [
            // Vinyl Disc Image
            Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 0.3,
              child: Hero(
                tag: 'vinyl_disc_hero_tag',
                child: Image.asset(
                  'assets/images/vinyl_disc.png',
                  fit: BoxFit.cover,
                ),
                transitionOnUserGestures: true,
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(40.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "DOCUMENTATIONS",
                    style: TextStyle(
                        fontSize: 35,
                        fontFamily: "Oswald",
                        color: Colors.amber),
                  ),
                  // Button 2
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.amber, width: 2.0),
                      borderRadius: BorderRadius.circular(
                          100.0), // Adjust the value as needed
                    ),
                    child: SwipeableButtonView(
                      buttonText: "RESEARCH PAPER",
                      buttonWidget: Container(
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.grey,
                        ),
                      ),
                      activeColor: Colors.black,
                      isFinished: isFinished2,
                      onWaitingProcess: () {
                        Future.delayed(Duration(seconds: 2), () {
                          setState(() {
                            isFinished2 = true;
                          });
                        });
                      },
                      onFinish: () async {
                        setState(() {
                          isFinished2 = false;
                        });

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PDFPage("RESEARCH PAPER",
                                "assets/pdf/research_paper.pdf"),
                          ),
                        );
                      },
                    ),
                  ),

                  SizedBox(height: 10.0),
                  // Button 3
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.amber, width: 2.0),
                      borderRadius: BorderRadius.circular(
                          100.0), // Adjust the value as needed
                    ),
                    child: SwipeableButtonView(
                      buttonText: "REPORT SEM7",
                      buttonWidget: Container(
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.grey,
                        ),
                      ),
                      activeColor: Colors.black,
                      isFinished: isFinished3,
                      onWaitingProcess: () {
                        Future.delayed(Duration(seconds: 2), () {
                          setState(() {
                            isFinished3 = true;
                          });
                        });
                      },
                      onFinish: () async {
                        setState(() {
                          isFinished3 = false;
                        });

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                PDFPage("REPORT SEM7", "assets/pdf/sem_7.pdf"),
                          ),
                        );
                      },
                    ),
                  ),

                  SizedBox(height: 10.0),
                  // Button 4
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.amber, width: 2.0),
                      borderRadius: BorderRadius.circular(
                          100.0), // Adjust the value as needed
                    ),
                    child: SwipeableButtonView(
                      buttonText: "REPORT SEM8",
                      buttonWidget: Container(
                        child: Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Colors.grey,
                        ),
                      ),
                      activeColor: Colors.black,
                      isFinished: isFinished4,
                      onWaitingProcess: () {
                        Future.delayed(Duration(seconds: 2), () {
                          setState(() {
                            isFinished4 = true;
                          });
                        });
                      },
                      onFinish: () async {
                        setState(() {
                          isFinished4 = false;
                        });
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                PDFPage("REPORT SEM8", "assets/pdf/sem_8.pdf"),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Function to launch URL
  Future<void> _launchURL(String url) async {
    // ignore: deprecated_member_use
    if (await canLaunch(url)) {
      await launch(url, forceSafariVC: false, forceWebView: false);
    } else {
      throw 'Could not launch $url';
    }
  }
}
