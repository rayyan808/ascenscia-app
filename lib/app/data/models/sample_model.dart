import 'package:flutter/foundation.dart';

class SampleModel {
  String name = "Name Empty";
  String location = "Location undefined";
  String locationDrawer = "Drawer undefined";
  String locationBox = "Box undefined";
  dynamic locationPosition = -1;

  /*Abstract constructor to allow different model types*/
  SampleModel(
      {required this.name,
      this.location = "Location undefined",
      this.locationDrawer = "Drawer undefined",
      this.locationBox = "Box undefined",
      this.locationPosition = -1});

  SampleModel.fromElabJournalJson(Map<String, dynamic> json) {
    name = json['name'];
    var secondParent = json['location']['parent']['parent'];

    location = secondParent != null
        ? json['location']['parent']['parent']['name']
        : this.location;
    locationDrawer = json['location']['parent']['name'];
    locationBox = json['location']['name'];
    locationPosition = json['location']['position'];
  }

  SampleModel.fromJSON(Map<String, dynamic> json) {
    name = json['name'];
    location = json['location'];
    locationDrawer = json['locationDrawer'];
    locationBox = json['locationBox'];
    locationPosition = json['locationPosition'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    /* Add a safe value injection */
    data['name'] = this.name;
    data['location'] = this.location;
    data['locationDrawer'] = this.locationDrawer;
    data['locationBox'] = this.locationBox;
    data['locationPosition'] = this.locationPosition;
    return data;
  }

  void printDetails() {
    debugPrint(
        "name: ${this.name} |  location: ${this.location}  drawer: ${this.locationDrawer}  box: ${this.locationBox} position: ${this.locationPosition}");
  }
}
