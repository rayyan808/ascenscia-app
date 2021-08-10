import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MainAppBAar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final Widget leading;
  final List<Widget> actions;
  MainAppBAar({required this.title, required this.leading, required this.actions});
  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      title: title ?? Container(),
      actions: this.actions,
      leading: leading ??
          IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: Colors.black,
            ),
            onPressed: () {
              Get.back();
            },
          ),
      backgroundColor: Colors.white,
      brightness: Brightness.light,
      flexibleSpace: null,
      elevation: 0,
    );
  }

  @override
  Size get preferredSize => new Size(100, 60);
}
