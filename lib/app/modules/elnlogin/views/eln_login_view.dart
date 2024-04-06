import 'package:ascenscia/app/app_api_url.dart';
import 'package:ascenscia/app/modules/elabjournallogin/views/login_view.dart';
import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/eln_login.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElnLoginView extends GetView<ElnLoginController> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<ElnLoginController>(
      builder: (controller) {
        // TODO: Make ENUM of Elns, to ensure that every option is available
        // TODO make constants of thee
        switch (controller.settingsService.getElnOrganization()) {
          case "ElabJournal":
            return ElabJournalLoginView();
          case "RSpace":
            bool isCustomUrl = false;
            String rSpaceSendUrl = controller.rSpaceSendUrl =
                UiConstants.rspaceURLs['RSpace Community']!.replaceAll(' ', '');
            return ElnLogin(
              title: "RSpace Login",
              eln: "RSpace",
              cachedNetworkImage: true,
              imageUrl:
                  "https://store-images.s-microsoft.com/image/apps.27424.9f613b82-c06d-4945-b485-c937d1143fe1.06557e50-7d0d-41e9-a5b7-a9cd600985a2.20461b29-72e5-4386-a343-bc325e561076.png",
              formItems: [
                FormItem(
                    hintText: "Custom RSpace URL",
                    onChanged: (value) {
                      isCustomUrl
                          ? controller.rSpaceSendUrl = value
                          : controller.rSpaceSendUrl = rSpaceSendUrl;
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
                    rSpaceSendUrl = controller.rSpaceSendUrl =
                        UiConstants.rspaceURLs[value]!.replaceAll(' ', '');
                  case 'RSpace Demos':
                    isCustomUrl = false;
                    rSpaceSendUrl = controller.rSpaceSendUrl =
                        UiConstants.rspaceURLs[value]!.replaceAll(' ', '');
                  case 'Custom':
                    isCustomUrl = true;
                }
              },
              // TODO; make constant out of these and use this everywhere
            );
          case "LabFolder":
            return ElnLogin(
              title: "LabFolder",
              eln: "LabFolder",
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
          case "LabOperator":
            return ElnLogin(
              title: "LabOperator",
              eln: "LabOperator",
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
          case "Biovia":
            return ElnLogin(
              title: "BIOVIA Notebook",
              eln: "Biovia",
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
          case "ElabFTW":
            return ElnLogin(
              title: "ElabFTW",
              eln: "ElabFTW",
              imageUrl: "assets/images/connection_logos/elabftw-logo.png",
              formItems: [
                FormItem(
                    hintText: 'Connection url',
                    onChanged: (value) {
                      controller.connectionUrl = value;
                    }),
                FormItem(
                    hintText: 'API Key',
                    obscureText: true,
                    onChanged: (value) {
                      controller.apiKey = value;
                    }),
              ],
            );
          default:
            return ElnLogin(
              title: "ElabFTW",
              imageUrl: "assets/images/connection_logos/elabftw-logo.png",
              eln: "ElabFTW",
              formItems: [
                FormItem(
                    hintText: 'Connection xurl',
                    onChanged: (value) {
                      controller.connectionUrl = value;
                    }),
                FormItem(
                    obscureText: true,
                    hintText: 'API Key',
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
