import 'dart:convert';

import 'package:elementa/app/routes/app_pages.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:survey_kit/survey_kit.dart';
import '../controllers/survey_controller.dart' as SV;

void main() {
  runApp(surveyApp());
}

class surveyApp extends StatefulWidget {
  @override
  _MySurveyAppState createState() => _MySurveyAppState();
}

class _MySurveyAppState extends State<surveyApp> {
  SV.SurveyController surveyController = SV.SurveyController();
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Container(
          padding: EdgeInsets.all(20),
          color: Colors.white,
          child: Align(
            alignment: Alignment.center,
            child: FutureBuilder<Task>(
              future: getSampleTask(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done &&
                    snapshot.hasData &&
                    snapshot.data != null) {
                  final task = snapshot.data!;
                  return SurveyKit(
                    onResult: (SurveyResult result) {
                      List<String?> resultList = [];
                      // Getting all the results of the questions
                      for (var stepResult in result.results) {
                        for (var questionResult in stepResult.results) {
                            print(questionResult.valueIdentifier);
                            resultList.add(questionResult.valueIdentifier.toString());
                        }
                      }
                      // @TODO SEND ALL THE RESULTS
                      print("Sending Survey to ELEMENTA ");
                      surveyController.captureSentrySnapshot(
                          resultList.toString()
                      );
                      Get.offAllNamed(Routes.ELEMENTALOGIN);
                    },
                    task: task,
                    themeData: Theme.of(context).copyWith(
                      colorScheme: ColorScheme.fromSwatch(
                        primarySwatch: Colors.cyan,
                      ).copyWith(
                        onPrimary: Colors.white,
                      ),
                      primaryColor: UiConstants.primaryColor,
                      backgroundColor: Colors.white,
                      appBarTheme: const AppBarTheme(
                        color: Colors.white,
                        iconTheme: IconThemeData(
                          color: Color(0xFF665EFF),
                        ),
                        textTheme: TextTheme(
                          button: TextStyle(
                            color: Colors.cyan,
                          ),
                        ),
                      ),
                      iconTheme: const IconThemeData(
                        color: Color(0xFF665EFF),
                      ),
                      outlinedButtonTheme: OutlinedButtonThemeData(
                        style: ButtonStyle(
                          minimumSize: MaterialStateProperty.all(
                            Size(150.0, 60.0),
                          ),
                          side: MaterialStateProperty.resolveWith(
                            (Set<MaterialState> state) {
                              if (state.contains(MaterialState.disabled)) {
                                return BorderSide(
                                  color: Colors.grey,
                                );
                              }
                              return BorderSide(
                                color: UiConstants.primaryColor,
                              );
                            },
                          ),
                          shape: MaterialStateProperty.all(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                          ),
                          textStyle: MaterialStateProperty.resolveWith(
                            (Set<MaterialState> state) {
                              if (state.contains(MaterialState.disabled)) {
                                return Theme.of(context)
                                    .textTheme
                                    .button
                                    ?.copyWith(
                                      color: Colors.grey,
                                    );
                              }
                              return Theme.of(context)
                                  .textTheme
                                  .button
                                  ?.copyWith(
                                    color: UiConstants.primaryColor,
                                  );
                            },
                          ),
                        ),
                      ),
                      textButtonTheme: TextButtonThemeData(
                        style: ButtonStyle(
                          textStyle: MaterialStateProperty.all(
                            Theme.of(context).textTheme.button?.copyWith(
                                  color: UiConstants.primaryColor,
                                ),
                          ),
                        ),
                      ),
                    ),
                  );
                }
                return CircularProgressIndicator.adaptive();
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<Task> getSampleTask() {
    var task = NavigableTask(
      id: TaskIdentifier(),
      steps: [
        InstructionStep(
          title: 'Thanks for testing ELEMENTA :)',
          text:
              'Before you start, we would like you to answer some short questions so that we can improve our app!',
          buttonText: 'Let\'s go!',
        ),
        QuestionStep(
          title: 'How old are you?',
          answerFormat: IntegerAnswerFormat(
            //defaultValue: ,
            hint: 'Please enter your age',
          ),
          isOptional: true,
        ),
        QuestionStep(
          title: 'Research Field',
          text: 'What kind of experiments do you perform?',
          answerFormat: MultipleChoiceAnswerFormat(
            textChoices: [
              TextChoice(text: 'Cell Culture', value: 'Cell Culture'),
              TextChoice(text: 'DNA', value: 'DNA'),
              TextChoice(text: 'RNA', value: 'RNA'),
              TextChoice(text: 'Proteins', value: 'Proteins'),
              TextChoice(text: 'Other', value: 'Other'),
            ],
          ),
        ),
        QuestionStep(
          title: 'You filled in "Other"',
          text: 'Could you describe what kind of research field you are in?',
          answerFormat: TextAnswerFormat(
            maxLines: 5,
            validationRegEx: "^(?!\s*\$).+",
          ),
        ),
        QuestionStep(
          title: 'Hours in the lab',
          text: "How much time (average) do you spend in the lab per session?",
          answerFormat: ScaleAnswerFormat(
            step: 1,
            minimumValue: 1,
            maximumValue: 8,
            defaultValue: 1,
            minimumValueDescription: '1 hour',
            maximumValueDescription: '8 hours',
          ),
        ),
        QuestionStep(
          title: 'Noise in the lab',
          text:
              'Is your lab noisy? If yes could you decribe the sounds that are common?',
          answerFormat: TextAnswerFormat(
            maxLines: 5,
            validationRegEx: "^(?!\s*\$).+",
          ),
        ),
        QuestionStep(
          title: 'What type of phone do you have?',
          answerFormat: SingleChoiceAnswerFormat(
            textChoices: [
              TextChoice(text: 'Android', value: 'Android'),
              TextChoice(text: 'iOS', value: 'iOS'),
            ],
          ),
        ),
        QuestionStep(
          title: 'Do you use wireless headphones or earplugs in the lab?',
          text:
              'Note: This app was made for people that use headphones or earplugs. For the best experience we recommend using one',
          answerFormat: SingleChoiceAnswerFormat(
            textChoices: [
              TextChoice(text: 'Yes', value: 'Yes'),
              TextChoice(text: 'No', value: 'No'),
            ],
          ),
        ),
        //@TODO: ADD CUSTOM STEPS FOR SOUND RECORDING
        CompletionStep(
          stepIdentifier: StepIdentifier(id: '321'),
          text:
              'Thanks :) A short tutorial will now show you how to use our beta.',
          title: 'Done!',
          buttonText: 'Start ELEMENTA',
        ),
      ],
    );
    task.addNavigationRule(
      forTriggerStepIdentifier: task.steps[2].stepIdentifier,
      navigationRule: ConditionalNavigationRule(
        resultToStepIdentifierMapper: (input) {
          print(input.runtimeType);
          if (input!.contains("Other")) {
            return task.steps[3].stepIdentifier;
          } else {
            return task.steps[4].stepIdentifier;
          }
        },
      ),
    );
    return Future.value(task);
  }

  Future<Task> getJsonTask() async {
    final taskJson = await rootBundle.loadString('assets/example_json.json');
    final taskMap = json.decode(taskJson);

    return Task.fromJson(taskMap);
  }
}
