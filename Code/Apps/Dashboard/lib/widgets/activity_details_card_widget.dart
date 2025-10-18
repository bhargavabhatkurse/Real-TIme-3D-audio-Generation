import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:soundscape_dashboard/const/constant.dart';
import 'package:soundscape_dashboard/util/responsive.dart';
import 'package:soundscape_dashboard/widgets/dashboard_widget.dart';
import 'dart:async';

class CustomCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry? padding;

  const CustomCard({Key? key, this.color, this.padding, required this.child})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 5, // Adjust the height here
      child: Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(
            Radius.circular(8.0),
          ),
          color: color ?? cardBackgroundColor,
          border: Border.all(
            width: 12.0, // Increase border width
            color:
                Colors.orange.withOpacity(0.2), // Darker color for the border
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.all(
            Radius.circular(8.0),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(
                Radius.circular(8.0),
              ),
              color: color ?? Colors.black,
            ),
            child: Padding(
              padding: padding ?? const EdgeInsets.all(16.0),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class ActivityDetailsCard extends StatefulWidget {
  final int i;

  // Constructor with parameter
  const ActivityDetailsCard({Key? key, required this.i}) : super(key: key);

  @override
  _ActivityDetailsCardState createState() => _ActivityDetailsCardState();
}

class _ActivityDetailsCardState extends State<ActivityDetailsCard> {
  final dashboardDetails = DashBoardDetails();

// Define a timer variable
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    if (widget.i == 1 || widget.i == 2) {
      _updateAServerData();
    } else {
      _updateVServerData();
    }
  }

  bool _requestCompleted = true;

  void _updateAServerData() {
    // Start a timer that executes the update function every 5 seconds
    _timer = Timer.periodic(Duration(seconds: 3), (Timer timer) async {
      if (_requestCompleted) {
        try {
          _requestCompleted = false; // Set to false before making the request
          var response = await http.get(Uri.parse(
              ipAddress + ':8001/audio_stats?i=' + widget.i.toString()));

          if (response.statusCode == 200) {
            var data = json.decode(response.body);

            setState(() {
              dashboardDetails.updateServerData(
                  widget.i,
                  0,
                  '(' +
                      data['source']['x'].toString() +
                      ',' +
                      data['source']['y'].toString() +
                      ')');
              dashboardDetails.updateServerData(
                  widget.i, 1, data['source_distance'].toString());
              dashboardDetails.updateServerData(
                  widget.i, 2, data['source_angle'].toString());
              dashboardDetails.updateServerData(
                  widget.i, 3, data['source_reverb'].toString());
            });
          } else {
            print('Failed to load dashboard data 1: ${response.statusCode}');
          }
        } catch (e) {
          setState(() {
            dashboardDetails.updateServerData(widget.i, 0, '-');
            dashboardDetails.updateServerData(widget.i, 1, '-');
            dashboardDetails.updateServerData(widget.i, 2, '-');
            dashboardDetails.updateServerData(widget.i, 3, '-');
            print('Failed to load dashboard data 2: $e');
          });
        } finally {
          _requestCompleted = true; // Set to true after request completes
        }
      }
    });
  }

  void _updateVServerData() {
    _timer = Timer.periodic(Duration(seconds: 0), (Timer timer) async {
      if (_requestCompleted) {
        try {
          _requestCompleted = false; // Set to false before making the request
          var response =
              await http.get(Uri.parse(ipAddress + ':8001/current_headpose'));
          var stream_response =
              await http.get(Uri.parse(ipAddress + ':8001/video_stats'));

          if (response.statusCode == 200 && stream_response.statusCode == 200) {
            var data = json.decode(response.body);
            data = data["headpose"];

            var stream_data = json.decode(stream_response.body);
            var cam1 = stream_data["stream1"];
            var cam2 = stream_data["stream2"];

            setState(() {
              dashboardDetails.updateServerData(widget.i, 0,
                  '(' + cam1["Azimuth"] + ',' + cam1["Elevation"] + ')');
              dashboardDetails.updateServerData(widget.i, 1,
                  '(' + cam2["Azimuth"] + ',' + cam2["Elevation"] + ')');
              dashboardDetails.updateServerData(widget.i, 2, data["Camera"]);
              dashboardDetails.updateServerData(widget.i, 3,
                  '(' + data["Azimuth"] + ',' + data["Elevation"] + ')');
            });
          } else {
            print('Failed to load dashboard data 3: ${response.statusCode}');
          }
        } catch (e) {
          setState(() {
            dashboardDetails.updateServerData(widget.i, 0, '-');
            dashboardDetails.updateServerData(widget.i, 1, '-');
            dashboardDetails.updateServerData(widget.i, 2, '-');
            dashboardDetails.updateServerData(widget.i, 3, '-');
            print('Failed to load video dashboard data: $e');
          });
        } finally {
          _requestCompleted = true; // Set to true after request completes
        }
      }
    });
  }

// Cancel the timer in the dispose method to avoid memory leaks
  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: 4,
      shrinkWrap: true,
      physics: const ScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: Responsive.isMobile(context) ? 2 : 4,
        crossAxisSpacing: Responsive.isMobile(context) ? 12 : 15,
        mainAxisSpacing: 12.0,
      ),
      itemBuilder: (context, index) {
        final serverData = dashboardDetails.serverData[widget.i];
        return GestureDetector(
          onTap: () {
            // Handle button tap
            print('Button tapped at index $index');
            // You can add your custom logic here
            //_updateServerData();
          },
          child: CustomCard(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 15, bottom: 4),
                  child: Text(
                    serverData[index].value,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  serverData[index].title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
