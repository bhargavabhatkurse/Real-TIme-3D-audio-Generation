import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:soundscape/data/hero_tag.dart';
// can add lazy loader here

class HowToUse extends StatelessWidget {
  const HowToUse({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0.0,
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
      body: SingleChildScrollView(
        child: Container(
          color: Colors.black,
          child: Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.bottomCenter,
                  heightFactor: 0.52,
                  child: Hero(
                    tag: 'vinyl_disc_hero_tag',
                    child: Image.asset(
                      'assets/images/vinyl_disc.png',
                      fit: BoxFit.cover,
                    ),
                    transitionOnUserGestures: true,
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(
                    top: 40,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'REQUIREMENTS',
                          style: TextStyle(
                            color: Colors.amber,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'Before running the application, ensure that the following servers are running:\n\n'
                          '1) Redis server acting as a broker.\n'
                          '2) Audio server.\n'
                          '3) Redis backend server to support broker messenger functionalities.\n'
                          '4) Two head pose estimation servers using two cameras.\n'
                          '5) Video streaming server.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'LIMITATIONS',
                          style: TextStyle(
                            color: Colors.amber,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Center(
                          child: Column(
                            children: [
                              Text('Limitation of Headpose\n',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber,
                                    fontSize: 20,
                                  )),
                              Text(
                                  '• The headpose estimation may not be very accurate due to low camera sensitivity.\n',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontSize: 16,
                                  )),
                              Text('Limitation of HRTF\n',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber,
                                    fontSize: 20,
                                  )),
                              Text(
                                  '• Inter-aural phase differences are particularly affected by head size due to variations in ear separation.\n'
                                  '• The Cone of Confusion problem is addressed through head movement and perceptual distinctions.\n'
                                  '• Dependence on head and pinnae size and orientation.\n\n',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontSize: 16,
                                  )),
                              Text('Limitation of HRIR dataset\n',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber,
                                    fontSize: 20,
                                  )),
                              Text(
                                '• Sound source should be placed at a distance of a minimum of 2 meters (due to the limitation of HRIR datasets as it is measured at 1.95m).\n'
                                '• Since the HRIR dataset doesn’t contain IR at all points, an approximation of the nearest point will be used.\n'
                                '• The HRIR dataset contains points for the elevation 45 degrees below the head and 90 degrees on top of the head.\n'
                                '• Current spatial audio methods, such as by convolution using HRTF, suffer from jagged frequency responses, resulting in an unnatural sound. This limits immersive experiences.',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
