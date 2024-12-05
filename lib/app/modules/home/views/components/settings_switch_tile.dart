import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/confirm_dialog.dart';
import 'package:flutter/material.dart';

class SettingsSwitchTile extends StatefulWidget {
  final String title;
  final Widget? leading;
  final String? subtitle;
  final bool? switchValue;
  final bool value;
  final Function(bool onChanged) onChanged;
  final bool compact;
  final bool isThreeLine;
  final ConfirmDialog? confirmDialog;

  const SettingsSwitchTile(
      {super.key,
      required this.title,
      this.leading,
      this.subtitle,
      this.switchValue,
      required this.value,
      required this.onChanged,
      this.isThreeLine = false,
      this.compact = false,
      this.confirmDialog});

  @override
  State<SettingsSwitchTile> createState() => _SettingsSwitchTileState();
}

class _SettingsSwitchTileState extends State<SettingsSwitchTile> {
  late bool _value;

  @override
  void initState() {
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
        onChanged: (newValue) {
          _handleSwitchChange(newValue);
        });
  }

  Future<bool?> showConfirmDialog() async {
    if (widget.confirmDialog == null) return null;
    return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => widget.confirmDialog!);
  }

  Future<void> _handleSwitchChange(bool? value) async {
    if (value == null) return;
    if (widget.confirmDialog == null || await showConfirmDialog() == true) {
      setState(() {
        widget.onChanged.call(value);
        _value = value;
      });
    }
  }
}
