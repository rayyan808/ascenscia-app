import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/eln/controllers/eln_controller.dart';
import 'package:ascenscia/app/modules/eln/views/components/carousel.dart';
import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class ElnView extends StatelessWidget {
  final SettingsService settingsService = getIt<SettingsService>();

  @override
  Widget build(BuildContext context) {
    ElnController elnController = ElnController();
    return ListenableBuilder(
        listenable: elnController,
        builder: (BuildContext context, Widget? child) {
          return PopScope(
            canPop: false,
            child: Builder(
                builder: (context) => Scaffold(
                      backgroundColor: Theme.of(context).colorScheme.background,
                      body: SafeArea(
                        child: Container(
                          padding: EdgeInsets.all(20),
                          width: double.infinity,
                          height: double.infinity,
                          decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.background),
                          child: elnController.loadingState == LoadingState.done
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Theme.of(context)
                                                .unselectedWidgetColor,
                                          ),
                                          onPressed: () async {
                                            bool logout =
                                                await elnController.logOut();
                                            if (logout) {
                                              Navigator
                                                  .restorablePushNamedAndRemoveUntil(
                                                      context,
                                                      Routes.ELEMENTALOGIN,
                                                      (route) => false);
                                            }
                                          },
                                          child: Text(
                                            "logout".toUpperCase(),
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge!
                                                .copyWith(fontSize: 16),
                                          ),
                                        )
                                      ],
                                    ),
                                    SizedBox(
                                      height: 20,
                                    ),
                                    Text(
                                      "Choose Connection",
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge,
                                    ),
                                    SizedBox(
                                      height: 20,
                                    ),
                                    Carousel(elnController, settingsService),
                                    SizedBox(
                                      height: 20,
                                    ),
                                    SizedBox(
                                      height: 45,
                                      width: MediaQuery.of(context).size.width *
                                          0.7,
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                UiConstants.primaryColor,
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12))),
                                        onPressed: () async {
                                          print('Press choose');
                                          bool? login = await elnController
                                              .callAPILogin();
                                          print(login);
                                          if (login != null) {
                                            if (login == true) {
                                              Navigator
                                                  .restorablePushNamedAndRemoveUntil(
                                                context,
                                                Routes.HOME,
                                                (Route<dynamic> route) =>
                                                    false, // Remove all previous routes
                                              );
                                            } else {
                                              Navigator
                                                  .restorablePushNamedAndRemoveUntil(
                                                      context,
                                                      Routes.ELNLOGIN,
                                                      (route) => false);
                                            }
                                          }
                                        },
                                        child: Text(
                                          "Choose".toUpperCase(),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelLarge!
                                              .copyWith(fontSize: 16),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 20,
                                    ),
                                  ],
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                      Text('Fetching ELN data..',
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .displayLarge),
                                      SizedBox(
                                        height: 10,
                                      ),
                                      //Text('${controller.untranscribedNotesCount}', textAlign: TextAlign.center,
                                      //style: Theme.of(context).textTheme.displayLarge),
                                      Container(
                                        height: 250,
                                        width: 250,
                                        child: Lottie.asset(
                                            'assets/lottie/loading.json'),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          primary: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                        onPressed: () async {
                                          bool logout =
                                              await elnController.logOut();
                                          if (logout) {
                                            Navigator
                                                .restorablePushNamedAndRemoveUntil(
                                                    context,
                                                    Routes.ELEMENTALOGIN,
                                                    (route) => false);
                                          }
                                        },
                                        child: Text(
                                          "Return to login".toUpperCase(),
                                          style: Theme.of(context)
                                              .textTheme
                                              .button,
                                        ),
                                      )
                                    ]),
                        ),
                      ),
                    )),
          );
        });
  }
}
