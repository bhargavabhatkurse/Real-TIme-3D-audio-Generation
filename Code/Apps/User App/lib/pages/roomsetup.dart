import 'package:flutter/material.dart';
import 'package:soundscape/pages/audiopage.dart';
import 'package:soundscape/pages/canvas.dart';
import 'package:soundscape/pages/roomsetupcontent.dart';
import 'package:soundscape/pages/soundsetup.dart';
import 'package:soundscape/pages/usersetup.dart';

class RoomSetup extends StatefulWidget {
  const RoomSetup({Key? key}) : super(key: key);

  @override
  State<RoomSetup> createState() => _RoomSetupState();
}

class _RoomSetupState extends State<RoomSetup> {
  int _selectedIndex = 0;
  late List<bool> _pageCompletionStatus;

  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pageCompletionStatus = [true, false, false, false, false];
    _pages = <Widget>[
      UserSetupContent(_pageCompletionStatus),
      RoomSetupContent(_pageCompletionStatus),
      AudioPage(_pageCompletionStatus),
      CanvasDrag(),
      SoundContent(),
    ];
  }

  void _onItemTapped(int index, BuildContext context) {
    if (_pageCompletionStatus[index]) {
      setState(() {
        _selectedIndex = index;
      });
    } else {
      // Show a snackbar or any other feedback to inform the user to complete the current page first
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('Please complete all the previous pages before navigating.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (BuildContext context) {
        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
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
            actions: [
              IconButton(
                icon: Icon(
                  Icons.info,
                  color: Colors.white,
                ),
                onPressed: () {
                  String instruction;
                  switch (_selectedIndex) {
                    case 0:
                      instruction =
                          'In the user configuration section, users are required to specify their gender, hairstyle (which can be long, short, or a combination like very long, very short, or little short), and description (such as wearing glasses, being tall, or having hair that covers the ears). Once these settings are saved, they cannot be modified.';
                      break;
                    case 1:
                      instruction =
                          'In this section, users are required to configure all room parameters listed below. They can save the room configuration for future use or set a new configuration. For more realistic sound, users have the option to use ray tracing with more than 10,000 rays (the default), albeit at the cost of longer processing times.';
                      break;
                    case 4:
                      instruction =
                          'After clicking "Render Audio," the audio will be continuously rendered for a set duration. Subsequently, processing will restart based on the current user head pose estimation. To stop, click "Stop."';
                      break;
                    case 2:
                      instruction =
                          'In this section, users can configure sound sources and listen to the unprocessed combined sounds. This allows them to later compare it with the processed audio to achieve accurate spatialization of the sound. The sound sources can be modified at a later time.';
                      break;
                    case 3:
                      instruction = 'On the given Canvas, users can drag the sound sources and the user\'s icon to adjust their positions. The distance between the sound source and the user must be greater than 2 meters. Once the sound sources are placed, click "Save" to save the configuration.';
                      break;
                    default:
                      instruction = 'No instructions available';
                  }
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('Instructions'),
                      content: Text(instruction),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: Text('OK'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          body: _pages.elementAt(_selectedIndex),
          bottomNavigationBar: BottomNavigationBar(
            backgroundColor: Colors.black,
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.grey,
            currentIndex: _selectedIndex,
            onTap: (index) => _onItemTapped(index, context),
            items: <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                backgroundColor: Colors.black,
                label: 'User',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.roofing),
                backgroundColor: Colors.black,
                label: 'Room',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.surround_sound),
                backgroundColor: Colors.black,
                label: 'Sound Setup',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.brush_outlined),
                backgroundColor: Colors.black,
                label: 'Canvas',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.audiotrack),
                backgroundColor: Colors.black,
                label: 'Generated Audio',
              ),
            ],
          ),
        );
      },
    );
  }
}

Widget textItem(
  String labelText,
  TextEditingController controller,
  bool obscureText,
) {
  return Container(
    height: 55,
    margin: EdgeInsets.symmetric(vertical: 8.0), // Added margin for spacing
    child: TextFormField(
      obscureText: obscureText,
      controller: controller,
      style: TextStyle(
        fontFamily: "Karla",
        fontSize: 17,
        color: Colors.white,
      ),
      decoration: InputDecoration(
        labelText: labelText,
        labelStyle: TextStyle(
          fontSize: 17,
          color: Colors.amber.shade100,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            width: 1.5,
            color: Colors.amber,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(
            width: 1,
            color: Colors.amber.shade100,
          ),
        ),
      ),
    ),
  );
}
