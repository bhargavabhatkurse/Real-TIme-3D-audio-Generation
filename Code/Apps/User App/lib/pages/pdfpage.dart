import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PDFPage extends StatelessWidget {
  final String title;
  final String pdfAssetPath;

  PDFPage(this.title, this.pdfAssetPath);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: Colors.black,
        title: Text(
          title,
          style: TextStyle(
              fontSize: 35, fontFamily: "Oswald", color: Colors.amber),
        ), // Use the provided title
      ),
      body: Center(
        child: SfPdfViewer.asset(
          pdfAssetPath, // Use the provided PDF asset path
        ),
      ),
    );
  }
}
