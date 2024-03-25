import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';


  // TODO: Should this be setStorag or using the service
 final box = GetStorage();

class SettingsValueListenableBuilder<T> extends StatefulWidget {
  final String cacheKey;
  final T defaultValue;
  final builder;

  const SettingsValueListenableBuilder(
      {super.key,
      required this.cacheKey,
      required this.defaultValue,
      required this.builder});

  @override
  State<SettingsValueListenableBuilder> createState() =>
      _SettingsValueListenableBuilderState();
}

class _SettingsValueListenableBuilderState<T>
    extends State<SettingsValueListenableBuilder> {
  T? value;

  String get cacheKey => widget.cacheKey;

  T get defaultValue => widget.defaultValue;


  late NewValueNotifier<T> notifier;



  @override
  void initState() {
    super.initState();

    final containsKey = box.read('cacheKey') ?? false;
    if (!containsKey) {
      box.write(cacheKey, defaultValue);
    }

    value = box.read(cacheKey);

    notifier = NewValueNotifier<T>(cacheKey, value);


  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<T>(
      valueListenable: notifier,
      builder: (BuildContext context, T value, Widget? child) {
        return widget.builder(context, value, onChange);
      },
    );
  }

  void onChange(T newValue) {
    notifier.value = newValue;
  }
}

class NewValueNotifier<T> extends ValueNotifier<T> {
  final String key;

  NewValueNotifier(this.key, value) : super(value);

  set value(T newValue) {
    print('newValue $newValue');
    super.value = newValue;
    box.write(key, value);
    
  }

  @override
  void notifyListeners() {
    super.notifyListeners();
  }

  @override
  String toString() {
    return '\n{Key: \n\tkey: $key  \n\tvalue: $value\n}';
  }
}
