import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/widgets/in_app_web_viewer.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class WebViewer extends StatefulWidget {
  WebViewer(ExperimentController controller) {
    this.experimentController = controller;
    this.settingsService = Get.find<SettingsService>();
  }
  late final SettingsService settingsService;
  late final ExperimentController experimentController;
  @override
  _WebViewerState createState() => new _WebViewerState();
}

class _WebViewerState extends State<WebViewer> {
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Original protocol"),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: Stack(
                children: [
                  InAppWebViewer(
                      url:
                          widget.experimentController.state.originalProtocolUrl,
                      headers: {
                        "Authorization":
                            widget.settingsService.currentSettings.accessToken
                      },
                      buttonBar: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
