import 'package:elementa/app/modules/rspacelogin/controllers/rspacelogin_controller.dart';
import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:elementa/app/utilities/hex_color.dart';
import 'package:elementa/app/widgets/cached_network_image.dart';
import 'package:elementa/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class RSpaceLoginView extends StatefulWidget {

  @override
  State<StatefulWidget> createState() {
    return _RSpaceLoginViewWithState();
  }
}

class _RSpaceLoginViewWithState extends State<RSpaceLoginView> {
  RSpaceLoginController controller = Get.find();
  bool _valueCheck = false;
  final List<String> items = ['RSpace Enterprise', 'RSpace Community' 'Custom'];
  String dropdownValue = "";
  String customUrlValue = "";

  @override
  void initState() {
    super.initState();
    dropdownValue = items[0];
    customUrlValue = "";
  }


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
          extendBodyBehindAppBar: true,
          resizeToAvoidBottomInset: false,
          appBar: MainAppBAar(
            title: Text(
              'RSpace Log in',
              style: Theme.of(context).textTheme.headline1,
            ),
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: Colors.black,
              ), //BACK BUTTON
              onPressed: () async {
                controller.settingsService.setAPI("empty");
                Get.offAndToNamed(Routes.ELN);
              },
            ),
            actions: [],
          ),
          body: Container(
            padding: EdgeInsets.all(20),
            width: double.infinity,
            height: double.infinity,
            decoration:
            BoxDecoration(gradient: UiConstants.mainBackgroundGradient),
            child: SafeArea(
              child: Column(
                children: [
                  Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            height: 40,
                          ),
                          Container(
                            //padding: EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                  border: Border.all(
                                      width: 1.0, color: HexColor("#E1E1E1")),
                                  borderRadius: BorderRadius.circular(10)),
                              height: 150,
                              width: 150,
                              child:
                                  Container(
                                    padding: EdgeInsets.all(5),
                                    child: CachedNetworkImage(
                                      url:
                                      "https://store-images.s-microsoft.com/image/apps.27424.9f613b82-c06d-4945-b485-c937d1143fe1.06557e50-7d0d-41e9-a5b7-a9cd600985a2.20461b29-72e5-4386-a343-bc325e561076.png",
                                      fit: BoxFit.contain,
                                      height: double.infinity,
                                      width: double.infinity, timeout: Duration(seconds: 5), errorWidget: ErrorWidget("Error loading pic"),
                                    ),
                                  )
                              ),
                          SizedBox(
                            height: 20,
                          ),
                          DropdownButton(items: items
                              .map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                            style: Theme.of(Get.context!).textTheme.button!.copyWith(color: UiConstants.secondaryColor),
                            value: dropdownValue,
                            onChanged: (String? newValue) { setState(() {
                                        if(newValue != null) {
                                        dropdownValue = newValue;
                                        if(dropdownValue == "RSpace Community"){
                                          customUrlValue = "";
                                        }
                                        }
                                        });
                                      },
                            isExpanded: true,),
                          SizedBox(
                            height: 10,
                          ),
                          dropdownValue == "Custom" ? TextFormField(
                            initialValue: '',
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(hintText: "Custom RSpace URL"),
                            onChanged: (value) {
                              setState(() {
                                customUrlValue = value;
                              });
                              // @TODO RAYYAN CHANGE ROOT URL WITH THE VALUE
                            },
                          ) : Container(),
                          SizedBox(
                            height: 10,
                          ),
                          TextFormField(
                            initialValue: '',
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(hintText: "RSpace API code"),
                            onChanged: (value) {
                              controller.token = value;
                            },
                          ),
                          SizedBox(
                            height: 20,
                          ),
                        ],
                      )),
                  SizedBox(
                    height: 45,
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12))),
                      onPressed: () {
                        if(dropdownValue == "Custom" && customUrlValue != null){ //&& customUrlValue 
                          print('selected custom!');
                          print(customUrlValue);
                          controller.login(customUrlValue);
                        }
                        else if(dropdownValue == "RSpace Community") {
                          controller.login('https://community.researchspace.com/api/v1/');
                        }
                        else if(dropdownValue == "RSpace Enterprise"){
                          controller.login('https://demos.researchspace.com/api/v1/');
                        }
                      },
                      child: Text(
                        "Login".toUpperCase(),
                        style: Theme.of(Get.context!).textTheme.button,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                ],
              ),
            ),
          )),
    );
  }
}
