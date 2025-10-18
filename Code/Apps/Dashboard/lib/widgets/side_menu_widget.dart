import 'package:flutter/material.dart';
import 'package:soundscape_dashboard/model/menu_model.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:soundscape_dashboard/const/constant.dart';

String directorySize = '';
int numberoftracks = 0;
bool RS = false;
bool VS = false;
bool HPE1 = false;
bool HPE2 = false;
bool HPE3 = false;
bool AS = false;

class SideMenuData {
  final menu = <MenuModel>[
    //MenuModel(icon: Icons.camera_enhance, title: 'VIDEO STREAM', active: true),
    MenuModel(icon: Icons.wifi, title: 'REDIS STREAM SERVER', active: RS),
    MenuModel(icon: Icons.wifi, title: 'VIDEO STREAM SERVER', active: VS),
    MenuModel(
        icon: Icons.face_retouching_natural,
        title: 'Head Pose Estimation_1',
        active: HPE1),
    MenuModel(
        icon: Icons.face_retouching_natural,
        title: 'Head Pose Estimation_2',
        active: HPE2),
    MenuModel(
        icon: Icons.face_retouching_natural,
        title: 'Head Pose Estimation_3',
        active: HPE3),
    MenuModel(
        icon: Icons.spatial_audio_sharp, title: 'AUDIO SERVER', active: AS),
    // MenuModel(icon: Icons.camera_enhance, title: 'VSTREAM 2'),
    // MenuModel(icon: Icons.camera_enhance, title: 'VSTREAM 3'),
    //MenuModel(icon: Icons.audiotrack, title: 'PLAY AUDIO'),
  ];
}

class SideMenuWidget extends StatefulWidget {
  const SideMenuWidget({super.key});

  @override
  State<SideMenuWidget> createState() => _SideMenuWidgetState();
}

class _SideMenuWidgetState extends State<SideMenuWidget> {
  int selectedIndex = 0;
  List<String> rowData = [];
  List<String> title = [
    'No. of Clients',
    'Memory Used',
    'Total Read and writes',
    'Total Topics Published'
  ];

  @override
  void initState() {
    super.initState();
    fetchRedisData();
    fetchProcessedData();
    fetchServerStatus();
  }

  Future<void> fetchRedisData() async {
    while (true) {
      final url = Uri.parse(ipAddress + ':8001/client_stat');

      try {
        final response = await http.get(url);
        if (response.statusCode == 200) {
          // Parse the response as needed
          final responseData = jsonDecode(response.body);
          // Assuming responseData is a list of strings
          final List<String> texts = [
            responseData['no_of_clients'],
            responseData['used_memory'],
            responseData['total_writes'] + ' : ' + responseData['total_reads'],
            responseData['total_topics_published']
          ];

          // Update the UI with the fetched data
          setState(() {
            rowData = texts;
          });
        } else {
          print('Failed to load data: ${response.statusCode}');
        }
      } catch (e) {
        // Handle network errors
        setState(() {
          rowData = [
            'Failed to load data',
            'Failed to load data',
            'Failed to load data',
            'Failed to load data'
          ];
        });
        print('Error loading data: $e');
      }
      await Future.delayed(const Duration(seconds: 5));
    }
  }

  Future<void> fetchProcessedData() async {
    while (true) {
      final url1 = Uri.parse(ipAddress + ':8001/tracks_number');
      final url2 = Uri.parse(ipAddress + ':8001/directory_size');

      try {
        final response1 = await http.get(url1);
        if (response1.statusCode == 200) {
          final responseData1 = jsonDecode(response1.body);

          setState(() {
            numberoftracks = responseData1['tracks_number'];
          });
        } else {
          print(
              'Failed to load data from number_of_tracks endpoint: ${response1.statusCode}');
        }

        final response2 = await http.get(url2);
        if (response2.statusCode == 200) {
          final responseData2 = jsonDecode(response2.body);
          setState(() {
            directorySize = responseData2['directory_size'];
          });
        } else {
          print(
              'Failed to load data from directory_size endpoint: ${response2.statusCode}');
        }
      } catch (e) {
        setState(() {
          directorySize = 'Failed to load data';
          numberoftracks = 0;
        });
        print('Error loading data: $e');
      }
      await Future.delayed(const Duration(seconds: 5));
    }
  }

  Future<void> fetchServerStatus() async {
    while (true) {
      final url = Uri.parse(ipAddress + ':8001/server_status');

      try {
        final response = await http.get(url);
        if (response.statusCode == 200) {
          final responseData = jsonDecode(response.body);

          // Update the server status based on the response
          setState(() {
            RS = responseData['rs_active'] ?? false;
            VS = responseData['vs_active'] ?? false;
            HPE1 = responseData['hpe1_active'] ?? false;
            HPE2 = responseData['hpe2_active'] ?? false;
            HPE3 = responseData['hpe3_active'] ?? false;
            AS = responseData['as_active'] ?? false;
          });
        } else {
          print('Failed to load server status: ${response.statusCode}');
        }
      } catch (e) {
        RS = false;
        VS = false;
        HPE1 = false;
        HPE2 = false;
        HPE3 = false;
        AS = false;
        print('Error loading server status: $e');
      }
      await Future.delayed(const Duration(seconds: 3));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        buildMenu(),
      ],
    );
  }

  Widget buildMenu() {
    final data = SideMenuData();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      color: Colors.black,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: const Text(
              'SERVERS', // Replace with your text
              style: TextStyle(
                fontFamily: "Oswald",
                fontSize: 30,
                color: Colors.amber,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Center(
            child: const Text(
              'REDIS STATISTICS', // Add your heading text here
              style: TextStyle(
                fontFamily: "Oswald",
                fontSize: 20,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              children: [
                for (var i = 0; i < rowData.length; i++)
                  RowText(title: title[i], text: rowData[i]),
              ],
            ),
          ),
          const Divider(color: Colors.grey), // Divider to separate sections
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: data.menu.length,
              itemBuilder: (context, index) =>
                  buildMenuEntry(data, index, false),
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            'Size of Processed Files:',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.amberAccent,
            ),
          ),
          Text(
            '$directorySize',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
            ),
          ),

          Row(
            children: [
              Text(
                'Number of Tracks Generated: ',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.amberAccent,
                ),
              ),
              Text(
                '$numberoftracks',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
            ],
          ),

        ],
      ),
    );
  }

  Widget buildMenuEntry(SideMenuData data, int index, bool isactive) {
    final isSelected = selectedIndex == index;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(
          Radius.circular(6.0),
        ),
        // color: data.menu[index].active ? secondaryColor : Colors.transparent,
        border: data.menu[index].active
            ? Border.all(color: Color(0xFF688E26))
            : Border.all(color: Colors.red),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 2),
            child: Icon(
              data.menu[index].icon,
              color: Colors.grey,
            ),
          ),
          Text(
            data.menu[index].title,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class RowText extends StatelessWidget {
  final String title;
  final String text;

  const RowText({Key? key, required this.title, required this.text})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          height: 20, // Adjust the height as needed
          color: Colors.grey.withOpacity(0.3),
          margin: const EdgeInsets.symmetric(vertical: 5),
          child: Center(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                color: Color.fromARGB(255, 246, 244, 244),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
