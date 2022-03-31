import 'package:elementa/app/data/models/protocol_model.dart';
import 'package:elementa/app/data/models/sample_model.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:flutter/material.dart';

class SampleCard extends StatelessWidget {
  final SampleModel sample;
  final int index;

  SampleCard(
      {required this.sample,
      required this.index});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
      const EdgeInsets.only(bottom: 20.0, left: 2, right: 2, top: 2),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(30),
        decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                  color: HexColor("#efefef"), spreadRadius: 1, blurRadius: 1)
            ], color: Colors.white, borderRadius: BorderRadius.circular(10)
        ),
        child: Column(
          children: [
            Row (
              children: [
                Container(
                  height: 26,
                  width: 26,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      color: UiConstants.primaryColor),
                  child: Center(
                      child: Text(
                        "${index + 1}",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13),
                      )),
                ),
                          SizedBox(
                            width: 10,
                          ),
                          Expanded(
                            child: Text(
                              sample.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .headline1!
                                  .copyWith(fontSize: 14),
                            ),
                          )
                        ],
          ),
            SizedBox(
              height: 10,
            ),
            Row (
              children: [
                Expanded(
                      child: sample.location != "Location undefined" &&
            sample.locationDrawer != "Drawer undefined" &&
            sample.locationBox != "Box undefined" &&
              sample.locationPosition != -1
            ? Text(
                        "${sample.location} - ""${sample.locationDrawer} - ""${sample.locationBox} - ""${sample.locationPosition}",
                        style: Theme.of(context)
                            .textTheme
                            .headline1!
                            .copyWith(fontSize: 14),
                      ): Container(),
                ),
                SizedBox(
                  width: 10,
                ),
              ],
            ),
            SizedBox(
              height: 10,
            ),

  ]
        ),
      ),
    );
  }
}
