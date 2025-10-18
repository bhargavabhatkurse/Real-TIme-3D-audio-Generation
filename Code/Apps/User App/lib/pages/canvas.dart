import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'dart:math';

import 'dart:developer' as devtools;
import 'package:http/http.dart' as http;
import 'package:soundscape/constants/constant.dart';


class CanvasDrag extends StatefulWidget {
  const CanvasDrag({Key? key}) : super(key: key);

  @override
  State<CanvasDrag> createState() => _CanvasDragState();
}

class _CanvasDragState extends State<CanvasDrag> {
  List<Offset> _imagePositions = [];
  List<Offset> _initialPositions = [];
  double _gridStepWidth = 0.0; // Grid step size width
  double _gridStepHeight = 0.0; // Grid step size height
  double _length = 0.0; // Length of the canvas
  double _breadth = 0.0; // Breadth of the canvas
  List<Offset> _imagePositionsInGrid = [];



  @override
  void didChangeDependencies() async{
    super.didChangeDependencies();

    final url = Uri.parse(ip + '/room_dimensions');
    var response=await http.get(url);
    devtools.log(response.body);
    Map<String, dynamic> responseBody = jsonDecode(response.body);
    _length = responseBody['room_dimensions']['length'].toDouble();
    _breadth = responseBody['room_dimensions']['width'].toDouble();
    devtools.log(_length.toString());
    // Calculate the height of the canvas by subtracting the heights of app bar and bottom navigation bar
    final appBarHeight = AppBar().preferredSize.height;
    final bottomNavBarHeight = kBottomNavigationBarHeight;
    final totalHeight = MediaQuery.of(context).size.height - appBarHeight - bottomNavBarHeight;

    _gridStepWidth = MediaQuery.of(context).size.width / _breadth;
    _gridStepHeight = totalHeight / _length;

    // Initialize image positions based on the grid step
    _imagePositions = [
      Offset(-2 * _gridStepWidth, -2 * _gridStepHeight), // Initial position for the first image
      Offset(2 * _gridStepWidth, 2 * _gridStepHeight), // Initial position for the second image
      Offset.zero, // Initial position for the third image (centered)
    ];
    _imagePositionsInGrid = List.generate(_imagePositions.length, (index) => Offset.zero);
    // Initialize initial positions for reset
    _initialPositions = List.from(_imagePositions);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        child: CustomPaint(
          painter: GridPainter(_imagePositions, _gridStepWidth, _gridStepHeight),
          child: Center(
            child: Stack(
              children: List.generate(_imagePositions.length, (index) {
                return DraggableImage(
                  imagePosition: _imagePositions[index],
                  onDragUpdate: (newPosition) {
                    setState(() {
                      _imagePositions[index] = newPosition;
                    });
                  },
                  imagePath: _getImagePath(index), // Get image path based on index
                );
              }),
            ),
          ),
        ),
      ),
      floatingActionButton: SpeedDial(
        animatedIcon: AnimatedIcons.menu_close,
        children: [
          SpeedDialChild(
            child: Icon(Icons.save),
            label: 'Save',
            onTap: () async {
              var distances = _getDistance();
              if (distances![0] > 2 && distances![1] > 2) {
                devtools.log(_imagePositionsInGrid.toString());
                final response = await postCoordinates(_imagePositionsInGrid);
                Map<String, dynamic> responseBody = jsonDecode(response.body);

                if (response.statusCode == 200) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(responseBody['message']),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Failed to set the configuration.'),
                    ),
                  );
                }
              } else if (distances![0] > 2) {
                devtools.log("HiAudioOne!");
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Audio two too close.'),
                  ),
                );
              } else if (distances![1] > 2) {
                devtools.log("HiAudioTwo!");
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Audio one too close.'),
                  ),
                );
              } else {
                devtools.log("Too close!");
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Both sources too close.'),
                  ),
                );
              }
            },
          ),
          SpeedDialChild(
              child: Icon(Icons.refresh_sharp),
              label: 'Reset',
              onTap: () {
                setState(() {
                  _imagePositions = List.from(_initialPositions);
                });
              }),
        ],
      ),
    );
  }

  // Function to get image path based on index
  String _getImagePath(int index) {
    // Example logic to return different image paths based on index
    if (index == 0) {
      return 'assets/images/as1.png';
    } else if (index == 1) {
      return 'assets/images/as2.png';
    } else {
      return 'assets/images/user.png';
    }
  }

  List<double>? _getDistance() {
    List<double> distances = List.filled(_imagePositions.length, 0);
    int i = 0;
    for (var ipos in _imagePositions) {
      _imagePositionsInGrid[i++]=(Offset(ipos.dx / _gridStepWidth, ipos.dy / _gridStepHeight));
    }
    i = 0;
    for (var ipos in _imagePositionsInGrid) {
      distances![i++] = sqrt(pow((ipos.dx - _imagePositionsInGrid[2].dx), 2) +
          pow((ipos.dy - _imagePositionsInGrid[2].dy), 2));
    }
    return distances;
  }

  Future<http.Response> postCoordinates(List<Offset> coordinates) async {
    final url = Uri.parse(ip + '/set_location_sources');
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    Map<String, dynamic> jsonData = {
      "s1": {"x": coordinates[0].dx.toStringAsFixed(1), "y": coordinates[0].dy.toStringAsFixed(1)},
      "s2": {"x": coordinates[1].dx.toStringAsFixed(1), "y": coordinates[1].dy.toStringAsFixed(1)},
      "human": {"x": coordinates[2].dx.toStringAsFixed(1), "y": coordinates[2].dy.toStringAsFixed(1)},
      "head": [0, 0]
    };

    String jsonString = jsonEncode(jsonData);

    var v = await http.post(url, headers: headers, body: jsonString);
    print(v.body);
    return v;
  }
}

class DraggableImage extends StatelessWidget {
  final Offset imagePosition;
  final ValueChanged<Offset> onDragUpdate;
  final String imagePath;

  const DraggableImage({
    required this.imagePosition,
    required this.onDragUpdate,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    final appBarHeight = AppBar().preferredSize.height;
    final bottomNavBarHeight = kBottomNavigationBarHeight;
    final totalHeight = MediaQuery.of(context).size.height - appBarHeight - bottomNavBarHeight;

    return Positioned(
      left: MediaQuery.of(context).size.width / 2 + imagePosition.dx - 25, // Adjust for image centering
      top: totalHeight / 2 + imagePosition.dy - 25, // Adjust for image centering
      child: GestureDetector(
        onPanUpdate: (details) {
          onDragUpdate(imagePosition + details.delta);
        },
        child: Image.asset(
          imagePath,
          height: 60,
        ),
      ),
    );
  }
}


class GridPainter extends CustomPainter {
  final List<Offset> imagePositions;
  final double gridStepWidth; // Grid step size width
  final double gridStepHeight; // Grid step size height

  GridPainter(this.imagePositions, this.gridStepWidth, this.gridStepHeight);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final center = Offset(size.width / 2, size.height / 2);

    // final circlePaint = Paint()
    //   ..color = Colors.blue.withOpacity(0.5)
    //   ..style = PaintingStyle.fill;
    //
    // if (imagePositions.isNotEmpty) {
    //   canvas.drawCircle(center + imagePositions[2], 50.0, circlePaint);
    // }

    // Draw grid lines centered
    for (double i = center.dx % gridStepWidth; i <= size.width; i += gridStepWidth) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = center.dy % gridStepHeight; i <= size.height; i += gridStepHeight) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }

    // Draw coordinates text for each image
    for (var imagePosition in imagePositions) {
      final textPainter = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text:
          'X: ${(imagePosition.dx / gridStepWidth).toStringAsFixed(1)}, Y: ${(imagePosition.dy / gridStepHeight).toStringAsFixed(1)}',
          style: TextStyle(color: Colors.black, fontSize: 12),
        ),
      );
      textPainter.layout();
      textPainter.paint(
          canvas,
          center +
              imagePosition +
              Offset(20, 0)); // Offset text slightly for visibility
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
