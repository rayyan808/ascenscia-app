import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/settings/settings_observer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsDropDownTile<T> extends StatefulWidget {
  final String title;
  final String subtitle;
  final T selected;
  final Map<T, String> values;
  final String cacheKey;

  final Widget? leading;

  final bool enabled;

  final Function(T) onChange;

  SettingsDropDownTile({
    required this.title,
    required this.selected,
    required this.values,
    this.enabled = true,
    required this.onChange,
    this.subtitle = '',
    this.leading,
    required this.cacheKey,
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
    return Column(children: <Widget>[
      GetBuilder<HomeController>(
        builder: (_) => SettingsValueListenableBuilder(
            cacheKey: widget.cacheKey,
            defaultValue: widget.selected,
            builder: (BuildContext context, T value, Function(T) onChanged) {
              return ListTile(
                title: Text(widget.title),
                subtitle: Text(widget.subtitle),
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
              );
            }),
      )
    ]);
  }

  Future<void> _handleDropDownChange(T? value) async {
    if (value == null) return;
    _selectedValue = value;
    setState(() {
      widget.onChange.call(value);
    });
    controller.getSettings();
    controller.update();
  }
}
