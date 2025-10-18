import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerScreen extends StatefulWidget {
  @override
  _VideoPlayerScreenState createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller1;
  late VideoPlayerController _controller2;
  late VideoPlayerController _controller3;

  @override
  void initState() {
    super.initState();
    _controller1 = VideoPlayerController.network(
      'http://192.168.0.102:8000/cam1',
    )..initialize().then((_) {
        setState(() {});
      });
    _controller2 = VideoPlayerController.network(
      'http://192.168.0.102:8000/cam2',
    )..initialize().then((_) {
        setState(() {});
      });
    _controller3 = VideoPlayerController.network(
      'http://192.168.0.102:8000/cam3',
    )..initialize().then((_) {
        setState(() {});
      });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        title: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 16, // Adjust the radius as needed
              backgroundImage: AssetImage('assets/images/soundscapeLogo.png'),
            ),
            SizedBox(width: 8), // Adjust the width as needed for spacing
            Image(
              image: AssetImage('assets/images/soundscapename.png'),
              //fit: BoxFit.contain, // Adjust image fit as needed
              height: 30,
            ),
            SizedBox(
              width: 10,
            ),
            Image(
              image: AssetImage('assets/images/dashboard_text.png'),
              //fit: BoxFit.contain, // Adjust image fit as needed
              height: 30,
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildVideoStreamBox('VIDEOSTREAM 1', _controller1),
          _buildVideoStreamBox('VIDEOSTREAM 2', _controller2),
          _buildVideoStreamBox('VIDEOSTREAM 3', _controller3),
        ],
      ),
    );
  }

  Widget _buildVideoStreamBox(
      String caption, VideoPlayerController controller) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            caption,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.black,
              width: 2,
            ),
          ),
          child: controller.value.isInitialized
              ? AspectRatio(
                  aspectRatio: controller.value.aspectRatio,
                  child: VideoPlayer(controller),
                )
              : CircularProgressIndicator(),
        ),
      ],
    );
  }

  @override
  void dispose() {
    super.dispose();
    _controller1.dispose();
    _controller2.dispose();
    _controller3.dispose();
  }
}
