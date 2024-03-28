import 'package:flutter/material.dart';

class SettingsSimpleTile extends StatelessWidget {
  final Widget title;

  final Widget? subtitle;

  final TextStyle? titleTextStyle;

  final TextStyle? subtitleTextStyle;

  final Widget? leading;

  final bool enabled;

  final Widget? child;

  final VoidCallback? onTap;


  const SettingsSimpleTile({
    super.key,
    required this.title,
    this.subtitle,
    this.titleTextStyle,
    this.subtitleTextStyle,
    this.child,
    this.enabled = true,
    this.leading,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: leading,
      title: title,
      subtitle: subtitle,
      titleTextStyle: titleTextStyle,
      subtitleTextStyle: subtitleTextStyle,
      enabled: enabled,
      onTap: () {
         _handleTap(context);
      }
      
      ,
      trailing: child != null ? getIcon(context) : Text(''),
    );
  }

  Widget getIcon(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.navigate_next),
      onPressed: enabled ? () => _handleTap(context) : null,
    );
  }

void _handleTap(BuildContext context) {
    onTap?.call();

    if (child != null) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (BuildContext context) => child!,
      ));
    }
  }
}



 