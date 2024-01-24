import 'package:bubble/bubble.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/experiment/views/components/note_card.dart';
import 'package:ascenscia/app/modules/experiment/views/components/protocol_card.dart';
import 'package:ascenscia/app/modules/note/controllers/note_controller.dart';
import 'package:ascenscia/app/modules/tutorial/controllers/tutorial_controller.dart';
import 'package:ascenscia/app/modules/tutorial/views/components/tutorialNoteCard.dart';
import 'package:ascenscia/app/modules/tutorial/views/components/tutorialProtocolCard.dart';
import 'package:ascenscia/app/services/activity_service.dart';
import 'package:ascenscia/app/services/service_helpers.dart/activity_helper.dart';
import 'package:ascenscia/app/ui_constants.dart';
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
    widget.activityService.speakTTS("Here is the note you just took! I hope I transcribed it correctly, if not you can always listen your note back and edit it accordingly. Try both out now!");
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
                        color: Theme.of(context!).colorScheme.background,
                        borderRadius: BorderRadius.circular(10)),
                    child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child:
                              Bubble(
                                color: Theme.of(context!).colorScheme.surface,
                                  margin: BubbleEdges.only(top: 10),
                                  nip: BubbleNip.rightTop,
                                   borderColor: Theme.of(context).colorScheme.secondary,
                                  child: Text("Listen back your note with the play button, and edit it with the edit button.",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: Theme.of(context).colorScheme.secondary,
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
                            height: 20,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                child:   tutorialController.playBackNote ? Lottie.asset('assets/lottie/qrsuccess2.json', repeat: false, width: 60)  :
                                Lottie.asset('assets/lottie/mic_pulse_purple.json', repeat: true, width: 60),
                              ),
                              Container(
                                child:   tutorialController.editNote ? Lottie.asset('assets/lottie/qrsuccess2.json', repeat: false, width: 60)  :
                                Lottie.asset('assets/lottie/mic_pulse_purple.json', repeat: true, width: 60),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 30,
                          ),
                          SizedBox(
                            height: 10,
                          ),
                            Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                // Only show delete when edit is not active
                                Container(
                                child: Row(
                                children: [
                                !tutorialController.tutorialNote.isImage ?
                                tutorialController.notePlayState == NoteState.playing ?
                                FloatingActionButton(onPressed:tutorialController.pauseNote,
                                heroTag: 'pause',
                                tooltip: 'pause',
                                mini: true,
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                child: Icon(Icons.pause),)
                                    :
                                FloatingActionButton(
                                heroTag: 'play',
                                onPressed: (tutorialController.playNote),
                                tooltip: 'play',
                                mini: true,
                                backgroundColor: Theme.of(context).colorScheme.primary,
                                child: Icon(Icons.play_arrow),
                                ) : Container(),
                                FloatingActionButton(
                                heroTag: 'stop',
                                onPressed: (tutorialController.stopNote),
                                tooltip: 'stop',
                                backgroundColor: UiConstants.redAccent,
                                mini: true,
                                child: Icon(Icons.stop),
                                ),
                                Container(
                                child: Row(
                                children: [
                                SizedBox(
                                width: MediaQuery.of(context).orientation == Orientation.landscape ? MediaQuery.of(context).size.width * 0.66 :  MediaQuery.of(context).size.width * 0.35,
                                child:
                                LinearProgressIndicator(
                                backgroundColor: Theme.of(context).disabledColor,
                                value:tutorialController.percentageProgress,
                                color: Theme.of(context).colorScheme.secondary,
                                ),
                                ),
                                Container(
                                width: 40,
                                height: 30,
                                decoration: BoxDecoration(
                                color: Theme.of(context).disabledColor,
                                borderRadius: BorderRadius.circular(10),
                                ),
                                child:
                                Center(child:  Text('${tutorialController.durationReadable(tutorialController.noteDuration)}s',  style: TextStyle(
                                color: Theme.of(context).colorScheme.secondary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold),),)
                                ),

                                ],
                                ),
                                )

                                ],
                                ),
                                ),
                                // if (noteController.noteState == NoteState.normal) FloatingActionButton(
                                //   heroTag: 'share',
                                //   onPressed: (noteController.shareNote),
                                //   tooltip: 'share',
                                //   mini: true,
                                //   backgroundColor: Theme.of(context).colorScheme.primary,
                                //   child: Icon(Icons.share),
                                // ),
                                ],
                                ),
                                SizedBox(
                              height: 5,
                              ),
                                                    _getNoteByState(tutorialController),
                                SizedBox(
                                  height: 20,
                                ),
                                tutorialController.noteState == NoteState.edit ? Container() :
                                FloatingActionButton(
                                  backgroundColor: Theme.of(context!).colorScheme.surface,
                                  elevation: 5,
                                  child: Icon(Icons.edit, color: Theme.of(context).colorScheme.secondary, size: 30,),
                                  onPressed: () { tutorialController.edit();
                                  }, //params
                                ),

                            ])
                          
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
      return Column(
        children: [
      Padding(
      padding: EdgeInsets.only(bottom: 20),
    child: Container(
    width: double.infinity,
    child: TextFormField(
    autofocus: true,
    minLines: 3,
    maxLines: 8,
    initialValue: tutorialController.tutorialNote.description,
    onChanged: (value) {
    tutorialController.newNoteDescrption = value;
    },
    ),
    ),
      ),
          FloatingActionButton(
              foregroundColor: Theme.of(context).colorScheme.surface,
              backgroundColor: Theme.of(context!).colorScheme.surface,
              child: Icon(Icons.save, color: Theme.of(context).colorScheme.secondary,),
              onPressed: tutorialController.save)
        ],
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