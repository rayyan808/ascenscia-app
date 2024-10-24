import 'dart:io';

import 'package:ascenscia/app/app_constants.dart';
import 'package:ascenscia/app/modules/home/controllers/home_controller.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_dropdown_tile.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_group.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_simple_tile.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_switch_tile.dart';
import 'package:ascenscia/app/modules/home/views/components/settings_screen.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/confirm_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SettingsTab extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _SettingsTabWithState();
  }
}

class _SettingsTabWithState extends State<SettingsTab> {
  SettingsService settingsService = Get.find();
  HomeController controller = Get.find();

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
                        buildWakewordSettings(),
                        buildLanguageSettings(),
                        Platform.isAndroid ? buildBTConnect() : Container(),
                        buildPrivateModeSettings(),
                        buildVoiceSettings(),
                        buildBTAdvancedSettings(),
                        buildDarkMode(),
                        buildTermsOfService(),
                        kDebugMode ? buildDeveloperSettings() : Container(),
                      ],
                    ))
              ],
            ),
          ],
        ),
      ));

  Widget buildWakewordSettings() => SettingsSimpleTile(
      title: SettingsTitle.wakeword,
      leading: Icon(
        Icons.record_voice_over_rounded,
        color: Theme.of(context).iconTheme.color,
      ),
      child: SettingsScreen(
        title: SettingsTitle.wakeword,
        children: <Widget>[
          buildWakeword(),
        ],
      ));

  Widget buildWakeword() => SettingsDropDownTile<int>(
        title: SettingsTitle.wakeword,
        subtitle: SettingsSubtitle.activateCommands,
        values: <int, String>{
          2: 'Ascenscia',
          3: 'Hey Elly',
          4: 'Jarvis',
          5: 'Sophia'
        },
        selected: controller.wakewordIndex,
        onChanged: (value) {
          controller.setWakeword(UiConstants.wakewordEncodings[value]!);
          print('Wakeword : $value');
        },
      );

  Widget buildLanguageSettings() => SettingsSimpleTile(
      title: SettingsTitle.language,
      leading: Icon(
        Icons.language,
        color: Theme.of(context).iconTheme.color,
      ),
      child: SettingsScreen(
        title: SettingsTitle.languageSettings,
        children: <Widget>[
          buildASRLanguage(),
          buildTranslation(),
          buildTTSLanguage(),
          buildProtocolTTSLanguage(),
        ],
      ));

  Widget buildAccsstoken() => SettingsSimpleTile(
      title: 'Invalidate accesstoken',
      subtitle:
          " ", //@TODO Variable for paired add connected to the list of possbilities
      leading: Icon(
        Icons.code,
        color: Theme.of(context).iconTheme.color,
      ),
      onTap: () async => {
            debugPrint("INVALIDATED TOKEN"),
            settingsService.setAccessToken("invalidtoken"),
            await settingsService.saveSettings(),
          });

  Widget buildASRLanguage() => SettingsDropDownTile<int>(
        title: 'Language',
        subtitle: 'For speech recognition and commands',
        values: <int, String>{
          2: 'English',
          3: 'French',
          4: 'Spanish',
          5: 'German',
          6: 'Finnish'
        },
        enabled: settingsService.getOnPremiseMode() ? false : true,
        selected: controller.languageIndex,
        onChanged: (value) {
          controller
              .setVoiceInputLanguage(UiConstants.languageEncodings[value]!);
          print('Language : $value');
        },
      );

  Widget buildTranslation() => SettingsDropDownTile<int>(
        title: SettingsTitle.translationLanguage,
        subtitle: SettingsSubtitle.languageTranslateNotes,
        values: <int, String>{
          2: 'English',
          3: 'French',
          4: 'Japanese',
          5: 'German',
        },
        enabled: settingsService.getOnPremiseMode() ? false : true,
        selected: controller.translationIndex,
        onChanged: (value) {
          controller.setTranslationLanguage(
              UiConstants.languageEncodingsTranslation[value]!);
          print('Translation language : $value');
        },
      );

  Widget buildTTSLanguage() => SettingsDropDownTile<int>(
        title: SettingsTitle.generalTTSLanguage,
        subtitle: SettingsSubtitle.languageTTS,
        values: <int, String>{
          2: 'English',
          3: 'French',
          4: 'Spanish',
          5: 'German'
        },
        selected: controller.ttsLanguageIndex,
        enabled: settingsService.getOnPremiseMode() ? false : true,
        onChanged: (value) {
          var languageEncoding = UiConstants.languageEncodings[value]!;
          controller.setTTSLanguage(languageEncoding);
          controller.setTTSSpeaker(languageEncoding);
          print(
              'General TTS language : $value, TTS Speaker set to: ${settingsService.getTTSSpeaker()}');
        },
      );

  Widget buildProtocolTTSLanguage() => SettingsDropDownTile<int>(
        title: SettingsTitle.protocolLanguage,
        subtitle: SettingsSubtitle.languageTTS,
        values: <int, String>{
          2: 'English',
          3: 'French',
          4: 'Spanish',
          5: 'German',
          6: 'Finnish',
          7: 'Dutch'
        },
        selected: controller.ttsProtocolLanguageIndex,
        enabled: settingsService.getOnPremiseMode() ? false : true,
        onChanged: (value) {
          controller.setSSMLLanguage(UiConstants.languageEncodings[value]!);
          controller.setSSMLSpeaker(UiConstants.languageEncodings[value]!);
          print(
              'SSML language : $value, SSML Speaker: ${settingsService.getSSMLSpeaker()}');
        },
      );

  Widget buildBTConnect() => SettingsSimpleTile(
      title: SettingsTitle.bluetooth,
      subtitle: controller.bluetoothAvailable
          ? SettingsSubtitle.available
          : SettingsSubtitle
              .notAvailable, //@TODO Variable for paired add connected to the list of possbilities
      leading: Icon(
        Icons.bluetooth,
        color: Theme.of(context).iconTheme.color,
      ),
      onTap: () => {
            // GO TO SETTINGS,
            controller.redirectToBluetoothSettings(),
          });

  Widget buildPrivateModeSettings() => SettingsSimpleTile(
      title: SettingsTitle.privateMode,
      leading: Icon(
        Icons.construction,
        color: Theme.of(context).iconTheme.color,
      ),
      child: SettingsScreen(
        title: SettingsTitle.privateMode,
        children: <Widget>[buildPrivateMode()],
      ));

  Widget buildPrivateMode() => SettingsSwitchTile(
      title: SettingsTitle.privateMode,
      subtitle: SettingsSubtitle.privateTurnOff,
      isThreeLine: true,
      value: !settingsService.getDataPrivacy(),
      onChanged: (value) async {
        setState(() {
          settingsService.setDataPrivacy(!value);
        });
      });

  Widget buildVoiceSettings() => SettingsSimpleTile(
      title: SettingsTitle.voice,
      leading: Icon(
        Icons.keyboard_voice,
        color: Theme.of(context).iconTheme.color,
      ),
      child: SettingsScreen(
        title: 'Voice settings',
        children: <Widget>[
          buildVADSensitivity(),
          buildVADCuttoff(),
          buildVADReactivation(),
          buildVoiceSpeed(),
        ],
      ));

  Widget buildVADSensitivity() => SettingsDropDownTile<int>(
        title: SettingsTitle.sensitivity,
        subtitle: 'How strict the engine is in detecting speech',
        values: <int, String>{
          2: 'Very strict',
          3: 'Strict',
          4: 'Sensitive',
          5: 'Very sensitive',
        },
        selected: controller.voiceSensitivityIndex,
        onChanged: (value) {
          controller.setVADSensitivity(value);
          print('VAD Sensitivity : $value');
        },
      );

  Widget buildVADCuttoff() => SettingsDropDownTile<int>(
        title: SettingsTitle.cutOffTime,
        subtitle:
            'Time it takes the assistant to automatically stop recording after you stopped dictating',
        values: <int, String>{
          2: 'Very slow (5s)',
          3: 'Slow (4s)',
          4: 'Medium (3s)',
          5: 'Fast (2s)',
          6: 'Very fast (1s)'
        },
        selected: controller.voiceCutOffTime,
        onChanged: (value) {
          controller.setVADCutOff(value);
          print('Cut off set to : $value');
        },
      );

  Widget buildVADReactivation() => SettingsDropDownTile<int>(
        title: SettingsTitle.reactivation,
        subtitle: SettingsSubtitle.voiceReactivation,
        values: <int, String>{
          2: 'Very slow',
          3: 'Slow',
          4: 'Medium',
          5: 'Fast',
          6: 'Very fast'
        },
        selected: controller.voiceReactivation,
        onChanged: (value) {
          controller.setVADReactivation(value);
          print('VAD reactivation set to : $value');
        },
      );

  Widget buildVoiceSpeed() => SettingsDropDownTile<int>(
        title: SettingsTitle.voiceSpeed,
        subtitle: SettingsSubtitle.voiceSpeed,
        values: <int, String>{
          2: 'Very slow',
          3: 'Slow',
          4: 'Medium',
          5: 'Fast',
          6: 'Very fast'
        },
        selected: controller.voiceSpeedIndex,
        onChanged: (value) {
          controller.setVoiceSpeed(value);
          print('Voice speed set to : $value');
        },
      );

  Widget buildBTAdvancedSettings() => SettingsSimpleTile(
      title: SettingsTitle.bluetoothAdvanced,
      leading: Icon(
        Icons.bluetooth,
        color: Theme.of(context).iconTheme.color,
      ),
      child: SettingsScreen(
        title: SettingsTitle.bluetoothAdvanced,
        children: <Widget>[
          buildBTAudio(),
          buildBTProfile(),
        ],
      ));

  Widget buildBTAudio() => SettingsDropDownTile<int>(
        title: SettingsTitle.bluetoothMode,
        values: UiConstants.bluetoothProfiles,
        selected: controller.bluetoothProfileIndex,
        onChanged: (value) {
          controller.setBluetoothProfile(value);
          print('BT Mode set to : $value');
        },
      );

  Widget buildBTProfile() => SettingsDropDownTile<int>(
        title: SettingsTitle.bluetoothProfile,
        subtitle: SettingsSubtitle.bluetoothAdvanced,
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
        onChanged: (value) {
          print('The BT profile set to : $value');
        },
      );

  Widget buildDarkMode() => SettingsSwitchTile(
        title: SettingsTitle.darkMode,
        leading: Icon(
          Icons.sunny,
          color: Theme.of(context).iconTheme.color,
        ),
        value: settingsService.getDarkMode(),
        onChanged: (bool value) async {
          setState(() {
            controller.setDarkMode(value);
          });
        },
      );

  Widget buildTermsOfService() => SettingsSwitchTile(
        title: SettingsTitle.termsOfService,
        leading: Icon(
          Icons.check,
          color: Theme.of(context).iconTheme.color,
        ),
        value: settingsService.agreementSigned(),
        onChanged: (bool value) async {
          var confirmSetAgreement = await Get.dialog(ConfirmDialog(
              title: DialogTitle.areYouSure,
              content: DialogMessage.acceptAgreement));
          if (confirmSetAgreement == true) {
            settingsService.setAgreementSigned(value);
            settingsService.saveSettings();
            Navigator.restorablePushNamedAndRemoveUntil(
                Get.context!, Routes.SPLASH, (route) => false);
          }
          ;
        },
      );

  Widget buildDeveloperSettings() => SettingsSimpleTile(
      title: "Developer",
      subtitle: "",
      leading: Icon(
        Icons.code,
        color: Theme.of(context).iconTheme.color,
      ),
      child: SettingsScreen(
        title: 'Developer',
        children: <Widget>[
          buildResetRefreshToken(),
        ],
      ));

  Widget buildResetRefreshToken() => SettingsSwitchTile(
        title: "Change ELN Accesstoken",
        isThreeLine: true,
        subtitle: "",
        value: false,
        onChanged: (bool value) async {
          setState(() {
            if (value) {
              print("Current token invalidated!");
              settingsService.setToken("invalidtoken");
              settingsService.saveSettings();
            }
          });
        },
      );
}
