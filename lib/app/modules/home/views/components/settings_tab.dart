import 'dart:io';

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
                        buildWakeword(),
                        buildAccsstoken(),
                        buildLanguage(),
                        Platform.isAndroid ? buildBTConnect() : Container(),
                        buildPrivateMode(),
                        buildVoice(),
                        buildBTAdvanced(),
                        buildDarkModeButton(),
                        buildTermsOfService(),
                        kDebugMode ? buildDeveloperSettings() : Container(),
                      ],
                    ))
              ],
            ),
          ],
        ),
      ));

  Widget buildWakeword() => SettingsDropDownTile<int>(
        title: SettingsTitle.wakeword,
        subtitle: SettingsSubtitle.activateCommands,
        leading: Icon(
          Icons.record_voice_over_rounded,
          color: Theme.of(context).iconTheme.color,
        ),
        values: <int, String>{2: 'Ascenscia', 3: 'Hey Elly', 4: 'Elementa'},
        selected: controller.wakewordIndex,
        onChange: (value) {
          controller.setWakeword(UiConstants.wakewordEncodings[value]!);
          debugPrint('Wakeword : $value');
        },
      );

  Widget buildLanguage() => SettingsSimpleTile(
      title: SettingsTitle.language,
      subtitle: SettingsSubtitle.languageSettings,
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

  Widget buildBTConnect() => SimpleSettingsTile(
      title: 'Bluetooth',
      subtitle: controller.bluetoothAvailable
          ? 'Available'
          : 'Not available', //@TODO Variable for paired add connected to the list of possbilities
      leading: Icon(
        Icons.bluetooth,
        color: Theme.of(context).iconTheme.color,
      ),
      onTap: () => {
            // GO TO SETTINGS,
            controller.redirectToBluetoothSettings(),
          });

  Widget buildAccsstoken() => SimpleSettingsTile(
      title: 'Invalidate accesstoken',
      subtitle:
          " ", //@TODO Variable for paired add connected to the list of possbilities
      leading: Icon(
        Icons.code,
        color: Theme.of(context).iconTheme.color,
      ),
      onTap: () async => {
            debugPrint("INVALIDATED TOKEN"),
            settingsService.setELNAccessToken("invalidtoken"),
            await settingsService.saveSettings(),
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

  Widget buildAudioData() => SwitchSettingsTile(
      title: 'Private mode',
      subtitle: 'Turn off protocolize, summarize, and translation',
      leading: Icon(
        Icons.construction,
        color: Theme.of(context).iconTheme.color,
      ),
      enabled: true,
      defaultValue: true,
      enabledLabel: 'Enabled',
      disabledLabel: 'Disabled',
      settingKey: 'key-audio-data',
      onChange: (value) async {
        setState(() {
          Settings.setValue('key-audio-data', value);
          settingsService.setDataPrivacy(!value);
        });
      });

  Widget buildLockButton() => SwitchSettingsTile(
      title: 'Show lock screen button',
      subtitle: 'Alternative to user locking their screen',
      leading: Icon(
        Icons.lock,
        color: Theme.of(context).iconTheme.color,
      ),
      enabled: true,
      defaultValue: settingsService.getLockscreenOverlay(),
      settingKey: 'key-lock-button',
      onChange: (value) async {
        setState(() {
          Settings.setValue('key-lock-button', value);
          settingsService.setLockscreenOverlay(value);
          debugPrint('lock is : $value');
        });
      });

  Widget buildDarkModeButton() => SwitchSettingsTile(
      title: 'Dark mode',
      leading: Icon(
        Icons.sunny,
        color: Theme.of(context).iconTheme.color,
      ),
      enabled: true,
      enabledLabel: 'Enabled',
      disabledLabel: 'Disabled',
      defaultValue: settingsService.getDarkMode(),
      settingKey: 'key-lock-button',
      onChange: (value) async {
        setState(() {
          controller.setDarkMode(value);
        });
      });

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
        onChange: (value) {
          controller.setTranslationLanguage(
              UiConstants.languageEncodingsTranslation[value]!);
          debugPrint('Translation language : $value');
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
        onChange: (value) {
          controller.setTTSLanguage(UiConstants.languageEncodings[value]!);
          debugPrint('General TTS language : $value');
        },
      );

  Widget buildProtocolTTSLanguage() => SettingsDropDownTile<int>(
        title: SettingsTitle.protocolLanguage,
        subtitle: SettingsSubtitle.languageTTS,
        values: <int, String>{
          2: 'English',
          3: 'French',
          4: 'Spanish',
          5: 'German'
        },
        selected: controller.ttsProtocolLanguageIndex,
        enabled: settingsService.getOnPremiseMode() ? false : true,
        onChange: (value) {
          controller
              .setProtocolTTSLanguage(UiConstants.languageEncodings[value]!);
          debugPrint('Protocol TTS language : $value');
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

  Widget buildPrivateMode() => SettingsSwitchTile(
      title: SettingsTitle.privateMode,
      subtitle: SettingsSubtitle.privateTurnOff,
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

  Widget buildVoice() => SettingsSimpleTile(
      title: SettingsTitle.voice,
      subtitle: SettingsSubtitle.voiceSettings,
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
        icon: Icon(
          Icons.abc,
          color: Theme.of(context).iconTheme.color,
        ),
        subtitle: "",
        value: false,
        onChanged: (bool value) async {
          setState(() {
            if (value) {
              debugPrint("Current token invalidated!");
              settingsService.setToken("invalidtoken");
              settingsService.saveSettings();
            }
          });
        },
      );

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
        onChange: (value) {
          controller.setVADSensitivity(value);
          debugPrint('VAD Sensitivity : $value');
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
        onChange: (value) {
          controller.setVADCutOff(value);
          debugPrint('Cut off set to : $value');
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
        onChange: (value) {
          controller.setVADReactivation(value);
          debugPrint('VAD reactivation set to : $value');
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
        onChange: (value) {
          controller.setVoiceSpeed(value);
          debugPrint('Voice speed set to : $value');
        },
      );

  Widget buildBTAdvanced() => SettingsSimpleTile(
      title: SettingsTitle.bluetoothAdvanced,
      subtitle: SettingsSubtitle.bluetoothSettings,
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
        onChange: (value) {
          controller.setBluetoothProfile(value);
          debugPrint('BT Mode set to : $value');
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
        onChange: (value) {
          debugPrint('The BT profile set to : $value');
        },
      );

  Widget buildDarkModeButton() => SettingsSwitchTile(
        title: SettingsTitle.darkMode,
        icon: Icon(
          Icons.sunny,
          color: Theme.of(context).iconTheme.color,
        ),
        subtitle: settingsService.getDarkMode()
            ? SettingsSubtitle.enabled
            : SettingsSubtitle.disabled,
        value: settingsService.getDarkMode(),
        onChanged: (bool value) async {
          setState(() {
            controller.setDarkMode(value);
          });
        },
      );

  Widget buildTermsOfService() => SettingsSwitchTile(
        title: SettingsTitle.termsOfService,
        icon: Icon(
          Icons.check,
          color: Theme.of(context).iconTheme.color,
        ),
        subtitle: SettingsSubtitle.accepted,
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
