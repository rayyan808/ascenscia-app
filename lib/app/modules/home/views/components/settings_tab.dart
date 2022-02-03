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
import 'package:flutter_settings_screens/flutter_settings_screens.dart';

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

  static const keyBTConnect = 'key-bt-connect';
  static const keyVADSensitivty = 'key-vad-sensitivity';
  static const keyBTAudioMode = 'key-bt-audio-mode';
  static const keyCutOff = 'key-silence-count';
  static const keyVADReactivation = 'key-vad-reactivation';
  static const keyLanguage = 'key-language';
  static const keyBTProfile = 'key-bt-profile';


  var _isSelected = false;
  var _isDisabled = false;
  var _nightMode = false;
  var _lowPassSlider = 5.0;
  var _silenceWindowSlider = 1.0;









  @override
  Widget build(BuildContext context) => Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(10),
          children: [
            SettingsGroup(
              title: 'General',
              children: <Widget>[
                    buildLanguage(),
                buildBluetoothConnect(),
              ],
            ),
            SettingsGroup(
              title: 'Bluetooth advanced',
              children: <Widget>[
                buildBluetoothAudio(),
                buildBTProfile(),
              ],
            ),
            SettingsGroup(
              title: 'Voice',
              children: <Widget>[
                buildVADSensitivity(),
                buildVADCuttoff(),
                buildVADReactivation(),
              ],
            ),
          ],
        ),
      )

      // child: Column(
      //   children: [
      //     Expanded(
      //         child: Container(
      //       child: Column(
      //         children: [
      //           SizedBox(
      //             height: 50,
      //           ),
      //           SizedBox(
      //             height: 30,
      //           ),
      //             Container(
      //                 child : io.Platform.isIOS ?
      //                     Column(
      //                       children: [
      //                         Slider(
      //                           value: _silenceWindowSlider,
      //                           max: 100,
      //                           divisions: 20,
      //                           label: "SW ${(_silenceWindowSlider / 10.round())
      //                               .toString()}",
      //                           onChanged: (double value) {
      //                             setState(() {
      //                               controller.setSilenceWindow(value);
      //                               _silenceWindowSlider = value;
      //                             });
      //                           },
      //                         ),
      //                         SizedBox(
      //                           height: 20,
      //                         ),
      //                         Slider(
      //                           value: _lowPassSlider,
      //                           max: 100,
      //                           divisions: 20,
      //                           label: "LP ${_lowPassSlider.round() * (0.01)}",
      //                           onChanged: (double value) {
      //                             setState(() {
      //                               controller.setLowPass(value);
      //                               _lowPassSlider = value;
      //                             });
      //                           },
      //                         )
      //                       ]
      //                     ) :
      //                 SizedBox(
      //                   height: 10,
      //                 ),
      //             ),
      //           SwitchListTile(
      //             value: _isSelected,
      //             onChanged: _isDisabled
      //                 ? null
      //                 : (bool newValue) async {
      //                     var result = await bluetoothService.attemptSwitch();
      //                     if (result == null) {
      //                       setState(() {
      //                         _isDisabled = true;
      //                       });
      //                     } else {
      //                       setState(() {
      //                         _isSelected = result;
      //                       });
      //                     }
      //                     //@TODO: Settings Tab will need a controller, too much back-end logic for a Stateful Widget
      //                   },
      //             title: _isDisabled
      //                 ? Text('Unsupported device')
      //                 : Text('Use Bluetooth Microphone'),
      //             secondary: const Icon(Icons.bluetooth_audio_outlined),
      //           ),
      //           // SwitchListTile(
      //           //   value: _nightMode,
      //           //   onChanged: (bool newValue) {
      //           //     setState(() {
      //           //       _nightMode = newValue;
      //           //     });
      //           //   },
      //           //   title: Text('Night mode'),
      //           //   secondary: const Icon(Icons.nightlight_round_outlined),
      //           // ),
      //           Container(
      //             padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
      //            child :
      //             Row(
      //               //mainAxisAlignment: MainAxisAlignment.spaceBetween,
      //               children: [
      //                 Icon(Icons.language, color: Colors.grey,),
      //                 SizedBox(
      //                   width: 30,
      //                 ),
      //                 DropdownButton<String>(
      //                   value: controller.language,
      //                   style: TextStyle(color: Colors.black),
      //                   items: <String>[
      //                     'English',
      //                     'French',
      //                     'German',
      //                     'Japanese'
      //                   ].map<DropdownMenuItem<String>>((String value) {
      //                     return DropdownMenuItem<String>(
      //                       value: value,
      //                       child: Text(value),
      //                     );
      //                   }).toList(),
      //                   hint: Text(
      //                     "Please choose a language",
      //                     style: TextStyle(
      //                         color: Colors.black,
      //                         fontSize: 16,
      //                         fontWeight: FontWeight.w600),
      //                   ),
      //                   onChanged: (String? value) {
      //                     setState(() {
      //                       controller.language = value!;
      //                       settingsService.setLanguage(value.toString());
      //                     });
      //                   },
      //                 ),
      //               ],
      //             ),
      //           ),
      //         ],
      //       ),
      //     )),
      //     SizedBox(
      //       height: 20,
      //     )
      //   ],
      // ),
    );

  Widget buildLogout() =>  SimpleSettingsTile(
    title: 'Logout',
  subtitle: '',
  leading:  Icon(Icons.logout, color: Colors.grey,),
  onTap: () => print("yeh"),);

  Widget buildBluetoothConnect() =>  SwitchSettingsTile(
    title: 'BT Headset connect',
    subtitle: 'Use microphone of headset',
    leading:  Icon(Icons.bluetooth, color: Colors.grey,),
    enabledLabel: 'Enabled',
    disabledLabel: 'Disabled',
    settingKey: keyBTConnect,
    onChange: (value) {
      debugPrint('Bluetooth connect: $value');
    },);

  Widget buildVADSensitivity() => DropDownSettingsTile<int>(
    title: 'Sensitivty',
    subtitle: 'How strict the engine is in detecting speech',
    settingKey: keyVADSensitivty,
    values: <int, String>{
      2: 'Very strict',
      3: 'Strict',
      4: 'Sensitive',
      5: 'Very sensitive',
          },
      selected: 2,
       onChange: (value) {
          debugPrint('VAD Sensitivity : $value');
          },
          );

  Widget buildLanguage() => DropDownSettingsTile<int>(
    title: 'Language',
    subtitle: 'For note taking',
    settingKey: keyLanguage,
    values: <int, String>{
      2: 'English',
      3: 'French',
      4: 'German',
      5: 'Japanese',
    },
    selected: 2,
    onChange: (value) {
      debugPrint('VAD Sensitivity : $value');
    },
  );

  Widget buildVADCuttoff() => DropDownSettingsTile<int>(
    title: 'Cut off',
    subtitle: 'Time it takes when finished speaking',
    settingKey: keyCutOff,
    values: <int, String>{
      2: 'Very slow',
      3: 'Slow',
      4: 'Medium',
      5: 'Fast',
      6: 'Very fast'
    },
    selected: 4,
    onChange: (value) {
      debugPrint('Cut off set to : $value');
    },
  );

  Widget buildVADReactivation() => DropDownSettingsTile<int>(
    title: 'Reactivation',
    subtitle: 'Time it takes to reset silence count',
    settingKey: keyVADReactivation,
    values: <int, String>{
      2: 'Very slow',
      3: 'Slow',
      4: 'Medium',
      5: 'Fast',
      6: 'Very fast'
    },
    selected: 4,
    onChange: (value) {
      debugPrint('VAD reactivation set to : $value');
    },
  );


  Widget buildBluetoothAudio() => DropDownSettingsTile<int>(
    title: 'BT Mode',
    settingKey: keyBTAudioMode,
    values: <int, String>{
      2: 'Normal',
      3: 'Communication',
    },
    selected: 2,
    onChange: (value) {
      debugPrint('BT Mode set to : $value');
    },
  );

  Widget buildBTProfile() => DropDownSettingsTile<int>(
    title: 'BT Profile',
    subtitle: 'Advanced',
    settingKey: keyBTProfile,
    values: <int, String>{
      2: 'Headset',
      3: 'Hearing Aid',
      4: 'AD2P',
      5: 'GATT',
      6: 'HID Device',
      7: 'SAP',
      8: 'GATT Server'
    },
    selected: 2,
    onChange: (value) {
      debugPrint('The BT profile set to : $value');
    },
  );


  }
