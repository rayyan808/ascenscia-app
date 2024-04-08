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
        ElnType elnType = ElnType.getTypeByTitle(
            controller.settingsService.getElnOrganization());
        switch (elnType) {
          case ElnType.elabJournal:
            return ElnLogin(
              title: "Scan QR",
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
          case ElnType.rSpace:
            bool isCustomUrl = false;
            String rSpaceSendUrl = controller.url =
                UiConstants.rspaceURLs['RSpace Community']!.replaceAll(' ', '');
            return ElnLogin(
              title: "RSpace Login",
              eln: elnType,
              isCachedNetworkImage: true,
              imageUrl:
                  "https://store-images.s-microsoft.com/image/apps.27424.9f613b82-c06d-4945-b485-c937d1143fe1.06557e50-7d0d-41e9-a5b7-a9cd600985a2.20461b29-72e5-4386-a343-bc325e561076.png",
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
              // TODO; make constant out of these and use this everywhere
            );
          case ElnType.labFolder:
            return ElnLogin(
              title: "LabFolder",
              eln: elnType,
              imageUrl: "assets/images/connection_logos/labfolder.png",
              formItems: [
                FormItem(
                    hintText: 'Username',
                    onChanged: (value) {
                      controller.username = value;
                    }),
                FormItem(
                    hintText: 'Password',
                    obscureText: true,
                    onChanged: (value) {
                      controller.password = value;
                    }),
              ],
            );
          case ElnType.labOperator:
            return ElnLogin(
              title: "LabOperator",
              eln: elnType,
              imageUrl: "assets/images/connection_logos/laboperator.png",
              formItems: [
                FormItem(
                    hintText: 'Organization Name',
                    onChanged: (value) {
                      controller.orgName = value;
                    }),
                FormItem(
                    hintText: 'App Id',
                    onChanged: (value) {
                      controller.appid = value;
                    }),
                FormItem(
                    hintText: 'Secret',
                    onChanged: (value) {
                      controller.secret = value;
                    }),
              ],
            );
          case ElnType.biovia:
            controller.url = BioviaApi.standardBioviaUrl;

            return ElnLogin(
              title: "BIOVIA Notebook",
              eln: elnType,
              imageUrl: "assets/images/connection_logos/biovia_logo.png",
              formItems: [
                FormItem(
                    hintText: 'Username',
                    onChanged: (value) {
                      controller.username = value;
                    }),
                FormItem(
                    hintText: 'Password',
                    obscureText: true,
                    onChanged: (value) {
                      controller.password = value;
                    }),
                FormItem(
                    initialValue: BioviaApi.standardBioviaUrl,
                    hintText: 'URL',
                    onChanged: (value) {
                      controller.url = value;
                    }),
              ],
            );
          case ElnType.elabFTW:
            return ElnLogin(
              title: "ElabFTW",
              eln: elnType,
              imageUrl: "assets/images/connection_logos/elabftw-logo.png",
              formItems: [
                FormItem(
                    hintText: 'Connection url',
                    onChanged: (value) {
                      controller.url = value;
                    }),
                FormItem(
                    hintText: 'API Key',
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
