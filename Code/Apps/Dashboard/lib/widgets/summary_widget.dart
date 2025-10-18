import 'dart:convert';
import 'package:soundscape_dashboard/const/constant.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class LocationData {
  double source1X = 0;
  double source1Y = 0;
  double source2X = 0;
  double source2Y = 0;
  double humanX = 0;
  double humanY = 0;
}

class SummaryWidget extends StatefulWidget {
  const SummaryWidget({Key? key});

  @override
  State<SummaryWidget> createState() => _SummaryWidgetState();
}

class _SummaryWidgetState extends State<SummaryWidget> {
  String datasetNumber = '', sex = '', hairstyle = '', description = '';

  double roomWidth = 0;
  double roomLength = 0;
  String ceilingMaterial = '';
  String floorMaterial = '';
  String eastWallMaterial = '';
  String westWallMaterial = '';
  String northWallMaterial = '';
  String southWallMaterial = '';
  int reflectionOrder = 0;
  bool isAbsorption = false;
  bool isRayTracing = false;
  int noOfRays = 0;
  double temperature = 0;
  double humidity = 0;

  String source1 = '';
  String source2 = '';

  LocationData locationData = LocationData();

  @override
  void initState() {
    super.initState();
    fetchUserCharacteristics();
    fetchRoomCharacteristics();
    fetchSources();
    fetchLocationData();
  }

  Future<void> fetchLocationData() async {
    final url = Uri.parse(ipAddress + ':8001/source_location');
    while (true) {
      try {
        final response = await http.get(url);
        if (response.statusCode == 200) {
          final responseData = jsonDecode(response.body);

          setState(() {
            locationData.source1X = responseData['source1']['x'];
            locationData.source1Y = responseData['source1']['y'];
            locationData.source2X = responseData['source2']['x'];
            locationData.source2Y = responseData['source2']['y'];
            locationData.humanX = responseData['human_location']['x'];
            locationData.humanY = responseData['human_location']['y'];
          });
        } else {
          print('Failed to load location data: ${response.statusCode}');
        }
      } catch (e) {
        setState(() {
          locationData.source1X = 0;
          locationData.source1Y = 0;
          locationData.source2X = 0;
          locationData.source2Y = 0;
          locationData.humanX = 0;
          locationData.humanY = 0;
        });

        print('Error loading location data: $e');
      }
      await Future.delayed(const Duration(seconds: 5));
    }
  }

  Future<void> fetchSources() async {
    while (true) {
      final url = Uri.parse(ipAddress + ':8001/current_sources');

      try {
        final response = await http.get(url);
        if (response.statusCode == 200) {
          final responseData = jsonDecode(response.body);

          setState(() {
            source1 = responseData['sources']['source1'];
            source2 = responseData['sources']['source2'];
          });
        } else {
          print('Failed to load sources: ${response.statusCode}');
        }
      } catch (e) {
        setState(() {
          source1 = 'Error';
          source2 = 'Error';
        });
        print('Error loading sources: $e');
      }
      await Future.delayed(const Duration(seconds: 5));
    }
  }

  Future<void> fetchUserCharacteristics() async {
    final url = Uri.parse(ipAddress + ':8001/user_characteristics');
    while (true) {
      try {
        final response = await http.get(url);
        if (response.statusCode == 200) {
          final responseData = jsonDecode(response.body);
          //print(responseData);

          setState(() {
            datasetNumber = responseData['dataset_number'];
            sex = responseData['person_sex'];
            hairstyle = responseData['person_hairstyle'];
            description = responseData['person_description'];
          });
        } else {
          print('Failed to load user characteristics: ${response.statusCode}');
        }
      } catch (e) {
        setState(() {
          datasetNumber = 'Error';
          sex = 'Error';
          hairstyle = 'Error';
          description = 'Error';
        });
        print('Error loading user characteristics: $e');
      }
      await Future.delayed(const Duration(seconds: 5));
    }
  }

  Future<void> fetchRoomCharacteristics() async {
    final url = Uri.parse(ipAddress + ':8001/room_characteristics');
    while (true) {
      try {
        final response = await http.get(url);
        if (response.statusCode == 200) {
          final responseData = jsonDecode(response.body);
          final roomDescription = responseData['room_description'];
          print(response.body);
          print(roomDescription);

          setState(() {
            roomWidth = roomDescription['width'];
            roomLength = roomDescription['length'];
            ceilingMaterial = roomDescription['ceiling'];
            floorMaterial = roomDescription['floor'];
            eastWallMaterial = roomDescription['east'];
            westWallMaterial = roomDescription['west'];
            northWallMaterial = roomDescription['north'];
            southWallMaterial = roomDescription['south'];
            reflectionOrder = roomDescription['reflection_order'];
            isAbsorption = roomDescription['isabsorption'];
            isRayTracing = roomDescription['israytracing'];
            noOfRays = roomDescription['no_of_rays'];
            temperature = roomDescription['temperature'];
            humidity = roomDescription['humidity'];
          });
        } else {
          print('Failed to load room characteristics: ${response.statusCode}');
        }
      } catch (e) {
        setState(() {
          roomWidth = 0;
          roomLength = 0;
          ceilingMaterial = 'Error';
          floorMaterial = 'Error';
          eastWallMaterial = 'Error';
          westWallMaterial = 'Error';
          northWallMaterial = 'Error';
          southWallMaterial = 'Error';
          reflectionOrder = 0;
          isAbsorption = false;
          isRayTracing = false;
          noOfRays = 0;
          temperature = 0;
          humidity = 0;
        });

        print('Error loading room characteristics: $e');
      }
      await Future.delayed(const Duration(seconds: 5));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "LOCATION OF SOURCES",
            style: TextStyle(
                fontFamily: "Oswald", color: Colors.amber, fontSize: 20),
          ),
          Card(
            color: cardBackgroundColor,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(
                      "SOURCE 1: ",
                      style: TextStyle(color: Colors.amber),
                    ),
                    Text("${locationData.source1X}, ${locationData.source1Y}")
                  ]),
                  Row(children: [
                    Text(
                      "SOURCE 2: ",
                      style: TextStyle(color: Colors.amber),
                    ),
                    Text("${locationData.source2X}, ${locationData.source2Y}")
                  ]),
                ],
              ),
            ),
          ),
          SizedBox(height: 5),
          Text(
            "LOCATION OF HUMAN",
            style: TextStyle(
                fontFamily: "Oswald", color: Colors.amber, fontSize: 20),
          ),
          Card(
            color: cardBackgroundColor,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        "X: ",
                        style: TextStyle(color: Colors.amber),
                      ),
                      Text("${locationData.humanX}")
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        "Y: ",
                        style: TextStyle(color: Colors.amber),
                      ),
                      Text("${locationData.humanY}")
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 5),
          Text(
            "USER CHARACTERISTICS",
            style: TextStyle(
                fontFamily: "Oswald", color: Colors.amber, fontSize: 20),
          ),
          Card(
            color: cardBackgroundColor,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(
                      "DATASET NUMBER: ",
                      style: TextStyle(color: Colors.amber),
                    ),
                    Text("$datasetNumber")
                  ]),
                  Row(children: [
                    Text(
                      "SEX: ",
                      style: TextStyle(color: Colors.amber),
                    ),
                    Text("$sex")
                  ]),
                  Row(children: [
                    Text(
                      "HAIRSTYLE: ",
                      style: TextStyle(color: Colors.amber),
                    ),
                    Text("$hairstyle")
                  ]),
                  Row(children: [
                    Text(
                      "DESCRIPTION: ",
                      style: TextStyle(color: Colors.amber),
                    ),
                    Text("$description")
                  ]),
                ],
              ),
            ),
          ),
          SizedBox(height: 5),
          Text(
            "ROOM SETUP",
            style: TextStyle(
                fontFamily: "Oswald", color: Colors.amber, fontSize: 20),
          ),
          Card(
            color: cardBackgroundColor,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(
                      "WIDTH: ",
                      style: TextStyle(color: Colors.amber),
                    ),
                    Text("${roomWidth}m")
                  ]),
                  Row(children: [
                    Text(
                      "LENGTH: ",
                      style: TextStyle(color: Colors.amber),
                    ),
                    Text("${roomLength}m")
                  ]),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "CEILING MATERIAL: ",
                          style: TextStyle(color: Colors.amber),
                        ),
                        Text("$ceilingMaterial")
                      ]),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "FLOOR MATERIAL ",
                          style: TextStyle(color: Colors.amber),
                        ),
                        Text("$floorMaterial")
                      ]),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "EAST WALL MATERIAL: ",
                          style: TextStyle(color: Colors.amber),
                        ),
                        Text("$eastWallMaterial")
                      ]),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "WEST WALL MATERIAL: ",
                          style: TextStyle(color: Colors.amber),
                        ),
                        Text("$westWallMaterial")
                      ]),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "NORTH WALL MATERIAL: ",
                          style: TextStyle(color: Colors.amber),
                        ),
                        Text("$northWallMaterial")
                      ]),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "SOUTH WALL MATERIAL: ",
                          style: TextStyle(color: Colors.amber),
                        ),
                        Text("$southWallMaterial")
                      ]),
                  Row(children: [
                    Text(
                      "REFLECTION ORDER: ",
                      style: TextStyle(color: Colors.amber),
                    ),
                    Text("$reflectionOrder")
                  ]),
                  Row(children: [
                    Text(
                      "IS ABSORPTION: ",
                      style: TextStyle(color: Colors.amber),
                    ),
                    Text("$isAbsorption")
                  ]),
                  Row(children: [
                    Text(
                      "IS RAY TRACING: ",
                      style: TextStyle(color: Colors.amber),
                    ),
                    Text("$isRayTracing")
                  ]),
                  Row(children: [
                    Text(
                      "NO OF RAYS: ",
                      style: TextStyle(color: Colors.amber),
                    ),
                    Text("$isRayTracing")
                  ]),
                  Row(children: [
                    Text(
                      "TEMPERATURE: ",
                      style: TextStyle(color: Colors.amber),
                    ),
                    Text("${temperature.toString()}")
                  ]),
                  Row(children: [
                    Text(
                      "HUMIDITY: ",
                      style: TextStyle(color: Colors.amber),
                    ),
                    Text("${humidity.toString()}")
                  ]),
                ],
              ),
            ),
          ),
          SizedBox(height: 5),
          Text(
            "SELECTED AUDIOS",
            style: TextStyle(
                fontFamily: "Oswald", color: Colors.amber, fontSize: 20),
          ),
          Card(
            color: cardBackgroundColor,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(source1),
                  Text(source2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
