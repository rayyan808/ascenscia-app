import 'package:flutter/material.dart';

class SettingsSwitchTile extends StatefulWidget {
  final String title;
  final Icon icon;
  final String subtitle;
  final bool value;
  final Function(bool onChanged)? onChanged;

  const SettingsSwitchTile(
      {super.key,
      required this.title,
      required this.icon,
      required this.subtitle,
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
        subtitle: Text(widget.subtitle,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Theme.of(context).colorScheme.onBackground)),
        secondary: widget.icon,
        activeColor: Theme.of(context).colorScheme.secondary,
        value: widget.value,
        onChanged: widget.onChanged);
  }
}
