import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AckPage extends StatefulWidget {
  const AckPage({super.key});

  @override
  State<AckPage> createState() => _AckPageState();
}

class _AckPageState extends State<AckPage> {
  final ScrollController controller = ScrollController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Set AppBar background to transparent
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
            tag: 'ackText',
            child: TextButton(
              onPressed: () {},
              child: Text(
                'Acknowledgements',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 35,
                  fontFamily: 'Roboto Slab',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Scrollbar(
                  controller: controller,
                  child: SingleChildScrollView(
                    controller: controller,
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'We extend our heartfelt gratitude to our esteemed Principal, Dr. M. S. Krupashankara, and the Head of the Computer Engineering Department, Dr. J. A. Laxminarayana, for their unwavering support and for generously providing us with access to essential hardware and technical equipment, which played a pivotal role in the successful completion of our project. A special acknowledgement is reserved for our Prof. Rachel Dhanaraj, whose invaluable guidance and unwavering encouragement were instrumental at every stage of our project development. Their expertise and consistent support significantly contributed to the project’s success. Furthermore, we would like to express our appreciation to the entire faculty of the Computer Department for their willingness to share their wealth of experience and offer constructive suggestions, enhancing the quality and scope of our project. Their collective efforts have undoubtedly contributed to the overall excellence of our work.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontFamily: 'Oswald',
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black,
                            Colors.black.withOpacity(0.7),
                            Colors.black.withOpacity(0.5),
                            Colors.black.withOpacity(0.3),
                            Colors.black.withOpacity(0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: IgnorePointer(
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.0),
                            Colors.black.withOpacity(0.3),
                            Colors.black.withOpacity(0.5),
                            Colors.black.withOpacity(0.7),
                            Colors.black,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
