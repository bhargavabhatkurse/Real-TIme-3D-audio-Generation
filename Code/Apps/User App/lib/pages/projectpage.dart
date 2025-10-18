import 'package:flutter/material.dart';

class ProjectPage extends StatefulWidget {
  const ProjectPage({super.key});

  @override
  State<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends State<ProjectPage> {
  final ScrollController controller = ScrollController();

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
            tag: 'projectText',
            child: TextButton(
              onPressed: () {},
              child: Text(
                'Project: Real-time 3D audio Generation',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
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
                    child: const Column(
                      children: [
                        Text(
                          'Purpose',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontFamily: 'Oswald',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Develop an app utilizing real-time audio processing to create a dynamic, immersive 3D audio environment by accurately positioning virtual sound sources within a defined virtual acoustic space, enhancing users\' spatial perception and overall auditory immersion through headphones.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontFamily: 'Oswald',
                          ),
                        ),
                        Text(
                          'Overview of the application',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontFamily: 'Oswald',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'The project aims to create a 3D audio simulation for headphones, providing users with an immersive experience. Cameras will detect the user\'s position within a designated scene, and audio will be dynamically rendered based on both the human\'s location in the physical environment and the virtual sound source\'s position. Users, equipped with headphones, will experience the rendered audio, aiming to accurately locate the virtual sound source within the physical scene. The project encompasses user and dashboard applications, showcasing a microservices architecture in the backend to support the simulation.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontFamily: 'Oswald',
                          ),
                        ),
                      ],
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
