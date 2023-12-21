import 'package:ascenscia/app/utilities/hex_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ExperimentAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final Widget leading;
  final List<Widget> actions;
  ExperimentAppBar(
      {required this.title, required this.leading, required this.actions});
  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: true,
      title: title,
      actions: this.actions,
      leadingWidth: 120,
      leading: leading,
      backgroundColor: Theme.of(context).colorScheme.background,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      flexibleSpace: null,
      elevation: 0,
    );
  }

  @override
  Size get preferredSize => new Size(100, 60);
}
