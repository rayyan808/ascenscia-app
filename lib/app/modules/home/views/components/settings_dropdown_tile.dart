import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsDropDownTile<T> extends StatefulWidget {
  final String title;
  final String subtitle;
  final T selected;
  final Map<T, String> values;
  final Widget? leading;
  final bool enabled;
  final bool isThreeLine;
  final Function(T) onChanged;

  SettingsDropDownTile({
    required this.title,
    required this.selected,
    required this.values,
    this.enabled = true,
    required this.onChanged,
    this.subtitle = '',
    this.leading,
    this.isThreeLine = true,
  });

  @override
  _SettingsDropDownTileState<T> createState() =>
      _SettingsDropDownTileState<T>();
}

class _SettingsDropDownTileState<T> extends State<SettingsDropDownTile<T>> {
  late T _selectedValue;
  HomeController controller = Get.find();

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.selected;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        GetBuilder<HomeController>(
          builder: (_) => ListTile(
            isThreeLine: widget.isThreeLine,
            title: Text(widget.title,
                style: TextStyle(fontWeight: FontWeight.w500)),
            subtitle: Text(widget.subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onBackground)),
            leading: widget.leading,
            enabled: widget.enabled,
            trailing: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                  value: _selectedValue,
                  onChanged: (newValue) => _handleDropDownChange(newValue),
                  items: widget.values.entries.map((map) {
                    return DropdownMenuItem(
                      value: map.key,
                      child: Text(map.value),
                    );
                  }).toList()),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleDropDownChange(T? value) async {
    if (value == null) return;
    _selectedValue = value;
    setState(() {
      widget.onChanged.call(value);
    });
    controller.getSettings();
    controller.update();
  }
}
