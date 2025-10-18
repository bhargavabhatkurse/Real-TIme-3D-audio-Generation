import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:soundscape/pages/ackpage.dart';
import 'package:soundscape/pages/contributors.dart';
import 'package:soundscape/pages/projectpage.dart';
import 'package:soundscape/views/contact_view.dart';
import 'dart:math' as math;

import 'package:soundscape/views/documentation_view.dart';
import 'package:soundscape/views/project_view.dart';

class AboutUs extends StatefulWidget {
  const AboutUs({super.key});

  @override
  State<AboutUs> createState() => _AboutUsState();
}

class _AboutUsState extends State<AboutUs> {
  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
        extendBodyBehindAppBar: true,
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
        body: Stack(
          children: [
            Positioned(
                top: (screenHeight / 2) - (135),
                left: -130,
                child: Hero(
                  tag: 'redCircle',
                  child: Container(
                                width: 350,
                                height: 350,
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
                )),
            Positioned(
              top: (screenHeight / 2) - (400 / 2),
              left: -220,
              child: Hero(
                tag: 'gif',
                flightShuttleBuilder: (
                  BuildContext flightContext,
                  Animation<double> animation,
                  HeroFlightDirection flightDirection,
                  BuildContext fromHeroContext,
                  BuildContext toHeroContext,
                ) {
                  return RotationTransition(
                    child: Image.asset('assets/images/disc.gif'),
                    turns: Tween<double>(
                      begin: 0,
                      end: 3,
                    ).animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves
                            .easeInOut, // Adjust the curve for slower transition
                      ),
                    ),
                  );
                },
                child: Image.asset(
                  'assets/images/disc.gif',
                ),
                transitionOnUserGestures: true,
              ),
            ),
            Positioned(
              top: (screenHeight / 3),
              left: 120,
              child: Column(crossAxisAlignment: CrossAxisAlignment.end,children: [
                Hero(
                  tag: 'ackText',
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AckPage(),
                        ),
                      );
                    },
                    child: Text(
                      'Acknowledgements',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 25,
                        fontFamily: 'Roboto Slab',
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 30),
                Hero(
                  tag: 'contribText',
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ContributorsPage(),
                        ),
                      );
                    },
                    child: Text(
                      'Contributors',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 25,
                        fontFamily: 'Roboto Slab',
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 30),
                Hero(
                  tag: 'projectText',
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProjectPage(),
                        ),
                      );
                    },
                    child: Text(
                      'Project',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 25,
                        fontFamily: 'Roboto Slab',
                      ),
                    ),
                  ),
                ),
              ]),
            )
          ],
        ));
  }
}
