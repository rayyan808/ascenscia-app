import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/eln_login.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/qr_scanner.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElnLoginView extends GetView<ElnLoginController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<ElnLoginController>(
      builder: (loginController) {
        Eln elnType = Eln.getTypeByTitle(
            controller.settingsService.getElnOrganization());
        switch (elnType) {
          case Eln.elabJournal:
            return ElnLogin(
              title: ElnTitles.elabJournal,
              eln: elnType,
              qrCode: Container(
                padding: EdgeInsets.all(30),
                width: double.infinity,
                height: double.infinity,
                decoration:
                    BoxDecoration(color: Theme.of(context).colorScheme.background),
                child: SafeArea(
                  child: QRScanner(),
                ),
              ),
            );
          case Eln.rSpace:
            bool isCustomUrl = false;
            String rSpaceSendUrl = controller.url =
                UiConstants.rspaceURLs['RSpace Community']!.replaceAll(' ', '');
            return ElnLogin(
              title: ElnTitles.rSpace,
              eln: elnType,
              isCachedNetworkImage: true,
              imageUrl:
                  ElnImages.rSpace,
              formItems: [
                FormItem(
                    hintText: "Custom RSpace URL",
                    onChanged: (value) {
                      isCustomUrl
                          ? controller.url = value
                          : controller.url = rSpaceSendUrl;
                    }),
                FormItem(
                    hintText: 'RSpace API code',
                    onChanged: (value) {
                      controller.token = value;
                    }),
              ],
              dropdownItems: ['RSpace Community', 'RSpace Demos', 'Custom'],
              selectedDropdown: (value) {
                switch (value) {
                  case 'RSpace Community':
                    isCustomUrl = false;
                    rSpaceSendUrl = controller.url =
                        UiConstants.rspaceURLs[value]!.replaceAll(' ', '');
                  case 'RSpace Demos':
                    isCustomUrl = false;
                    rSpaceSendUrl = controller.url =
                        UiConstants.rspaceURLs[value]!.replaceAll(' ', '');
                  case 'Custom':
                    isCustomUrl = true;
                }
              },
            );
          case Eln.labFolder:
            return ElnLogin(
              title: ElnTitles.labFolder,
              eln: elnType,
              imageUrl: ElnImages.labFolder,
              formItems: [
                FormItem(
                    hintText: ElnHintText.username,
                    onChanged: (value) {
                      controller.username = value;
                    }),
                FormItem(
                    hintText: ElnHintText.password,
                    obscureText: true,
                    onChanged: (value) {
                      controller.password = value;
                    }),
              ],
            );
          case Eln.labOperator:
            return ElnLogin(
              title: ElnTitles.labOperator,
              eln: elnType,
              imageUrl: ElnImages.labOperator,
              formItems: [
                FormItem(
                    hintText: ElnHintText.organizationName,
                    onChanged: (value) {
                      controller.orgName = value;
                    }),
                FormItem(
                    hintText: ElnHintText.apiKey,
                    onChanged: (value) {
                      controller.appid = value;
                    }),
                FormItem(
                    hintText: ElnHintText.secret,
                    onChanged: (value) {
                      controller.secret = value;
                    }),
              ],
            );
          case Eln.biovia:
            controller.url = BioviaApi.standardBioviaUrl;

            return ElnLogin(
              title: ElnTitles.biovia,
              eln: elnType,
              imageUrl: ElnImages.biovia,
              formItems: [
                FormItem(
                    hintText: ElnHintText.username,
                    onChanged: (value) {
                      controller.username = value;
                    }),
                FormItem(
                    hintText: ElnHintText.password,
                    obscureText: true,
                    onChanged: (value) {
                      controller.password = value;
                    }),
                FormItem(
                    initialValue: BioviaApi.standardBioviaUrl,
                    hintText: ElnHintText.url,
                    onChanged: (value) {
                      controller.url = value;
                    }),
              ],
            );
          case Eln.elabFTW:
            return ElnLogin(
              title: ElnTitles.elabFTW,
              eln: elnType,
              imageUrl: ElnImages.elabFTW,
              formItems: [
                FormItem(
                    hintText: ElnHintText.connectionUrl,
                    onChanged: (value) {
                      controller.url = value;
                    }),
                FormItem(
                    hintText: ElnHintText.apiKey,
                    obscureText: true,
                    onChanged: (value) {
                      controller.apiKey = value;
                    }),
              ],
            );
        }
      },
    );
  }
}
