import 'dart:io';

import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_dropdown_tile.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_simple_tile.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_switch_tile.dart';
import 'package:ascenscia/app/modules/home/views/settings_screen.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_settings_screens/flutter_settings_screens.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SettingsTab extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _SettingsTabWithState();
  }
}

class _SettingsTabWithState extends State<SettingsTab> {
  SettingsService settingsService = Get.find();
  HomeController controller = Get.find();

  final settingsBox = GetStorage();


  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
          children: [
            SizedBox(
              height: 5,
            ),
            Center(
              child: Text("Version number: ${controller.version}",
                  style: Theme.of(context).textTheme.labelLarge!.copyWith(
                      color: Theme.of(context).colorScheme.secondary)),
            ),
            SettingsGroup(
              title: '',
              children: <Widget>[
                Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                            color: Theme.of(context).colorScheme.background,
                            blurRadius: 0.5,
                            spreadRadius: 0.5,
                            offset: Offset(1, 1))
                      ],
                      borderRadius: BorderRadius.circular(20),
                      color: Theme.of(context).colorScheme.surface,
                    ),
                    child: Column(
                      children: [
                        buildWakewordOld(),
                        buildLanguage(),
                        Platform.isAndroid ? buildBTConnect() : Container(),
                        buildPrivateMode(),
                        //buildLockButton(),
                        buildVoice(),
                        buildBTAdvanced(),
                        buildDarkModeButton(),
                        Platform.isIOS ? buildTutorial() : Container(),
                        buildTermsOfService(),
                        // buildLogoutEln(),
                        // buildLogout(),
                      ],
                    ))
              ],
            ),
          ],
        ),
      ));

  Widget buildBTAdvanced() => SettingsSimpleTile(
      title: Text('Bluetooth advanced'),
      subtitle: Text('Mode, profile'),
      icon: Icon(
        Icons.bluetooth,
        color: Theme.of(context).iconTheme.color,
      ),
      child: AscensciaSettingsScreen(
        title: 'Bluetooth Advanced',
        children: <Widget>[
          buildBluetoothAudio(),
          buildBTProfile(),
        ],
      ));

  Widget buildVoice() => SettingsSimpleTile(
      title: Text('Voice'),
      subtitle: Text('Sensitivity, Cut off, Gap, Voice Speed'),
      icon: Icon(
        Icons.keyboard_voice,
        color: Theme.of(context).iconTheme.color,
      ),
      child: AscensciaSettingsScreen(
        title: 'Voice settings',
        children: <Widget>[
          buildVADSensitivity(),
          buildVADCuttoff(),
          buildVADReactivation(),
          buildVoiceSpeed(),
        ],
      ));

  Widget buildLanguage() => SettingsSimpleTile(
      title: Text('Language'),
      subtitle: Text('Commands, Translation, Responses, Protocol'),
      icon: Icon(
        Icons.language,
        color: Theme.of(context).iconTheme.color,
      ),
      child: AscensciaSettingsScreen(
        title: 'Language settings',
        children: <Widget>[
          buildASRLanguage(),
          buildTranslation(),
          buildTTSLanguage(),
          buildProtocolTTSLanguage(),
        ],
      ));

  // TODO: Remove -> unused
  // Widget buildLogout() => SimpleSettingsTile(
  //     title: 'Logout',
  //     subtitle: '',
  //     leading: Icon(
  //       Icons.logout,
  //       color: Colors.redAccent,
  //     ),
  //     onTap: () => {controller.logoutFromElementa()});

  // TODO: Remove -> unused
  // Widget buildLogoutEln() => SimpleSettingsTile(
  //     title: 'Logout from connection',
  //     subtitle: '',
  //     leading: Icon(R
  //       Icons.logout,
  //       color: Theme.of(context).iconTheme.color,
  //     ),
  //     onTap: () => {controller.logoutFromELN()});

  Widget buildTutorial() => SettingsSimpleTile(
      title: Text('Tutorial'),
      subtitle: Text(''),
      icon: Icon(Icons.help),
      onTap: () => {controller.tutorial()});

  Widget buildBTConnect() => SettingsSimpleTile(
      title: Text('Bluetooth'),
      subtitle: controller.bluetoothAvailable
          ? Text('Available')
          : Text(
              'Not available'), //@TODO Variable for paired add connected to the list of possbilities
      icon: Icon(
        Icons.bluetooth,
        color: Theme.of(context).iconTheme.color,
      ),
      onTap: () => {
            // GO TO SETTINGS,
            controller.redirectToBluetoothSettings(),
          });

  Widget buildBluetoothConnect() => controller.bluetoothToggleStatus == false
      ? SwitchSettingsTile(
          title: 'BT Headset connect',
          subtitle: controller.bluetoothAvailable
              ? 'Use BT Microphone'
              : 'BT turned off',
          leading: Icon(
            Icons.bluetooth,
            color: Theme.of(context).iconTheme.color,
          ),
          enabled: controller.bluetoothAvailable,
          defaultValue: false,
          enabledLabel: 'Enabled',
          disabledLabel: 'Disabled',
          settingKey: 'key-bt-connect',
          onChange: (value) async {
            controller.redirectToBluetoothSettings();
            setState(() {
              Settings.setValue('key-bt-connect', value);
            });
          },
        )
      : SwitchSettingsTile(
          title: 'BT Headset connect',
          subtitle: controller.bluetoothAvailable
              ? 'Use BT Microphone'
              : 'BT turned off',
          leading: Icon(
            Icons.bluetooth,
            color: Theme.of(context).iconTheme.color,
          ),
          enabled: controller.bluetoothAvailable,
          defaultValue: true,
          enabledLabel: 'Enabled',
          disabledLabel: 'Disabled',
          settingKey: 'key-bt-connect',
          onChange: (value) async {
            //value = await controller.attemptSwitch();
            controller.redirectToBluetoothSettings();
            setState(() {
              Settings.setValue('key-bt-connect', value);
            });
          },
        );

  // TODO: Remove -> unused
  // Widget buildLockButton() => SwitchSettingsTile(
  //     title: 'Show lock screen button',
  //     subtitle: 'Alternative to user locking their screen',
  //     leading: Icon(
  //       Icons.lock,
  //       color: Theme.of(context).iconTheme.color,
  //     ),
  //     enabled: true,
  //     defaultValue: settingsService.getLockscreenOverlay(),
  //     settingKey: 'key-lock-button',
  //     onChange: (value) async {
  //       setState(() {
  //         Settings.setValue('key-lock-button', value);
  //         settingsService.setLockscreenOverlay(value);
  //         debugPrint('lock is : $value');
  //       });
  //     });

  Widget buildPrivateMode() => SettingsSwitchTile(
      title: 'Private mode',
      subtitleOne: 'Turn off protocolize, summarize, and translation',
      icon: Icon(
        Icons.construction,
        color: Theme.of(context).iconTheme.color,
      ),
      value: !settingsService.getDataPrivacy(),
      onChanged: (value) async {
        setState(() {
          settingsService.setDataPrivacy(!value);
        });
      });

  Widget buildDarkModeButton() => SettingsSwitchTile(
        title: SettingsTitle.darkMode,
        icon: Icon(
          Icons.sunny,
          color: Theme.of(context).iconTheme.color,
        ),
        subtitleOne: 'Enabled',
        subtitleTwo: 'Disabled',
        value: settingsService.getDarkMode(),
        onChanged: (bool value) async {
          setState(() {
            controller.setDarkMode(value);
          });
        },
      );

  Widget buildVADSensitivity() => DropDownSettingsTile<int>(
        title: 'Sensitivty',
        subtitle: 'How strict the engine is in detecting speech',
        settingKey: 'key-vad',
        values: <int, String>{
          2: 'Very strict',
          3: 'Strict',
          4: 'Sensitive',
          5: 'Very sensitive',
        },
        selected: 2,
        onChange: (value) {
          controller.setVADSensitivity(value);
          debugPrint('VAD Sensitivity : $value');
        },
      );

  Widget buildVoiceSpeed() => DropDownSettingsTile<int>(
        title: 'Voice speed',
        subtitle: 'How fast Ascenscia reads protocol steps',
        settingKey: 'key-vad-voice-speed',
        values: <int, String>{
          2: 'Very slow',
          3: 'Slow',
          4: 'Medium',
          5: 'Fast',
          6: 'Very fast'
        },
        selected: 4,
        onChange: (value) {
          controller.setVoiceSpeed(value);
          debugPrint('Voice speed set to : $value');
        },
      );

  // TODO: remove later -> former Widget
  // Widget buildASRLanguageOld() => DropDownSettingsTile<int>(
  //       title: 'Language',
  //       subtitle: 'For speech recognition and commands',
  //       settingKey: 'key-language',
  //       values: <int, String>{
  //         2: 'English',
  //         3: 'French',
  //         4: 'Spanish',
  //         5: 'German',
  //         6: 'Finnish'
  //       },
  //       enabled: settingsService.getOnPremiseMode() ? false : true,
  //       selected: controller.languageIndex,
  //       onChange: (value) {
  //         controller.setLanguage(UiConstants.languageEncodings[value]!);
  //         debugPrint('Language : $value');
  //       },
  //     );

  Widget buildASRLanguage() => DropDownSettingsTile<int>(
        title: 'Language',
        subtitle: 'For speech recognition and commands',
        settingKey: 'key-language',
        values: <int, String>{
          2: 'English',
          3: 'French',
          4: 'Spanish',
          5: 'German',
          6: 'Finnish'
        },
        enabled: settingsService.getOnPremiseMode() ? false : true,
        selected: controller.languageIndex,
        onChange: (value) {
          controller.setLanguage(UiConstants.languageEncodings[value]!);
          debugPrint('Language : $value');
        },
      );

  // TODO: Remove later -> former widget
  Widget buildWakewordOld() => DropDownSettingsTile<int>(
        title: 'Wakeword',
        leading: Icon(
          Icons.record_voice_over_rounded,
          color: Theme.of(context).iconTheme.color,
        ),
        subtitle: 'to activate commands',
        settingKey: 'key-wakeword',
        values: <int, String>{2: 'Ascenscia', 3: 'Hey Elly', 4: 'Elementa'},
        selected: controller.wakewordIndex,
        onChange: (value) {
          controller.setWakeword(UiConstants.wakewordEncodings[value]!);
          debugPrint('Wakeword : $value');
        },
      );

  Widget buildWakeword() => 
    SettingsDropDownTile<int>(
          title: 'Wakeword',
          leading: Icon(
            Icons.record_voice_over_rounded,
            color: Theme.of(context).iconTheme.color,
          ),
          cacheKey: 'key-wakeword',
          subtitle: 'to activate commands',
          values: <int, String>{2: 'Ascenscia', 3: 'Hey Elly', 4: 'Elementa'},
          selected: controller.wakewordIndex,
          onChange: (value) {
            controller.setWakeword(UiConstants.wakewordEncodings[value]!);
            settingsBox.write('key-wakeword', value);
            debugPrint('Wakeword : $value');
          },
  );

  // TODO: Remove later -> former widget
  // Widget buildTranslationOld() => DropDownSettingsTile<int>(
  //       title: 'Translation language',
  //       subtitle: 'Language to translate your notes',
  //       settingKey: 'key-translation',
  //       values: <int, String>{
  //         2: 'English',
  //         3: 'French',
  //         4: 'Japanese',
  //         5: 'German',
  //       },
  //       enabled: settingsService.getOnPremiseMode() ? false : true,
  //       selected: controller.translationIndex,
  //       onChange: (value) {
  //         controller.setTranslationLanguage(
  //             UiConstants.languageEncodingsTranslation[value]!);
  //         debugPrint('Translation language : $value');
  //       },
  //     );

  Widget buildTranslation() => SettingsDropDownTile<int>(
        title: 'Translation language',
        subtitle: 'Language to translate your notes',
        cacheKey: 'key-translation',
        values: <int, String>{
          2: 'English',
          3: 'French',
          4: 'Japanese',
          5: 'German',
        },
        enabled: settingsService.getOnPremiseMode() ? false : true,
        selected: controller.translationIndex,
        onChange: (value) {
          controller.setTranslationLanguage(
              UiConstants.languageEncodingsTranslation[value]!);
          debugPrint('Translation language : $value');
        },
      );

  // TODO: Remove later -> former widget
  // Widget buildTTSLanguageOld() => DropDownSettingsTile<int>(
  //       title: 'General TTS language',
  //       subtitle: 'Text-to-speech language',
  //       settingKey: 'key-general-narration-language',
  //       values: <int, String>{
  //         2: 'English',
  //         3: 'French',
  //         4: 'Spanish',
  //         5: 'German'
  //       },
  //       selected: 2,
  //       enabled: settingsService.getOnPremiseMode() ? false : true,
  //       onChange: (value) {
  //         controller.setTTSLanguage(UiConstants.languageEncodings[value]!);
  //         debugPrint('General TTS language : $value');
  //       },
  //     );

  Widget buildTTSLanguage() => SettingsDropDownTile<int>(
        title: 'General TTS language',
        subtitle: 'Text-to-speech language',
        cacheKey: 'key-general-narration-language',
        values: <int, String>{
          2: 'English',
          3: 'French',
          4: 'Spanish',
          5: 'German'
        },
        selected: 2,
        enabled: settingsService.getOnPremiseMode() ? false : true,
        onChange: (value) {
          controller.setTTSLanguage(UiConstants.languageEncodings[value]!);
          debugPrint('General TTS language : $value');
        },
      );

  // TODO: Remove later -> former widget
  // Widget buildProtocolTTSLanguageOld() => DropDownSettingsTile<int>(
  //       title: 'Protocol language',
  //       subtitle: 'Text-to-speech language',
  //       settingKey: 'key-protocol-narration-language',
  //       values: <int, String>{
  //         2: 'English',
  //         3: 'French',
  //         4: 'Spanish',
  //         5: 'German'
  //       },
  //       selected: 2,
  //       enabled: settingsService.getOnPremiseMode() ? false : true,
  //       onChange: (value) {
  //         controller
  //             .setProtocolTTSLanguage(UiConstants.languageEncodings[value]!);
  //         debugPrint('Protocol TTS language : $value');
  //       },
  //     ); 

  Widget buildProtocolTTSLanguage() => SettingsDropDownTile<int>(
        title: 'Protocol language',
        subtitle: 'Text-to-speech language',
        cacheKey: 'key-protocol-narration-language',
        values: <int, String>{
          2: 'English',
          3: 'French',
          4: 'Spanish',
          5: 'German'
        },
        selected: 2,
        enabled: settingsService.getOnPremiseMode() ? false : true,
        onChange: (value) {
          controller
              .setProtocolTTSLanguage(UiConstants.languageEncodings[value]!);
          debugPrint('Protocol TTS language : $value');
        },
      ); 

  Widget buildVADCuttoff() => DropDownSettingsTile<int>(
        title: 'Cut off time',
        subtitle:
            'Time it takes the assistant to automatically stop recording after you stopped dictating',
        settingKey: 'key-cutt-off',
        values: <int, String>{
          2: 'Very slow (5s)',
          3: 'Slow (4s)',
          4: 'Medium (3s)',
          5: 'Fast (2s)',
          6: 'Very fast (1s)'
        },
        selected: 4,
        onChange: (value) {
          controller.setVADCutOff(value);
          debugPrint('Cut off set to : $value');
        },
      );

  Widget buildVADReactivation() => DropDownSettingsTile<int>(
        title: 'Reactivation',
        subtitle: 'Time it takes to reset silence count',
        settingKey: 'key-vad-reactivation',
        values: <int, String>{
          2: 'Very slow',
          3: 'Slow',
          4: 'Medium',
          5: 'Fast',
          6: 'Very fast'
        },
        selected: 4,
        onChange: (value) {
          controller.setVADReactivation(value);
          debugPrint('VAD reactivation set to : $value');
        },
      );

  Widget buildBluetoothAudio() => DropDownSettingsTile<int>(
        title: 'BT Mode',
        settingKey: 'key-bt-mode',
        values: UiConstants.bluetoothProfiles,
        selected: 2,
        onChange: (value) {
          debugPrint('BT Mode set to : $value');
          controller.setBluetoothProfile(UiConstants.bluetoothProfiles[value]!);
        },
      );

  Widget buildBTProfile() => DropDownSettingsTile<int>(
        title: 'BT Profile',
        subtitle: 'Advanced',
        settingKey: 'key-bt-profile',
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

  Widget buildTermsOfService() => SettingsSwitchTile(
        title: SettingsTitle.termsOfService,
        icon: Icon(
          Icons.check,
          color: Theme.of(context).iconTheme.color,
        ),
        subtitleOne: SettingsSubtitle.accepted,
        value: settingsService.agreementSigned(),
        onChanged: (bool value) async {
          var confirmSetAgreement = await Get.dialog(ConfirmDialog(
              title: DialogTitle.areYouSure,
              content: DialogMessage.acceptAgreement));
          if (confirmSetAgreement == true) {
            settingsService.setAgreementSigned(value);
            settingsService.saveSettings();
            Get.offAllNamed(Routes.SPLASH);
          }
          ;
        },
      );
}
