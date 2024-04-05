import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/modules/elnlogin/views/eln_login_view.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/eln_login_image.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElnLogin extends StatefulWidget {
  const ElnLogin(
      {super.key,
      required this.title,
      this.imageUrl,
      this.cachedNetworkImage,
      required this.body});

  final String title;
  final String? imageUrl;
  final bool? cachedNetworkImage;
  final Widget body;

  @override
  State<ElnLogin> createState() => _ElnLoginState();
}

class _ElnLoginState extends State<ElnLogin> {
  ElnLoginController controller = Get.find();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        resizeToAvoidBottomInset: false,
        appBar: MainAppBAar(
          title: Text(
            widget.title,
            style: Theme.of(context).textTheme.displayLarge,
          ),
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: Theme.of(context).iconTheme.color,
            ), //BACK BUTTON
            onPressed: () async {
              controller.settingsService.setAPI("empty");
              Get.offAndToNamed(Routes.ELN);
              Get.delete<ElnLoginView>();
            },
          ),
          actions: [],
        ),
        body: Container(
          padding: EdgeInsets.all(20),
          width: double.infinity,
          height: double.infinity,
          decoration:
              BoxDecoration(color: Theme.of(context).colorScheme.background),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Image
                      ElnLoginImage(
                          imageUrl: widget.imageUrl!,
                          cachedNetworkImage: widget.cachedNetworkImage),
                      widget.body,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
