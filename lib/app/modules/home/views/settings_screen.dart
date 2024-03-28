import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AscensciaSettingsScreen extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final HomeController controller = Get.find();

  AscensciaSettingsScreen({
    this.title = 'Settings',
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (_) => Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: _onBackPressed),
          title: Text(title),
        ),
        body: ListView.builder(
          shrinkWrap: true,
          itemCount: children.length,
          itemBuilder: (BuildContext context, int index) {
            return children[index];
          },
        ),
      ),
    );
  }

  void _onBackPressed() {
    controller.getSettings();
    controller.update();
    Get.back();
  }
}
