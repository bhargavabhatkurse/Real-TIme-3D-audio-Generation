import 'package:flutter/material.dart';

class ContactView extends StatelessWidget {
  const ContactView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10, left: 20, right: 80),
      child: Column(
        children: [
          SizedBox(
            height: 50,
          ),
          Text(
            "Nunc at erat sit amet nunc efficitur cursus in nec urna.",
            style: TextStyle(
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
