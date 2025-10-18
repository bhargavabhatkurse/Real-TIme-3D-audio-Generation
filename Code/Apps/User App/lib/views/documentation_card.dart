import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher_string.dart';

class DocumentationCard extends StatelessWidget {
  final String apiDoc =
      'https://www.overleaf.com/project/65e951816bab8d59b2924cd1';
  const DocumentationCard({
    Key? key,
    required this.docName,
    required this.factorChange,
  }) : super(key: key);

  final String docName;
  final double? factorChange;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final separation = size.height * 0.5;
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage("assets/images/nightsky.jpg"),
          fit: BoxFit.cover,
        ),
      ),
      child: OverflowBox(
        maxHeight: size.height,
        child: Stack(
          children: [
            //--------------------------------------------
            // Color bg with rounded corners
            //--------------------------------------------
            Positioned.fill(
              top: separation,
              child: Hero(
                tag: 'bg_$docName', // Unique tag for background
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.black, // Set the color of the border
                      width: 6.0, // Set the width of the border
                    ),
                    color: Colors.amber.shade100.withOpacity(0.5),
                  ),
                ),
              ),
            ),
            //-----------------------------------
            // Superhero image
            //-----------------------------------
            Positioned(
              left: 20,
              right: 20,
              top: separation * factorChange!,
              //bottom: size.height * 0.35,
              child: Opacity(
                opacity: 1.0 - factorChange!,
                child: Transform.scale(
                  scale: lerpDouble(1, 0.4, factorChange!),
                  child: Hero(
                    tag: 'image_$docName', // Unique tag for image
                    child: Image.asset(
                      'assets/images/vinyldisc.png',
                      width: size.height / 2,
                    ), // Adjust path accordingly
                  ),
                ),
              ),
            ),
            Center(
              child: Positioned(
                top: separation * factorChange!,
                left: 0,
                right: 0, // Adjust the value to position the text vertically
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    //----------------------------------
                    // Superhero Name
                    //----------------------------------
                    FittedBox(
                      child: Hero(
                        tag: 'name_$docName', // Unique tag for name
                        child: Text(
                          docName,
                          style: Theme.of(context).textTheme.headline2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
