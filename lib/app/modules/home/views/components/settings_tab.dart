import 'package:elementa/app/data/models/auth_model.dart';
import 'package:elementa/app/data/models/settings_model.dart';
import 'package:elementa/app/modules/eln/views/eln_view.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SettingsTab extends StatelessWidget {
  final AuthModel user;
  final SettingsModel currentSettings;
  const SettingsTab({required this.user, required this.currentSettings});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          Expanded(
              child: Container(
            child: Column(
              children: [
                SizedBox(
                  height: 50,
                ),
                ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      "assets/images/ElementaAvatar.png",
                      width: 130,
                      height: 130,
                      fit: BoxFit.cover,
                    )),
                SizedBox(
                  height: 30,
                ),
                Text(
                  "${user.user.firstName} ${user.user.lastName}",
                  style: Theme.of(context).textTheme.headline1,
                ),
                SizedBox(
                  height: 10,
                ),
                Text(
                  "Elabjournal",
                  style: Theme.of(context).textTheme.bodyText1,
                ),
              ],
            ),
          )),
          SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  primary: UiConstants.redAccent,
                ),
                onPressed: () async => {
                  currentSettings.accessToken = "empty",
                  currentSettings.rootURL = "empty",
                  await FirebaseAuth.instance.signOut(),
                  Get.offAndToNamed(Routes.ELEMENTALOGIN)
                },
                child: Text(
                  "Log out".toUpperCase(),
                  style: Theme.of(context).textTheme.button,
                ),
              )),
          SizedBox(
            height: 20,
          )
        ],
      ),
    );
  }
}
