import 'package:flutter/material.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.heightOf(context),
      decoration: BoxDecoration(color: Colors.amber),
    );
  }
}
