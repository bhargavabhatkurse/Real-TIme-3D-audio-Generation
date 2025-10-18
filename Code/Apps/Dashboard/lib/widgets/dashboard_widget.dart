import 'package:flutter/material.dart';
import 'package:soundscape_dashboard/model/server_model.dart';
import 'package:soundscape_dashboard/util/responsive.dart';
import 'package:soundscape_dashboard/widgets/activity_details_card_widget.dart';
import 'package:soundscape_dashboard/widgets/summary_widget.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:soundscape_dashboard/const/constant.dart';

String? url = "https://www.youtube.com/watch?v=6ZfuNTqbHE8";

class DashBoardDetails {
  var serverData = [
    [
      ServerModel(value: "-", title: "CAM1 ESTIMATION "),
      ServerModel(value: "-", title: "CAM2 ESTIMATION "),
      ServerModel(value: "-", title: "ACTIVE CAMERA"),
      ServerModel(value: "-", title: "FINAL ESTIMATION"),
    ],
    [
      ServerModel(value: "-", title: "CORRECTED COORDINATES"),
      ServerModel(value: "-", title: "DISTANCE FROM SOURCE"),
      ServerModel(value: "-", title: "CORRECTED ANGLE"),
      ServerModel(value: "-", title: "REVERB GENERATED"),
    ],
    [
      ServerModel(value: "-", title: "CORRECTED COORDINATES"),
      ServerModel(value: "-", title: "DISTANCE FROM SOURCE"),
      ServerModel(value: "-", title: "CORRECTED ANGLE"),
      ServerModel(value: "-", title: "REVERB GENERATED"),
    ],
  ];

  void updateServerData(int row, int column, String value) {
    serverData[row][column].value = value;
  }
}

class DashboardWidget extends StatefulWidget {
  const DashboardWidget({Key? key}) : super(key: key);

  @override
  State<DashboardWidget> createState() => _DashboardWidgetState();
}

class _DashboardWidgetState extends State<DashboardWidget> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          children: [
            const SizedBox(height: 0),
            const Text(
              "AUDIO PROCESSING LOGS",
              style: TextStyle(
                  fontFamily: "Oswald", color: Colors.amber, fontSize: 25),
            ),
            const ActivityDetailsCard(i: 1),
            const SizedBox(height: 5),
            const ActivityDetailsCard(i: 2),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Container(),
                ),
                Expanded(
                  flex: 5,
                  child: const Text(
                    "COMPUTER VISION LOGS",
                    style: TextStyle(
                      fontFamily: "Oswald",
                      color: Colors.amber,
                      fontSize: 25,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () {
                    // Show the dialog when tapped
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: Text('Choose Video Stream'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              ElevatedButton(
                                onPressed: () {
                                  // Handle VIDEOSTREAM1 option
                                  _launchURL(ipAddress2 + ':8000/cam1');

                                  Navigator.pop(context, 'VIDEOSTREAM 2');
                                },
                                child: Text(
                                  'VIDEOSTREAM 1',
                                  style: TextStyle(color: Colors.amber),
                                ),
                              ),
                              SizedBox(
                                height: 10,
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  // Handle VIDEOSTREAM1 option
                                  _launchURL(ipAddress2 + ':8000/cam2');
                                  print(ipAddress2 + "jaaijaij");
                                  Navigator.pop(context, 'VIDEOSTREAM 2');
                                },
                                child: Text('VIDEOSTREAM2',
                                    style: TextStyle(color: Colors.amber)),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.all(
                        Radius.circular(6.0),
                      ),
                    ),
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 2),
                          child: Icon(
                            Icons.camera_enhance,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          "VIDEO STREAM",
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const ActivityDetailsCard(i: 0),
            if (Responsive.isTablet(context)) const SummaryWidget(),
          ],
        ),
      ),
    );
  }

  void _launchURL(String url) async {
    if (await canLaunch(url)) {
      await launch(url, forceSafariVC: false, forceWebView: false);
    } else {
      throw 'Could not launch $url';
    }
  }
}
