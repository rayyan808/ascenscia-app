import 'package:elementa/app/modules/home/controllers/home_controller.dart';
import 'package:elementa/app/services/bluetooth_service.dart';
import 'package:elementa/app/services/notification_service.dart';
import 'package:elementa/app/services/settings_service.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io' as io;
import 'package:elementa/app/routes/app_pages.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SettingsTab extends StatefulWidget {
  // final AuthModel user;
  // final SettingsModel currentSettings;
  // const SettingsTab({required this.user, required this.currentSettings});

  @override
  State<StatefulWidget> createState() {
    return _SettingsTabWithState();
  }
}

class _SettingsTabWithState extends State<SettingsTab> {
  SettingsService settingsService = Get.find();
  BluetoothService bluetoothService = Get.find();
  NotificationService notificationService = Get.find();
  HomeController controller = Get.find();
  var _isSelected = false;
  var _isDisabled = false;
  var _nightMode = false;
  var _lowPassSlider = 5.0;
  var _silenceWindowSlider = 1.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Expanded(
              child: Container(
            child: Column(
              children: [
                SizedBox(
                  height: 50,
                ),
                SizedBox(
                  height: 30,
                ),
                  Container(
                      child : io.Platform.isIOS ?
                          Column(
                            children: [
                              Slider(
                                value: _silenceWindowSlider,
                                max: 100,
                                divisions: 20,
                                label: "SW ${(_silenceWindowSlider / 10.round())
                                    .toString()}",
                                onChanged: (double value) {
                                  setState(() {
                                    controller.setSilenceWindow(value);
                                    _silenceWindowSlider = value;
                                  });
                                },
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Slider(
                                value: _lowPassSlider,
                                max: 100,
                                divisions: 20,
                                label: "LP ${_lowPassSlider.round() * (0.01)}",
                                onChanged: (double value) {
                                  setState(() {
                                    controller.setLowPass(value);
                                    _lowPassSlider = value;
                                  });
                                },
                              )
                            ]
                          ) :
                      SizedBox(
                        height: 10,
                      ),
                  ),
                // SwitchListTile(
                //   value: _isSelected,
                //   onChanged: _isDisabled
                //       ? null
                //       : (bool newValue) async {
                //           var result = await bluetoothService.attemptSwitch();
                //           if (result == null) {
                //             setState(() {
                //               _isDisabled = true;
                //             });
                //           } else {
                //             setState(() {
                //               _isSelected = result;
                //             });
                //           }
                //           //@TODO: Settings Tab will need a controller, too much back-end logic for a Stateful Widget
                //         },
                //   title: _isDisabled
                //       ? Text('Unsupported device')
                //       : Text('Use Bluetooth Microphone'),
                //   secondary: const Icon(Icons.bluetooth_audio_outlined),
                // ),
                // SwitchListTile(
                //   value: _nightMode,
                //   onChanged: (bool newValue) {
                //     setState(() {
                //       _nightMode = newValue;
                //     });
                //   },
                //   title: Text('Night mode'),
                //   secondary: const Icon(Icons.nightlight_round_outlined),
                // ),
                Container(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
                 child :
                  Row(
                    //mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(Icons.language, color: Colors.grey,),
                      SizedBox(
                        width: 30,
                      ),
                      DropdownButton<String>(
                        value: controller.language,
                        style: TextStyle(color: Colors.black),
                        items: <String>[
                          'English',
                          'French',
                          'German',
                          'Japanese'
                        ].map<DropdownMenuItem<String>>((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        hint: Text(
                          "Please choose a language",
                          style: TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w600),
                        ),
                        onChanged: (String? value) {
                          setState(() {
                            controller.language = value!;
                            settingsService.setLanguage(value.toString());
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )),
          SizedBox(
            height: 20,
          )
        ],
      ),
    );
  }
}
