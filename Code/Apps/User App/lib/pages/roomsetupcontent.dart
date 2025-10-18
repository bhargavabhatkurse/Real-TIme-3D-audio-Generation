import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:soundscape/Service/firestore.dart';
import 'package:soundscape/pages/roomsetup.dart';
import 'package:http/http.dart' as http;
import 'package:soundscape/constants/constant.dart';

//Check where it is used?
String? ConfigurationName;
Map<String, String> surfaceTypes = {
  'hard_surface':
      'Walls, hard surfaces average (brick walls, plaster, hard floors, etc.)',
  'brickwork': 'Walls, rendered brickwork',
  'rough_concrete': 'Rough concrete',
  'unpainted_concrete': 'Smooth unpainted concrete',
  'rough_lime_wash': 'Rough lime wash',
  'smooth_brickwork_flush_pointing':
      'Smooth brickwork with flush pointing, painted',
  'smooth_brickwork_10mm_pointing':
      'Smooth brickwork, 10 mm deep pointing, pit sand mortar',
  'brick_wall_rough': 'Brick wall, stuccoed with a rough finish',
  'ceramic_tiles': 'Ceramic tiles with a smooth surface',
  'limestone_wall': 'Limestone walls',
  'reverb_chamber': 'Reverberation chamber walls',
  'concrete_floor': 'Concrete floor',
  'marble_floor': 'Marble floor',
};

UserDataService roomDataService = UserDataService();
int setRoomValue = 0;

class RoomSetupContent extends StatefulWidget {
  final List<bool> pageCompletionStatus;

  const RoomSetupContent(this.pageCompletionStatus, {Key? key})
      : super(key: key);
  @override
  _RoomSetupContentState createState() => _RoomSetupContentState();
}

class _RoomSetupContentState extends State<RoomSetupContent> {
  String? configurationName;
  double? width = 0;
  double? height = 0;
  double? length = 0;
  String? selectedCeil;
  String? selectedFloor;
  String? selectedEast;
  String? selectedWest;
  String? selectedNorth;
  String? selectedSouth;
  bool? _isAbsorption = false;
  bool? _isRayTracing = false;
  double temperature = 0;
  double humidity = 0;
  double? rayNumber = 0;
  @override
  void initState() {
    super.initState();
    roomDataService.userdata
        .doc(FirebaseAuth.instance.currentUser?.email)
        .collection("RoomConfiguration")
        .get()
        .then((querySnapshot) {
      if (querySnapshot.size == 0) {
        // Collection is empty
        EnterData();
      } else {
        printCollectionData();
      }
    }).catchError((error) {
      // Handle error
      print("Error checking collection: $error");
    });
  }

  void reloadPage() {
    setState(() {});
  }

  String? _selectedCeil;
  String? _selectedFloor;
  String? _selectedEast;
  String? _selectedWest;
  String? _selectedNorth;
  String? _selectedSouth;

  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _lengthController = TextEditingController();
  final TextEditingController _rayNumberController = TextEditingController();
  final TextEditingController _numberofReflection = TextEditingController();
  final TextEditingController _configurationName = TextEditingController();

  void printCollectionData() async {
    try {
      var querySnapshot = await roomDataService.userdata
          .doc(FirebaseAuth.instance.currentUser?.email)
          .collection("RoomConfiguration")
          .get();

      if (querySnapshot.docs.isEmpty) {
        print("Collection is empty");
        return;
      }

      List<String> documentIds = [];

// Iterate over the documents and store their IDs
      for (var doc in querySnapshot.docs) {
        documentIds.add(doc.id);
      }

// Now you can use the documentIds list to populate the dropdown items
      String? selectedValue;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.amber.shade100,
          content: DropdownButton<String>(
            value: selectedValue,
            onChanged: (value) {
              setState(() {
                selectedValue = value; // Update the selected value
              });
              // Handle dropdown value change
            },
            items: documentIds.map((String id) {
              return DropdownMenuItem<String>(
                value: id,
                child: Text(
                  id,
                  style: TextStyle(
                    color: Colors.black, // Set text color
                  ),
                ),
              );
            }).toList(),
          ),
          actions: [
            Center(
              child: ElevatedButton(
                onPressed: () {
                  ConfigurationName = selectedValue!;
                  Navigator.of(context).pop(); // Close the dialog
                  //dataDisplay(context, selectedValue);
                  setState(() {
                    setRoomValue = 1;
                    widget.pageCompletionStatus[2] = true;
                  });

                  //print(selectedValue);
                  // Perform actions when a configuration is selected
                },
                style: ButtonStyle(
                  backgroundColor:
                      MaterialStateProperty.all<Color>(Colors.amber),
                ),
                child: Text(
                  "Load Previous Configuration",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
            SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close the dialog
                  setState(() {
                    setRoomValue = 0;
                  });
                  //print(selectedValue);
                  // Perform actions when a configuration is selected
                },
                style: ButtonStyle(
                  backgroundColor:
                      MaterialStateProperty.all<Color>(Colors.amber),
                ),
                child: Text(
                  "Enter New Configuration",
                  style: TextStyle(color: Colors.black),
                ),
              ),
            )
          ],
        ),
      );

      // // Iterate over the documents and print their data
      // for (var doc in querySnapshot.docs) {
      //   var data = doc.data() as Map<String, dynamic>;
      //   print("Document ID: ${doc.id}");
      //   print("Data: $data");
      // }
    } catch (error) {
      print("Error fetching collection data: $error");
    }
  }

  void setRoomData_newData() async {
    Map<String, dynamic> roomData = {
      'room': {
        'width': int.parse(_widthController.text),
        'length': int.parse(_lengthController.text),
        'ceiling': _selectedCeil!,
        'floor': _selectedFloor!,
        'east': _selectedEast!,
        'west': _selectedWest!,
        'north': _selectedNorth!,
        'south': _selectedSouth!,
        'reflection_order': int.parse(_numberofReflection.text),
        'isabsorption': _isAbsorption!,
        'israytracing': _isRayTracing!,
        'no_of_rays': int.parse(_rayNumberController.text),
        'temperature': temperature.toInt(),
        'humidity': humidity.toInt(),
      }
    };
    var jsondata = jsonEncode(roomData);
    var url = Uri.parse(ip + '/room_initialisation');
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    var response = await http.post(url, headers: headers, body: jsondata);

    if (response.statusCode == 200) {
      // Handle success response
      SnackBar(
        content: Text('Data successfully set for room'),
      );
    } else {
      // Handle error response
      SnackBar(
        content: Text('Failed to set data for room'),
      );
    }
  }

  void setRoomData_fetchedData(var data) async {
    Map<String, dynamic> roomData = {
      'room': {
        'width': int.parse(data['RoomWidth']),
        'length': int.parse(data['RoomLength']),
        'ceiling': data['SelectedCeil'],
        'floor': data['SelectedFloor'],
        'east': data['SelectedEast'],
        'west': data['SelectedWest'],
        'north': data['SelectedNorth'],
        'south': data['SelectedSouth'],
        'reflection_order': int.parse(data['NumberOfReflections']),
        'isabsorption': data['Absorption'],
        'israytracing': data['RayTracing'],
        'no_of_rays': int.parse(data['RayNumber']),
        'temperature': data['Temperature'],
        'humidity': data['Humidity'],
      }
    };
    var jsondata = jsonEncode(roomData);
    var url = Uri.parse(ip + '/room_initialisation');
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    var response = await http.post(url, headers: headers, body: jsondata);

    if (response.statusCode == 200) {
      // Handle success response
      SnackBar(
        content: Text('Data successfully set for room'),
      );
    } else {
      // Handle error response
      SnackBar(
        content: Text('Failed to set data for room'),
      );
    }
  }

  void openNoteBox() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.amber.shade100,
        content: Container(
          // Wrap the TextField with a Container
          child: TextField(
            controller: _configurationName,
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              ConfigurationName = _configurationName.text;

              UserDataService roomDataService = UserDataService();
              roomDataService.addRoomData(
                _configurationName.text,
                _widthController.text,
                _lengthController.text,
                _selectedCeil!,
                _selectedFloor!,
                _selectedEast!,
                _selectedWest!,
                _selectedNorth!,
                _selectedSouth!,
                _isRayTracing!,
                _isAbsorption!,
                _numberofReflection.text,
                temperature.toInt(),
                humidity.toInt(),
                _rayNumberController.text,
              );

              setRoomData_newData();

              Navigator.of(context).pop();
              reloadPage();
              DisplayData();
            },
            child: Text(
              "Set name for the Configuration",
              selectionColor: Colors.black,
            ),
            style: ButtonStyle(
              backgroundColor: MaterialStateProperty.all<Color>(Colors.amber),
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    reloadPage();
    if (setRoomValue == 0) {
      return EnterData();
    } else {
      return DisplayData();
    }
  }

  SingleChildScrollView EnterData() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "ROOM CONFIGURATION",
              style: TextStyle(
                color: Colors.white,
                fontFamily: "Oswald",
                fontWeight: FontWeight.bold,
                fontSize: 35,
              ),
            ),
            textItem("Enter Room Width", _widthController, false),
            SizedBox(height: 10),
            textItem("Enter Room Length", _lengthController, false),
            SizedBox(height: 30),
            Text(
              "WALL CONFIGURATION",
              style: TextStyle(
                fontFamily: "Oswald",
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 35,
              ),
            ),
            Text(
              "Enter the type of Ceiling",
              style: TextStyle(
                fontSize: 15,
                color: Colors.amber.shade100, // Adjust opacity for hint text
              ),
            ),
            DropDown(_selectedCeil, (String? newValue) {
              setState(() {
                _selectedCeil = newValue;
              });
            }),
            SizedBox(height: 20),
            Text(
              "Enter the type of Floor",
              style: TextStyle(
                fontSize: 15,
                color: Colors.amber.shade100, // Adjust opacity for hint text
              ),
            ),
            DropDown(_selectedFloor, (String? newValue) {
              setState(() {
                _selectedFloor = newValue;
              });
            }),
            SizedBox(height: 10),
            Text(
              "Enter the type of East Wall",
              style: TextStyle(
                fontSize: 15,
                color: Colors.amber.shade100, // Adjust opacity for hint text
              ),
            ),
            DropDown(_selectedEast, (String? newValue) {
              setState(() {
                _selectedEast = newValue;
              });
            }),
            SizedBox(height: 10),
            Text(
              "Enter the type of West Wall",
              style: TextStyle(
                fontSize: 15,
                color: Colors.amber.shade100, // Adjust opacity for hint text
              ),
            ),
            DropDown(_selectedWest, (String? newValue) {
              setState(() {
                _selectedWest = newValue;
              });
            }),
            SizedBox(height: 10),
            Text(
              "Enter the type of South Wall",
              style: TextStyle(
                fontSize: 15,
                color: Colors.amber.shade100, // Adjust opacity for hint text
              ),
            ),
            DropDown(_selectedSouth, (String? newValue) {
              setState(() {
                _selectedSouth = newValue;
              });
            }),
            SizedBox(height: 10),
            Text(
              "Enter the type of North Wall",
              style: TextStyle(
                fontSize: 15,
                color: Colors.amber.shade100, // Adjust opacity for hint text
              ),
            ),
            DropDown(_selectedNorth, (String? newValue) {
              setState(() {
                _selectedNorth = newValue;
              });
            }),
            SizedBox(height: 10),
            textItem(
                "Enter the number of Reflections", _numberofReflection, false),
            SizedBox(height: 10),
            SliderTheme(
              data: SliderThemeData(
                thumbColor: Colors.amber,
                trackHeight: 10,
                thumbShape: RoundSliderThumbShape(enabledThumbRadius: 15),
                overlayShape: RoundSliderOverlayShape(overlayRadius: 30),
                activeTickMarkColor: Colors.transparent,
                inactiveTickMarkColor: Colors.transparent,
              ),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Temparature",
                      style: TextStyle(
                        fontSize: 17,
                        color: Colors
                            .amber.shade100, // Adjust opacity for hint text
                      ),
                    ),
                    SizedBox(
                      width: 250,
                      child: Slider(
                        value: temperature,
                        activeColor: Colors.amber,
                        inactiveColor: Colors.amber.shade100,
                        label: temperature.round().toString(),
                        onChanged: (value) {
                          setState(() {
                            temperature = value;
                          });
                        },
                        min: 0,
                        max: 100,
                        divisions: 100,
                      ),
                    )
                  ]),
            ),
            SizedBox(height: 10),
            SliderTheme(
              data: SliderThemeData(
                thumbColor: Colors.amber,
                trackHeight: 10,
                thumbShape: RoundSliderThumbShape(enabledThumbRadius: 15),
                overlayShape: RoundSliderOverlayShape(overlayRadius: 30),
                activeTickMarkColor: Colors.transparent,
                inactiveTickMarkColor: Colors.transparent,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Humidity",
                    style: TextStyle(
                      fontSize: 17,
                      color:
                          Colors.amber.shade100, // Adjust opacity for hint text
                    ),
                  ),
                  SizedBox(
                    width: 250,
                    child: Slider(
                      value: humidity,
                      activeColor: Colors.amber,
                      inactiveColor: Colors.amber.shade100,
                      label: humidity.round().toString(),
                      onChanged: (value) {
                        setState(() {
                          humidity = value;
                        });
                      },
                      min: 0,
                      max: 100,
                      divisions: 100,
                    ),
                  )
                ],
              ),
            ),
            SizedBox(height: 10),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Checkbox(
                      value: _isAbsorption,
                      onChanged: (value) {
                        setState(() {
                          _isAbsorption = value;
                        });
                      },
                    ),
                    Text(
                      "Air Absorption",
                      style: TextStyle(
                        fontSize: 17,
                        color: Colors
                            .amber.shade100, // Adjust opacity for hint text
                      ),
                    ),
                  ]),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Checkbox(
                      value: _isRayTracing,
                      onChanged: (value) {
                        setState(() {
                          _isRayTracing = value;
                        });
                      },
                    ),
                    Text(
                      "Ray Tracing",
                      style: TextStyle(
                        fontSize: 17,
                        color: Colors
                            .amber.shade100, // Adjust opacity for hint text
                      ),
                    ),
                  ]),
                ],
              ),
            ),
            textItem("Enter the number of Rays", _rayNumberController, false),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                if (_widthController.text.isEmpty ||
                    _lengthController.text.isEmpty ||
                    _selectedCeil == null ||
                    _selectedFloor == null ||
                    _selectedEast == null ||
                    _selectedWest == null ||
                    _selectedNorth == null ||
                    _selectedSouth == null ||
                    _isAbsorption == null ||
                    _isRayTracing == null ||
                    _numberofReflection.text.isEmpty ||
                    _rayNumberController.text.isEmpty) {
                  // If any field is empty, show a snackbar indicating the missing fields
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Please fill in all fields.'),
                    ),
                  );
                } else {
                  // If all fields are filled, proceed

                  openNoteBox();
                  setState(() {
                    setRoomValue = 1;
                    widget.pageCompletionStatus[2] = true;
                  });
                  reloadPage();
                  DisplayData();
                }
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
                "SET THE CONFIGURATION",
                style: TextStyle(
                    fontSize: 20,
                    color: Colors.black), // Maintain white text color
              ),
            )
          ],
        ),
      ),
    );
  }

  StreamBuilder<DocumentSnapshot> DisplayData() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('UsersData')
          .doc(FirebaseAuth.instance.currentUser?.email)
          .collection('RoomConfiguration')
          .doc(ConfigurationName)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(), // Loading indicator
          );
        }
        if (!snapshot.hasData) {
          print(ConfigurationName);
          return Center(
            child: Text('No data found.'), // No data message
          );
        }
        // Extract data from snapshot
        var data = snapshot.data!.data();

        //set data for fastapi
        setRoomData_fetchedData(data);

        if (data == null) {
          print(ConfigurationName);
          return Center(
            child: Text('No data found 2.'), // No data message
          );
        }
        // Set configurationName
        configurationName = (data as Map)['$ConfigurationName'];
        // Display data using ListTile or any other widget
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: ListView(
              children: [
                Center(
                  child: Text(
                    "ROOM CONFIGURATION: \n${ConfigurationName?.toUpperCase()}",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.amber,
                      fontFamily: "Oswald",
                      fontWeight: FontWeight.bold,
                      fontSize: 35,
                    ),
                  ),
                ),
                buildStyledListTile('Room Width', '${data['RoomWidth']}',
                    surfaceTypes, context),
                SizedBox(height: 10),
                buildStyledListTile('Room Length', '${data['RoomLength']}',
                    surfaceTypes, context),
                SizedBox(height: 10),
                buildStyledListTile(
                    'Selected Ceiling',
                    '${surfaceTypes[data['SelectedCeil']]}',
                    surfaceTypes,
                    context),
                SizedBox(height: 10),
                buildStyledListTile(
                    'Selected East',
                    '${surfaceTypes[data['SelectedEast']]}',
                    surfaceTypes,
                    context),
                SizedBox(height: 10),
                buildStyledListTile(
                    'Selected West',
                    '${surfaceTypes[data['SelectedWest']]}',
                    surfaceTypes,
                    context),
                SizedBox(height: 10),
                buildStyledListTile(
                    'Selected North',
                    '${surfaceTypes[data['SelectedNorth']]}',
                    surfaceTypes,
                    context),
                SizedBox(height: 10),
                buildStyledListTile(
                    'Selected South',
                    '${surfaceTypes[data['SelectedSouth']]}',
                    surfaceTypes,
                    context),
                SizedBox(height: 10),
                buildStyledListTile('Ray Tracing', '${data['RayTracing']}',
                    surfaceTypes, context),
                SizedBox(height: 10),
                buildStyledListTile('Absorption', '${data['Absorption']}',
                    surfaceTypes, context),
                SizedBox(height: 10),
                buildStyledListTile('Number of Reflections',
                    '${data['NumberOfReflections']}', surfaceTypes, context),
                SizedBox(height: 10),
                buildStyledListTile('Temperature', '${data['Temperature']}',
                    surfaceTypes, context),
                SizedBox(height: 10),
                buildStyledListTile(
                    'Humidity', '${data['Humidity']}', surfaceTypes, context),
                SizedBox(height: 10),
                buildStyledListTile('Number of Tracing Rays',
                    '${data['RayNumber']}', surfaceTypes, context),
              ],
            ),
          ),
        );
      },
    );
  }
}

Widget buildStyledListTile(String title, String value,
    Map<dynamic, String> surfaceTypes, BuildContext context) {
  return ListTile(
    tileColor: Colors.amber,
    title: RichText(
      text: TextSpan(
        style: DefaultTextStyle.of(context)
            .style
            .copyWith(fontSize: 17), // Adjust the font size as needed
        children: [
          TextSpan(
            text: title.split(':')[0] + ': ',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          TextSpan(
            text: '$value',
          ),
        ],
      ),
    ),
  );
}

Widget DropDown(
  String? value,
  ValueChanged<String?> onChanged,
) {
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: Container(
      height: 55,
      decoration: BoxDecoration(
        //focusColor: Colors.amber,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          width: 1.5,
          color: Colors.amber.shade100,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: DropdownButton<String>(
          value: value,
          onChanged: onChanged,
          icon: Icon(Icons.arrow_drop_down), // Use custom dropdown icon
          iconSize: 32, // Adjust icon size
          isExpanded: true, // Expand dropdown to fill available width
          hint: Text(
            'Select the type of walls', // Hint text
            style: TextStyle(
              fontSize: 17,
              color: Colors.amber.shade100, // Adjust opacity for hint text
            ),
          ),
          style: TextStyle(
            fontSize: 17,
            color: Colors.black,
          ),
          selectedItemBuilder: (BuildContext context) {
            return surfaceTypes.entries.map<Widget>((entry) {
              return Center(
                child: Text(
                  entry.value,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              );
            }).toList();
          },
          items: surfaceTypes.entries.map<DropdownMenuItem<String>>((entry) {
            return DropdownMenuItem<String>(
              value: entry.key,
              child: Text(entry.value),
            );
          }).toList(),
          underline: Container(), // Remove underline
        ),
      ),
    ),
  );
}
