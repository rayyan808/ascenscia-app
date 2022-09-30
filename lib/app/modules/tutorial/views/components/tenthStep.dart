import 'package:bubble/bubble.dart';
import 'package:elementa/app/app_enum.dart';
import 'package:elementa/app/modules/experiment/views/components/note_card.dart';
import 'package:elementa/app/modules/experiment/views/components/protocol_card.dart';
import 'package:elementa/app/modules/note/controllers/note_controller.dart';
import 'package:elementa/app/modules/tutorial/controllers/tutorial_controller.dart';
import 'package:elementa/app/modules/tutorial/views/components/tutorialNoteCard.dart';
import 'package:elementa/app/modules/tutorial/views/components/tutorialProtocolCard.dart';
import 'package:elementa/app/services/activity_service.dart';
import 'package:elementa/app/services/service_helpers.dart/activity_helper.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

class tenthStep extends StatefulWidget{
  ActivityService activityService = Get.find<ActivityService>();

  @override
  State<StatefulWidget> createState() {
    return new tenthStepState();
  }
}


class tenthStepState extends State<tenthStep> {
  TutorialController tutorialController = Get.find<TutorialController>();

  @override
  void initState() {
    super.initState();
    widget.activityService.speakTTS("");
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TutorialController>(
        builder: (tutorialController) =>
            Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Container(
                    width: MediaQuery
                        .of(context)
                        .size
                        .width * 0.8,
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10)),
                    child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child:
                              Bubble(
                                  margin: BubbleEdges.only(top: 10),
                                  nip: BubbleNip.rightTop,
                                  color: UiConstants.primaryColorFaded,
                                  child: Text("",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: UiConstants.secondaryColor,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 16))
                              ),),
                              SizedBox(
                                width: 5,
                              ),
                              Expanded(child: Image.asset(
                                "assets/images/robot.png",
                                width: 120,
                                height: 140,
                                fit: BoxFit.contain,
                              ),),
                            ],
                          ),
                          SizedBox(
                            height: 40,
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          SizedBox(
                            height: 10,
                          ),
                          _getNoteByState(tutorialController)
                          
                          //           ElevatedButton(
                          //           style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(
                          //           borderRadius: BorderRadius.circular(12))),
                          //               child: Text('Press me'),
                          //               onPressed: () =>
                          //               setState(() {
                          //               widget.success = true;
                          //               })
                          // )
                        ]))
            ));
  }

  _getNoteByState(TutorialController tutorialController) {
    if (tutorialController.noteState == NoteState.edit)
      return Padding(
        padding: EdgeInsets.only(bottom: 20),
        child: Container(
          width: double.infinity,
          child: TextFormField(
            autofocus: true,
            minLines: 3,
            maxLines: 10,
            initialValue: tutorialController.tutorialNote.description,
            onChanged: (value) {
             tutorialController.newNoteDescrption = value;
            },
          ),
        ),
      );
    else
      return Container(
        width: double.infinity,
        child: TutorialNoteCard(
          note: tutorialController.tutorialNote, onTap: (NoteModel) {},
        ),
      );
  }
}