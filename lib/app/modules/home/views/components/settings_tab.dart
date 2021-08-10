import 'package:elementa/app/data/models/auth_model.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/widgets/cached_network_image.dart';
import 'package:flutter/material.dart';

class SettingsTab extends StatelessWidget {
  final AuthModel user;
  const SettingsTab({required this.user});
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
                  child: CachedNetworkImage(
                    height: 130,
                    width: 130,
                    fit: BoxFit.cover,
                    url:
                        "https://hips.hearstapps.com/hmg-prod.s3.amazonaws.com/images/ja3-longform-lead-1544370437.jpg?crop=0.752xw:1.00xh;0.125xw,0&resize=640:*", errorWidget: ErrorWidget("Error loading pic"), timeout: Duration(seconds: 5),
                  ),
                ),
                SizedBox(
                  height: 30,
                ),
                Text(
                  "${user?.user?.firstName} ${user?.user?.lastName}",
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
                onPressed: () {
                  // Get.back(result: true);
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
