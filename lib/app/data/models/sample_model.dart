import 'dart:math';

class SampleModel {
  String name = "Name Empty";
  String location = "Location Empty";
  String locationDrawer = "Drawer Empty";
  String locationBox = "Box Empty";
  int locationPosition = -1;

  /*Abstract constructor to allow different model types*/
  SampleModel({required this.name, required this.location, required this.locationDrawer, required this.locationBox, required this.locationPosition});

  SampleModel.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    location = json['location']['parent']['parent']['name'];
    locationDrawer = json['location']['parent']['name'];
    locationBox = json['location']['name'];
    locationPosition = json['location']['position'];
    printDetails();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    /* Add a safe value injection */
    data['name'] = this.name;
    data['location'] = this.location;
    data['locationDrawer'] =this.locationDrawer;
    data['locationBox']= this.locationBox;
    data['locationPosition'] = this.locationPosition;
    return data;
  }
  void printDetails()
  {
    print("name: ${this.name} |  location: ${this.location}  drawer: ${this.locationDrawer}  box: ${this.locationBox} position: ${this.locationPosition}");
  }
}
