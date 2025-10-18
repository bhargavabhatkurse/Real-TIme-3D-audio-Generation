import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'dart:math';
import 'package:soundscape/constants/constant.dart';

class SoundContent extends StatefulWidget {
  @override
  State<SoundContent> createState() => _SoundContentState();
}

class _SoundContentState extends State<SoundContent>
    with TickerProviderStateMixin {
  final AudioPlayer _player = AudioPlayer();
  late AnimationController _controller;
  late Animation<double> _rotateDisk;
  late AnimationController _controllerSkew;
  late Animation<double> _skewDisk;

  Future<void> processAudio() async {
    await http.get(Uri.parse(ip + '/process_audio'));
  }

  // to avoid caching
  final baseUrl = ip + '/stream_audio'; // audio URL

  int dummy = 0;
  String get audioUrl => '$baseUrl?generation_count=$dummy';

  double playedSeconds = 0;
  double vinylDragValue = 0;
  bool isPlaying = false;
  Timer? _oneSecondTimer;

  @override
  void initState() {
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 5));
    _controllerSkew =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _skewDisk = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(curve: Curves.easeInOut, parent: _controllerSkew),
    );
    _rotateDisk = Tween<double>(begin: 0, end: 1).animate(_controller);
    _controllerSkew.forward();
    super.initState();
    _init();
  }

  void _pauseOrPlay(bool isPlaying) {
    if (isPlaying) {
      _controller.repeat();
      _oneSecondTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          playedSeconds++;
        });
      });
    } else {
      _controller.stop();
      _oneSecondTimer?.cancel();
    }
  }

  Future<void> _init() async {
    // Initialize the audio player
    // Listen to errors during playback.
    _player.playbackEventStream.listen((event) {},
        onError: (Object e, StackTrace stackTrace) {
      print('A stream error occurred: $e');
    });
  }

  Future<void> _fetchAndPlayAudioFromServer() async {
    try {
      await processAudio();
      // Fetch the audio from the server
      print("Playing audio from server");
      await _player.setUrl(audioUrl);
      await _player.play();
      _player.playerStateStream.listen((event) {
        if (event.processingState == ProcessingState.completed) {
          setState(() {
            dummy++; // Increase count to force a new URL for next playback | to avoid caching
          });

          // _fetchAndPlayAudioFromServer(); // Start playing again when playback completes
        }
      });
    } on PlayerException catch (e) {
      SnackBar(content: Text("Error loading audio source: $e"));
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final sizeVinylDisk = size.height * .42;
    return SingleChildScrollView(
      child: Center(
        child: Column(
          children: [
            // Image(image: AssetImage("assets/images/vinyldisc.png")),
            AnimatedBuilder(
              animation: _controllerSkew,
              builder: (context, child) {
                return Transform.scale(
                  scale: 1 + (.5 - _skewDisk.value * .5),
                  child: Transform(
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateX(-1 * _skewDisk.value),
                    alignment: Alignment.center,
                    child: child,
                  ),
                );
              },
              //----------------------------------------
              // Rotate Disk Animated Builder
              //----------------------------------------
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return GestureDetector(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(sizeVinylDisk),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.orangeAccent,
                            blurRadius: 100,
                            offset: Offset(0, 10),
                          )
                        ],
                      ),
                      child: Transform.rotate(
                        angle: (2 * pi) * _rotateDisk.value,
                        child: child,
                      ),
                    ),
                  );
                },
                //-------------------------
                // Disk Rotate animation
                //-------------------------
                child: Transform.rotate(
                  angle: pi * vinylDragValue,
                  child: TweenAnimationBuilder<double>(
                    curve: Curves.fastOutSlowIn,
                    duration: const Duration(milliseconds: 800),
                    tween: Tween(begin: 0, end: 1),
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: 1.5 - (.5 * value),
                        child: Transform.translate(
                          offset: Offset(0, -200 * (1 - value)),
                          child: Opacity(
                            opacity: value,
                            child: child,
                          ),
                        ),
                      );
                    },
                    child: Image(
                        image: AssetImage("assets/images/vinyl_disc.png")),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 20,
            ),
            ElevatedButton(
              onPressed: () {
                _fetchAndPlayAudioFromServer();
                isPlaying = true;
                _pauseOrPlay(isPlaying);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber[
                    700], // Use a darker shade of amber for better contrast
                shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(10.0)), // Rounded corners
                minimumSize: Size(
                    150, 50), // Set appropriate minimum size based on content
                padding: EdgeInsets.symmetric(
                    horizontal: 20.0), // Add some horizontal padding
                textStyle: TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold), // Adjust text style
              ),
              child: Text(
                "RENDER BINAURAL AUDIO",
                style:
                    TextStyle(color: Colors.white), // Maintain white text color
              ),
            ),
            SizedBox(
              height: 20,
            ),
            ElevatedButton(
              onPressed: () async {
                await _player.stop();
                isPlaying = false;
                _pauseOrPlay(isPlaying);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber[
                    700], // Use a darker shade of amber for better contrast
                shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(10.0)), // Rounded corners
                minimumSize: Size(
                    150, 50), // Set appropriate minimum size based on content
                padding: EdgeInsets.symmetric(
                    horizontal: 20.0), // Add some horizontal padding
                textStyle: TextStyle(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold), // Adjust text style
              ),
              child: Text(
                "STOP",
                style:
                    TextStyle(color: Colors.white), // Maintain white text color
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _player.dispose(); // Dispose of the audio player
    _controller.dispose();
    _controllerSkew.dispose();
    _oneSecondTimer?.cancel();
    super.dispose();
  }
}
