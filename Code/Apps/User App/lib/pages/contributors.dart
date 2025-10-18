import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:swipeable_button_view/swipeable_button_view.dart';

class ContributorsPage extends StatefulWidget {
  const ContributorsPage({Key? key}) : super(key: key);

  @override
  State<ContributorsPage> createState() => _ContributorsPageState();
}

class _ContributorsPageState extends State<ContributorsPage> {
  bool isFinished1 = false;
  bool isFinished2 = false;
  bool isFinished3 = false;
  bool isFinished4 = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor:
        Colors.transparent, // Set AppBar background to transparent
        elevation: 0.0, // Remove default shadow
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Column(
        children: [
          Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 0.62,
              child: Hero(
                tag: 'redCircle',
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [Colors.red, Colors.white],
                      stops: [0.5, 1.0],
                      center: Alignment.center,
                      radius: 20,
                    ),
                  ),
                ),
              )
          ),
          Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 0.12,
            child: Hero(
              tag: 'gif',
              child: Image.asset(
                'assets/images/disc.gif',
              ),
              transitionOnUserGestures: true,
            ),
          ),
          Hero(
            tag: 'contribText',
            child: TextButton(
              onPressed: () {},
              child: Text(
                'Contributors',
                style: TextStyle(
                  fontSize: 35, fontFamily: 'Roboto Slab', color: Colors.white, fontWeight: FontWeight.bold,),
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Button 1
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red, width: 3.0),
                    borderRadius:
                    BorderRadius.circular(100.0), // Adjust the value as needed
                  ),
                  child: SwipeableButtonView(
                    buttonText: "Bhargava Bhatkurse",
                    buttonWidget: Container(
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: Colors.grey,
                      ),
                    ),
                    activeColor: Colors.black,
                    isFinished: isFinished1,
                    onWaitingProcess: () {
                      Future.delayed(Duration(seconds: 2), () {
                        setState(() {
                          isFinished1 = true;
                        });
                      });
                    },
                    onFinish: () async {
                      setState(() {
                        isFinished1 = false;
                      });
                      _launchURL(
                          "https://github.com/bhargavabhatkurse");
                    },
                  ),
                ),
              ),

              SizedBox(height: 10.0),
              // Button 2
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red, width: 3.0),
                    borderRadius:
                    BorderRadius.circular(100.0), // Adjust the value as needed
                  ),
                  child: SwipeableButtonView(
                    buttonText: "Caymann Velingkar",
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
                      _launchURL(
                          "https://github.com/Kmann22");
                    },
                  ),
                ),
              ),

              SizedBox(height: 10.0),
              // Button 3
              SizedBox(height: 10.0),
              // Button 4
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.red, width: 3.0),
                    borderRadius:
                    BorderRadius.circular(100.0), // Adjust the value as needed
                  ),
                  child: SwipeableButtonView(
                    buttonText: "Misaal Raikar",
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
                      _launchURL(
                          "https://github.com/misaaaaal");
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Future<void> _launchURL(String url) async {
    // ignore: deprecated_member_use
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }
}