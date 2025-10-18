import 'dart:math';
import 'package:flutter/material.dart';
import 'package:soundscape/views/documentation_card.dart';
import 'package:url_launcher/url_launcher_string.dart';

class DocumentationView extends StatefulWidget {
  const DocumentationView({
    super.key,
  });

  @override
  DocumentationViewState createState() => DocumentationViewState();
}

class DocumentationViewState extends State<DocumentationView> {
  PageController? _pageController;
  late int _index;
  late int _auxIndex;
  double? _percent;
  double? _auxPercent;
  late bool _isScrolling;
  final String apiDoc =
      'https://www.overleaf.com/project/65e951816bab8d59b2924cd1';

  @override
  void initState() {
    _pageController = PageController();
    _index = 0;
    _auxIndex = _index + 1;
    _percent = 0.0;
    _auxPercent = 1.0 - _percent!;
    _isScrolling = false;
    _pageController!.addListener(_pageListener);
    super.initState();
  }

  @override
  void dispose() {
    _pageController!
      ..removeListener(_pageListener)
      ..dispose();
    super.dispose();
  }

  //--------------------------
  // Page View Listener
  //--------------------------
  void _pageListener() {
    _index = _pageController!.page!.floor();
    _auxIndex = (_index + 1) % 4;
    _percent = (_pageController!.page! - _index).abs();
    _auxPercent = 1.0 - _percent!;

    _isScrolling = _pageController!.page! % 1.0 != 0;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    List<String> files = [
      "API DOCUMENTATION",
      "RESEARCH PAPER",
      "REPORT 1",
      "REPORT 2"
    ];
    const angleRotate = -pi * .5;
    return Scaffold(
      extendBodyBehindAppBar: true,
      //---------------
      // App Bar
      //---------------
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'DOCUMENTATIONS',
          style: TextStyle(color: Colors.amber),
        ),
        elevation: 0,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          //-----------------------
          // Superhero Cards
          //-----------------------
          AnimatedPositioned(
            duration: kThemeAnimationDuration,
            top: 0,
            bottom: 0,
            right: _isScrolling ? 10 : 0,
            left: _isScrolling ? 10 : 0,
            child: Stack(
              children: [
                //----------------
                // Back Card
                //----------------
                Transform.translate(
                  offset: Offset(0, 50 * _auxPercent!),
                  child: DocumentationCard(
                    docName: files[_auxIndex],
                    factorChange: _auxPercent,
                  ),
                ),
                //----------------
                // Front Card
                //----------------
                Transform.translate(
                  offset: Offset(-800 * _percent!, 100 * _percent!),
                  child: Transform.rotate(
                    angle: angleRotate * _percent!,
                    child: DocumentationCard(
                      docName: files[_index],
                      factorChange: _percent,
                    ),
                  ),
                )
              ],
            ),
          ),
          //-----------------------------------------------------
          // VOID PAGE VIEW
          // This page view is just for using the page controller
          //-----------------------------------------------------
          PageView.builder(
            controller: _pageController,
            itemCount: files.length,
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () => _openDetail(context, files[index]),
                child: const SizedBox(),
              );
            },
          )
        ],
      ),
    );
  }

  void _openDetail(BuildContext context, String fileName) async {
    if (await canLaunchUrlString(apiDoc)) {
      launchUrlString(
          'https://drive.google.com/file/d/1nsdOHx02IAt0YTQDJENmDJYbu5SrPiph/view?usp=drive_link');
    } else {
      throw 'Could not launch $apiDoc';
    }
  }
}
