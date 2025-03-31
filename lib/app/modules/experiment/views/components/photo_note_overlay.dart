import 'dart:io';

import 'package:ascenscia/app/services/protocol_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class PhotoNoteOverlay extends StatefulWidget {
 const PhotoNoteOverlay({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _PhotoNoteOverlayWithState();
  }
}

class _PhotoNoteOverlayWithState extends State<PhotoNoteOverlay> {
  File? image;
  String caption = "No caption";
  bool addOCRTextNote = false;
  ProtocolAPIService protocolService = getIt<ProtocolAPIService>();

  Future pickImage(ImageSource source) async {
    try {
      // Prepare filename
      String experimentName = protocolService.experimentState.value.experimentModel.name;
      String timeStamp = DateTime.now().toString().substring(0, 19).replaceAll('T', '_');
      experimentName = experimentName.replaceAll(" ", "_") + "_" + timeStamp;
      final XFile? image = await ImagePicker().pickImage(source: source);
      if (image == null) return;
      final String path = (await getApplicationDocumentsDirectory()).path;
      final imageTemporary = File(image.path);
      String filename = "${experimentName.replaceAll(" ", "_")}.jpg";
      filename = filename.replaceAll(":", "");
      final File persistentImage = await imageTemporary.copy("$path/$filename");
      setState(() {
        this.image = persistentImage;
      });
    } on PlatformException catch (e) {
      print('failed to pick image $e');
      return "fail";
    }
  }

  Future<String> imgPath() async {
    print('${this.image!.absolute.path}');
    return this.image!.absolute.path;
  }

  @override
  void initState() {
    super.initState();
    image = null;
    caption = "No caption";
    addOCRTextNote = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.black.withOpacity(0.7),
        body: Container(
            child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Theme.of(context).colorScheme.tertiary),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      image != null
                          ? Column(
                              children: [
                                Text(
                                  "Selected image",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                          color: Colors.white, fontSize: 24),
                                ),
                                SizedBox(
                                  height: 20,
                                ),
                                Image.file(image!, width: 300, height: 300,
                                    frameBuilder: (BuildContext context,
                                        Widget child,
                                        int? frame,
                                        bool wasSynchronouslyLoaded) {
                                  if (wasSynchronouslyLoaded) {
                                    return child;
                                  }
                                  return AnimatedOpacity(
                                    opacity: frame == null ? 0 : 1,
                                    duration: const Duration(seconds: 1),
                                    curve: Curves.easeOut,
                                    child: child,
                                  );
                                }),
                                SizedBox(
                                  height: 20,
                                ),
                                TextFormField(
                                  initialValue: '',
                                  textInputAction: TextInputAction.done,
                                  decoration: InputDecoration(
                                      hintText: "Caption (optional)"),
                                  onChanged: (value) {
                                    caption = value;
                                  },
                                ),
                                SizedBox(height: 10,),
                                Row(children: [
                                   Checkbox(value: addOCRTextNote,
                                    fillColor: MaterialStateProperty.resolveWith((states) {
                                      if (!states.contains(MaterialState.selected)) {
                                        return Colors.white;
                                      }
                                      return null;
                                    }),
                                    activeColor: UiConstants.successColor,
                                     onChanged: (value) {
                                          setState(() {
                                            addOCRTextNote = value ?? false;
                                          });
                                        },
                                  ),
                                  Expanded(
                                      child: Text(
                                        "Scan photo for text and add a note",
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium!
                                            .copyWith(color: Colors.white),
                                      ),
                                    ),
                                ],),
                                SizedBox(
                                  height: 20,
                                ),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                        child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: Theme.of(context)
                                              .colorScheme
                                              .shadow,
                                          shadowColor: Colors.transparent),
                                      onPressed: () {
                                        Navigator.pop(context, "fail");
                                      },
                                      child: Text(
                                        "Cancel".toUpperCase(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge!
                                            .copyWith(
                                                color: Colors.grey.shade600),
                                      ),
                                    )),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    Expanded(
                                        child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: Theme.of(context)
                                              .colorScheme
                                              .primary),
                                      onPressed: () {
                                        Navigator.pop(context, [image!.path, caption, addOCRTextNote]);
                                      },
                                      child: Text(
                                        "Use".toUpperCase(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge,
                                      ),
                                    ))
                                  ],
                                )
                              ],
                            )
                          : Column(
                              children: [
                                Text(
                                  "Choose source of image",
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge!
                                      .copyWith(
                                          color: Colors.white, fontSize: 24),
                                ),
                                SizedBox(
                                  height: 20,
                                ),
                                SizedBox(
                                  height: 30,
                                ),
                                SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        shadowColor: Colors.transparent,
                                        backgroundColor: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                      onPressed: () {
                                        pickImage(ImageSource.camera);
                                      },
                                      child: Text(
                                        "From camera".toUpperCase(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge,
                                      ),
                                    )),
                                SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        shadowColor: Colors.transparent,
                                        backgroundColor: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                      onPressed: () async {
                                        pickImage(ImageSource.gallery);
                                      },
                                      child: Text(
                                        "From gallery".toUpperCase(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge,
                                      ),
                                    )),
                                SizedBox(
                                  height: 20,
                                ),
                                SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        shadowColor: Colors.transparent,
                                        backgroundColor: Theme.of(context)
                                            .colorScheme
                                            .shadow,
                                      ),
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      child: Text(
                                        "Cancel".toUpperCase(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge!
                                            .copyWith(
                                                color: Colors.grey.shade600),
                                      ),
                                    )),
                              ],
                            ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        )));
  }
}
