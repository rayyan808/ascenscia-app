import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/data/api/notebooks/biovia/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/clickup/constants.dart';
import 'package:ascenscia/app/data/api/notebooks/labguru/constants.dart';
import 'package:ascenscia/app/modules/eln/controllers/eln_controller.dart';
import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/eln_login.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/qr_scanner.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/string_extensions.dart';

class ElnLoginView extends StatelessWidget {
  final SettingsService settingsService = getIt<SettingsService>();
  final ElnLoginController elnLoginController = ElnLoginController();
  final ElnController elnController = ElnController();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Builder(
        builder: (context) {
          Eln elnType = Eln.getTypeByTitle(elnController.selectedAPI);

          switch (elnType) {
            case Eln.ElabJournal:
              return ElnLogin(
                title: ElnTitles.elabJournal,
                eln: elnType,
                elnLoginController: elnLoginController,
                qrCode: Container(
                  padding: EdgeInsets.all(30),
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.background),
                  child: SafeArea(
                    child: QRScanner(elnLoginController),
                  ),
                ),
              );
            case Eln.LabGuru:
              elnLoginController.inputURL = LabGuruAPI.defaultURL;
              return ElnLogin(
                title: 'LabGuru',
                eln: elnType,
                imageUrl: ElnImages.labGuru,
                elnLoginController: elnLoginController,
                formItems: [
                  FormItem(
                      hintText: ElnHintText.username,
                      onChanged: (value) {
                        elnLoginController.username =
                            value!.removeAllWhitespace;
                      }),
                  FormItem(
                      hintText: ElnHintText.password,
                      obscureText: true,
                      onChanged: (value) {
                        elnLoginController.password =
                            value!.removeAllWhitespace;
                      }),
                ],
              );
            case Eln.RSpace:
              bool isCustomUrl = false;
              String rSpaceSendUrl = elnLoginController.inputURL = UiConstants
                  .rspaceURLs['RSpace Community']!.removeAllWhitespace;
              return ElnLogin(
                title: ElnTitles.rSpace,
                eln: elnType,
                isCachedNetworkImage: true,
                imageUrl: ElnImages.rSpace,
                elnLoginController: elnLoginController,
                formItems: [
                  FormItem(
                      hintText: "Custom RSpace URL",
                      onChanged: (value) {
                        isCustomUrl
                            ? elnLoginController.inputURL = value!
                            : elnLoginController.inputURL = rSpaceSendUrl;
                      }),
                  FormItem(
                      hintText: 'RSpace API code',
                      onChanged: (value) {
                        elnLoginController.token = value!.removeAllWhitespace;
                      }),
                ],
                dropdownItems: kDebugMode
                    ? ['RSpace Community', 'RSpace Demos', 'Custom']
                    : ['RSpace Community', 'Custom'],
                selectedDropdown: (value) {
                  switch (value) {
                    case 'RSpace Community':
                      isCustomUrl = false;
                      rSpaceSendUrl = elnLoginController.inputURL =
                          UiConstants.rspaceURLs[value]!.removeAllWhitespace;
                    case 'RSpace Demos':
                      isCustomUrl = false;
                      rSpaceSendUrl = elnLoginController.inputURL =
                          UiConstants.rspaceURLs[value]!.removeAllWhitespace;
                    case 'Custom':
                      isCustomUrl = true;
                  }
                },
              );
            case Eln.LabFolder:
              return ElnLogin(
                title: ElnTitles.labFolder,
                eln: elnType,
                imageUrl: ElnImages.labFolder,
                elnLoginController: elnLoginController,
                formItems: null,
              );
            case Eln.ClickUp:
              elnLoginController.inputURL = ClickUpAPI.defaultURL;
              return ElnLogin(
                title: ElnTitles.clickUp,
                eln: elnType,
                imageUrl: ElnImages.clickUp,
                elnLoginController: elnLoginController,
                formItems: [
                  FormItem(
                      hintText: 'ClickUp API Key',
                      onChanged: (value) {
                        elnLoginController.token = value!.removeAllWhitespace;
                      }),
                ]
              );
            case Eln.LabOperator:
              return ElnLogin(
                title: ElnTitles.labOperator,
                eln: elnType,
                imageUrl: ElnImages.labOperator,
                elnLoginController: elnLoginController,
                formItems: [
                  FormItem(
                      hintText: ElnHintText.organizationName,
                      onChanged: (value) {
                        elnLoginController.orgName =
                            value!.toLowerCase().removeAllWhitespace;
                      }),
                ],
              );
            case Eln.Biovia:
              elnLoginController.inputURL = BioviaAPI.defaultURL;
              return ElnLogin(
                title: ElnTitles.biovia,
                eln: elnType,
                imageUrl: ElnImages.biovia,
                elnLoginController: elnLoginController,
                formItems: [
                  FormItem(
                      hintText: ElnHintText.username,
                      onChanged: (value) {
                        elnLoginController.username =
                            value!.removeAllWhitespace;
                      }),
                  FormItem(
                      hintText: ElnHintText.password,
                      obscureText: true,
                      onChanged: (value) {
                        elnLoginController.password =
                            value!.removeAllWhitespace;
                      }),
                  FormItem(
                      initialValue: BioviaAPI.defaultURL,
                      value: elnLoginController.inputURL,
                      hintText: ElnHintText.url,
                      onChanged: (value) {
                        elnLoginController.inputURL =
                            value!.removeAllWhitespace;
                      }),
                ],
              );
            case Eln.ElabFTW:
              return ElnLogin(
                title: ElnTitles.elabFTW,
                eln: elnType,
                imageUrl: ElnImages.elabFTW,
                elnLoginController: elnLoginController,
                formItems: [
                  FormItem(
                      hintText: ElnHintText.connectionUrl,
                      initialValue: "https://",
                      onChanged: (value) {
                        elnLoginController.inputURL =
                            value!.removeAllWhitespace;
                      }),
                  FormItem(
                      hintText: ElnHintText.apiKey,
                      obscureText: true,
                      onChanged: (value) {
                        elnLoginController.apiKey = value!.removeAllWhitespace;
                      }),
                ],
              );
            case Eln.SciNote:
              return ElnLogin(
                title: ElnTitles.sciNote,
                eln: elnType,
                imageUrl: ElnImages.sciNote,
                elnLoginController: elnLoginController,
                formItems: [
                  FormItem(
                      hintText: "Server name",
                      onChanged: (value) {
                        elnLoginController.domainPrefix =
                            value!.removeAllWhitespace.toLowerCase();
                        elnLoginController.inputURL =
                            elnLoginController.inputURL = "https://" +
                                elnLoginController.domainPrefix +
                                ".scinote.net/api/";
                      }),
                  FormItem(
                      hintText: 'SciNote API key',
                      onChanged: (value) {
                        elnLoginController.token = value!.removeAllWhitespace;
                      }),
                ],
              );
          }
        },
      ),
    );
  }
}
