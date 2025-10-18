import 'dart:io';

import 'package:flutter/material.dart';
import 'package:scroll_snap_list/scroll_snap_list.dart';
import 'package:soundscape/Service/Auth_Service.dart';
import 'package:soundscape/pages/aboutus.dart';
import 'package:soundscape/pages/howtouse.dart';
import 'package:soundscape/pages/documentation.dart';
import 'package:soundscape/pages/roomsetup.dart';
import 'package:soundscape/pages/signup.dart';
import 'package:just_audio/just_audio.dart';
import 'package:soundscape/views/documentation_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:soundscape/data/hero_tag.dart';

class Product {
  final Widget imagePath;
  final String title;

  Product(this.imagePath, this.title);
}

class HeroPage extends StatefulWidget {
  const HeroPage({Key? key}) : super(key: key);

  @override
  State<HeroPage> createState() => _HeroPageState();
}

class _HeroPageState extends State<HeroPage> {
  @override
  void initState() {
    //checkLogin();
    super.initState();
  }

  int focusedIndex = 0;

  List<Product> productList = [
    Product(HowToUse(), 'GUIDELINES'),
    Product(RoomSetup(), 'SETUP'),
    Product(DocumentationPage(), 'DOCUMENTATION'),
    Product(AboutUs(), 'ABOUT US'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0.0,
        title: null, // Set title to null to remove the default title
        flexibleSpace: Center(
          child: Image.asset(
            'assets/images/soundscapename.png', // Replace with your image asset path
            fit: BoxFit.contain, // Adjust image fit as needed
            height: 40, // Adjust image height as needed
          ),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              AuthClass authClass = AuthClass();
              await authClass.logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => SignupPage(),
                ),
              );
            },
            icon: Icon(Icons.logout, color: Colors.orange.shade100),
          )
        ],
        leading: Center(
          child: Image.asset(
            'assets/images/soundscapeLogoNobg.png',
            height: 50,
            width: 50,
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.center,
        child: Container(
          child: Expanded(
            child: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/images/nightsky.jpg"),
                  fit: BoxFit.cover,
                ),
              ),
              child: Center(
                child: Container(
                  alignment: Alignment.center,
                  height: 250,
                  child: Center(
                    child: SizedBox(
                      height: 250,
                      child: ScrollSnapList(
                        focusOnItemTap: true,
                        onReachEnd: () {},
                        itemBuilder: _buildListItem,
                        itemCount: productList.length,
                        itemSize: 200,
                        curve: Curves.easeInSine,
                        onItemFocus: (index) {
                          setState(() {
                            focusedIndex = index;
                          });
                        },
                        dynamicItemSize: true,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListItem(BuildContext context, int index) {
    Product product = productList[index];
    return Card(
      color: Colors.transparent,
      child: ClipRRect(
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedCrossFade(
              duration: Duration(milliseconds: 200),
              firstChild: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Colors.amber, Colors.white],
                    stops: [0.5, 1.0],
                    center: Alignment.center,
                    radius: 20,
                  ),
                ),
              ),
              secondChild: Container(
                width: 0,
                height: 0,
                decoration: BoxDecoration(), // Empty BoxDecoration
              ),
              crossFadeState: focusedIndex == index
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
            ),
            Positioned(
              child: Container(
                width: 200,
                height: 200,
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      // PageRouteBuilder(
                      //   transitionDuration: Duration(seconds: 1),
                      //   reverseTransitionDuration: Duration(seconds: 1),
                      //   pageBuilder:
                      //       (context, animation, secondaryAnimation) {
                      //     final curvedAnimation = CurvedAnimation(
                      //       parent: animation,
                      //       curve: Interval(0, 0.5),
                      //     );
                      //     return FadeTransition(
                      //       opacity: curvedAnimation,
                      //       child: product.imagePath,
                      //     );
                      //   },
                      // ),
                      MaterialPageRoute(
                        builder: (context) => product.imagePath,
                      ),
                    );
                  },
                  child: Hero(
                    tag: 'vinyl_disc_hero_tag',
                    flightShuttleBuilder: (
                      BuildContext flightContext,
                      Animation<double> animation,
                      HeroFlightDirection flightDirection,
                      BuildContext fromHeroContext,
                      BuildContext toHeroContext,
                    ) {
                      return RotationTransition(
                        child: Image.asset('assets/images/vinyl_disc.png'),
                        turns: animation,
                      );
                    },
                    child: Image.asset(
                      'assets/images/vinyl_disc.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                width: 200,
                height: focusedIndex == index ? 50 : 200,
                decoration: BoxDecoration(
                  border: focusedIndex == index
                      ? null
                      : Border.all(
                          color: Colors.orange,
                          width: 3.0,
                        ),
                  color: focusedIndex == index
                      ? Colors.orange
                      : Colors.black.withOpacity(0.8),
                ),
                child: Center(
                  child: Text(
                    product.title,
                    style: TextStyle(
                      fontFamily: "Oswald",
                      color:
                          focusedIndex == index ? Colors.black : Colors.white,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
