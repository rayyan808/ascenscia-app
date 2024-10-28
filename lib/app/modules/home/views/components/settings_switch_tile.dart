import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:flutter/material.dart';

class SettingsSwitchTile extends StatefulWidget {
  final HomeController homeController;
  final String title;
  final Widget? leading;
  final String? subtitle;
  final bool value;
  final Function(bool onChanged) onChanged;
  final bool compact;
  final bool isThreeLine;

  const SettingsSwitchTile({
    super.key,
    required this.homeController,
    required this.title,
    this.leading,
    this.subtitle,
    required this.value,
    required this.onChanged,
    this.isThreeLine = false,
    this.compact = false,
  });

  @override
  State<SettingsSwitchTile> createState() => _SettingsSwitchTileState();
}

class _SettingsSwitchTileState extends State<SettingsSwitchTile> {
  late HomeController homeController;
  late bool _value;

  @override
  void initState() {
    homeController = widget.homeController;
    _value = widget.value;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
        isThreeLine: widget.isThreeLine,
        visualDensity:
            widget.compact ? VisualDensity.compact : VisualDensity.standard,
        title:
            Text(widget.title, style: TextStyle(fontWeight: FontWeight.w500)),
        subtitle: widget.subtitle != null
            ? Text(widget.subtitle!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onBackground))
            : null,
        secondary: widget.leading,
        activeColor: Theme.of(context).colorScheme.secondary,
        value: _value,
        onChanged: (newValue) => _handleSwitchChange(newValue));
  }

  Future<void> _handleSwitchChange(bool? value) async {
    if (value == null) return;
    _value = value;
    setState(() {
      widget.onChanged.call(value);
    });
    homeController.getSettings();
    homeController.update();
  }
}
