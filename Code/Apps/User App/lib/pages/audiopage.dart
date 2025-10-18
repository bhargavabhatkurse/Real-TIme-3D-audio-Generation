import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart'; // Import TickerProviderMixin from here
import 'package:just_audio/just_audio.dart';
import 'package:soundscape/constants/constant.dart';
import 'package:http/http.dart' as http;

List<String>? audio = ["silence", "dog", "doorbell", "cow", "hammer"];

class AudioPage extends StatefulWidget {
  final List<bool> pageCompletionStatus;

  const AudioPage(this.pageCompletionStatus, {Key? key}) : super(key: key);

  @override
  State<AudioPage> createState() => _AudioPageState();
}

class _AudioPageState extends State<AudioPage> with TickerProviderStateMixin {
  late AnimationController _controller1;
  late AnimationController _controller2;

  bool _isPlay1 = false;
  bool _isPlay2 = false;
  bool _isCombinedAudioPlaying = false; // Track combined audio state

  late final AudioPlayer _audioPlayer;

  String? _selectedAudio1;
  String? _selectedAudio2;

  void _handleAudioSelection1(String? newValue) {
    setState(() {
      _selectedAudio1 = newValue;
    });
  }

  void _handleAudioSelection2(String? newValue) {
    setState(() {
      _selectedAudio2 = newValue;
    });
  }

  void _handlePlayPressed(String? selectedValue) async {
    if (selectedValue != null) {
      // Use the selectedValue to play or stop the audio
      if (_audioPlayer.playing) {
        await _audioPlayer.stop();
      } else {
        print('Playing audio: $selectedValue');
        await _audioPlayer
            .setUrl(ip + "/stream_raw_audio/$selectedValue" + ".wav");
        await _audioPlayer.play();
      }
    }
  }

  @override
  void initState() {
    _controller1 = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    _controller2 = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );

    super.initState();

    _audioPlayer = AudioPlayer();
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.only(left: 40, right: 40, bottom: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "SELECT AUDIO",
                  style: TextStyle(
                    fontFamily: "Oswald",
                    color: Colors.amber,
                    fontWeight: FontWeight.bold,
                    fontSize: 40,
                  ),
                ),
                const SizedBox(height: 20),
                DropDownAudio(
                  audio: audio,
                  onChanged: _handleAudioSelection1,
                  isPlaying: _isPlay1,
                  onPlayPressed: () {
                    setState(() {
                      _isPlay1 = !_isPlay1;
                      if (_isPlay1) {
                        _controller1.forward();
                      } else {
                        _controller1.reverse();
                      }
                    });
                    _handlePlayPressed(_selectedAudio1);
                  },
                ),
                DropDownAudio(
                  audio: audio,
                  onChanged: _handleAudioSelection2,
                  isPlaying: _isPlay2,
                  onPlayPressed: () {
                    setState(() {
                      _isPlay2 = !_isPlay2;
                      if (_isPlay2) {
                        _controller2.forward();
                      } else {
                        _controller2.reverse();
                      }
                    });
                    _handlePlayPressed(_selectedAudio2);
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    setState(() {
                      // Toggle combined audio state
                      _isCombinedAudioPlaying = !_isCombinedAudioPlaying;
                      // Perform other actions if needed

                      widget.pageCompletionStatus[4] = true;
                      widget.pageCompletionStatus[3] = true;
                    });

                    if (_isCombinedAudioPlaying) {
                      // Fetch the selected audio values
                      String selectedAudio1 = _selectedAudio1 ?? "";
                      String selectedAudio2 = _selectedAudio2 ?? "";

                      String uri_string = "?source1=" +
                          selectedAudio1 +
                          ".wav" +
                          "&source2=" +
                          selectedAudio2 +
                          ".wav";

                      // set the audio sources via post request
                      var response = await http.post(
                        Uri.parse(ip + "/set_audio_sources" + uri_string),
                      );

                      if (response.statusCode == 200) {
                        print(jsonDecode(response.body)["message"]);
                      } else {
                        print("Failed to set audio sources");
                      }

                      await _audioPlayer
                          .setUrl(ip + "/combined_unprocessed_audio");
                      await _audioPlayer.play();
                    } else {
                      await _audioPlayer.stop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                    minimumSize: const Size(150, 50),
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    textStyle: const TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: Text(
                    _isCombinedAudioPlaying
                        ? "PAUSE COMBINED AUDIO"
                        : "PLAY COMBINED AUDIO",
                    style: const TextStyle(
                        fontFamily: "Oswald",
                        color: Colors.black,
                        fontSize: 28),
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

class DropDownAudio extends StatefulWidget {
  final List<String>? audio;
  final ValueChanged<String?> onChanged;
  final bool isPlaying;
  final VoidCallback? onPlayPressed;
  final int maxDisplayedItems; // Added: Maximum number of items to display

  const DropDownAudio({
    required this.audio,
    required this.onChanged,
    required this.isPlaying,
    required this.onPlayPressed,
    this.maxDisplayedItems = 5, // Default to show 5 items
  });

  @override
  State<DropDownAudio> createState() => _DropDownAudioState();
}

class _DropDownAudioState extends State<DropDownAudio> {
  String? _selectedValue;
  bool _showAll = false; // Added: Flag to track "Show All" state

  @override
  void initState() {
    _selectedValue = null;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    List<String> displayedAudio = _showAll
        ? widget.audio!
        : widget.audio!.sublist(0, widget.maxDisplayedItems);

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        height: 55,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            width: 1,
            color: Colors.grey,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                flex: 9,
                child: DropdownButton<String>(
                  value: _selectedValue,
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedValue = newValue;
                    });
                    widget.onChanged(newValue);
                  },
                  underline: const SizedBox(),
                  icon: const Icon(Icons.arrow_drop_down),
                  iconSize: 32,
                  isExpanded: true,
                  hint: const Text(
                    'Select the Audio',
                    style: TextStyle(fontSize: 17, color: Colors.white),
                  ),
                  style: const TextStyle(fontSize: 17, color: Colors.black),
                  selectedItemBuilder: (BuildContext context) {
                    return displayedAudio.map<Widget>((String value) {
                      return SizedBox(
                        height: 10,
                        child: Center(
                          child: Text(
                            value,
                            style: const TextStyle(
                              fontSize: 17,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }).toList();
                  },
                  items: displayedAudio
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ),
              Flexible(
                flex: 1,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: widget.onPlayPressed,
                      child: AnimatedIcon(
                        icon: AnimatedIcons.play_pause,
                        color: Colors.amber,
                        progress: widget.isPlaying
                            ? AlwaysStoppedAnimation<double>(1)
                            : AlwaysStoppedAnimation<double>(0),
                      ),
                    ),
                    if (widget.audio!.length > widget.maxDisplayedItems)
                      IconButton(
                        icon: Icon(_showAll
                            ? Icons.arrow_upward
                            : Icons.arrow_downward),
                        onPressed: () {
                          setState(() {
                            _showAll = !_showAll;
                          });
                        },
                        iconSize: 18,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
