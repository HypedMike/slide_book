import 'package:flutter/material.dart';
import 'package:slide_book/internals/shared/components/sidebar.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(children: [Sidebar()]);
  }
}
