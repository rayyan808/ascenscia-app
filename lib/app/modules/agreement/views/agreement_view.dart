import 'dart:io';

import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/widgets/in_app_web_viewer.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/agreement_controller.dart';

class AgreementView extends StatefulWidget {
  @override
  _AgreementViewState createState() => _AgreementViewState();
}

class _AgreementViewState extends State<AgreementView> with RestorationMixin {
  late final AgreementController controller;

  // Restorable property to track whether the agreement dialog should be shown
  final RestorableBool shouldShowAgreement = RestorableBool(true);
  RestorableBool agree = RestorableBool(false);

  void _agreeAndSave() {
    controller.agree();
  }

  @override
  String get restorationId => 'agreement_view';

  @override
  void initState() {
    super.initState();
    SettingsService settingsService = getIt<SettingsService>();
    controller = AgreementController(settingsService: settingsService, context: context);
  }

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(shouldShowAgreement, 'showAgreement');
    registerForRestoration(agree, 'agree');
    // You could add more restorable properties here if needed.
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          padding: EdgeInsets.all(20),
          width: double.infinity,
          height: double.infinity,
          decoration:
              BoxDecoration(color: Theme.of(context).colorScheme.background),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: <Widget>[
                      InAppWebViewer(
                          url: Platform.isIOS
                              ? 'https://ascenscia.github.io/privacy/privacy_policy.pdf'
                              : 'https://docs.google.com/gview?embedded=true&url=https://ascenscia.github.io/privacy/privacy_policy.pdf'),
                    ],
                  ),
                ),
                Column(
                  children: [
                    SizedBox(
                      height: 40.0,
                      width: 24.0,
                      child: Checkbox(
                        value: agree.value,
                        onChanged: (value) {
                          setState(() {
                            agree.value = value ?? false;
                          });
                        },
                      ),
                    ),
                    Text(
                      'I have read and accept terms and conditions',
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    ElevatedButton(
                        onPressed: agree.value ? _agreeAndSave : null,
                        child: Text('Continue')),
                  ],
                )
              ],
            ),
          ))));
  }

  @override
  void dispose() {
    shouldShowAgreement.dispose();
    super.dispose();
  }
}
