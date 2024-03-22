import 'package:flutter/material.dart';

class SettingsSwitchTile extends StatefulWidget {
  final String title;
  final Icon icon;
  final String subtitleOne;
  final String? subtitleTwo;
  final bool value;
  final Function(bool onChanged)? onChanged;

  const SettingsSwitchTile(
      {super.key,
      required this.title,
      required this.icon,
      required this.subtitleOne,
      this.subtitleTwo,
      required this.value,
      this.onChanged});

  @override
  State<SettingsSwitchTile> createState() => _SettingsSwitchTileState();
}

class _SettingsSwitchTileState extends State<SettingsSwitchTile> {
  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
        title:
            Text(widget.title, style: TextStyle(fontWeight: FontWeight.w500)),
        subtitle: widget.subtitleTwo == null ? Text(widget.subtitleOne,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onBackground)) : 
                    widget.value
            ? Text(widget.subtitleOne,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onBackground))
            : Text('Disabled',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onBackground)),
        secondary: widget.icon,
        activeColor: Theme.of(context).colorScheme.secondary,
        value: widget.value,
        onChanged: widget.onChanged);
  }
}
