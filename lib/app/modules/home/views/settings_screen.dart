import 'package:flutter/material.dart';

class AscensciaSettingsScreen extends StatelessWidget {
  final String title;
  final List<Widget> children;

  AscensciaSettingsScreen({
    this.title = 'Settings',
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
        appBar: AppBar(
          title: Text(title),
        ),
        body: ListView.builder(
          shrinkWrap: true,
          itemCount: children.length,
          itemBuilder: (BuildContext context, int index) {
            return children[index];
          },
        ),
    );
  }
}
