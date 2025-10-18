import 'package:flutter/material.dart';

class ProjectView extends StatelessWidget {
  const ProjectView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10, left: 20, right: 80),
      child: Column(
        children: [
          SizedBox(
            height: 60,
          ),
          Text(
            "The project aims to create a 3D audio simulation for headphones, providing users with an immersive experience. Cameras will detect the user’s position within a designated scene, and audio will be dynamically rendered based on both the human’s location in the physical environment and the virtual sound source’s position. Users, equipped with headphones, will experience the rendered audio, aiming to accurately locate the virtual sound source within the physical scene. The project encompasses user and admin applications, showcasing a microservices architecture in the backend to support the simulation. ",
            style: TextStyle(
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
