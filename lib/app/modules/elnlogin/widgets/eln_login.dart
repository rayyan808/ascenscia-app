import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/modules/elnlogin/views/eln_login_view.dart';
import 'package:ascenscia/app/modules/elnlogin/widgets/eln_login_image.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:ascenscia/app/widgets/main_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ElnLogin extends StatefulWidget {
  const ElnLogin(
      {super.key,
      required this.title,
      required this.eln,
      this.imageUrl,
      this.isCachedNetworkImage,
      this.qrCode,
      this.formItems,
      this.dropdownItems,
      this.selectedDropdown,
      required this.elnLoginController});

  final String title;
  final Eln eln;
  final String? imageUrl;
  final bool? isCachedNetworkImage;
  final Widget? qrCode;
  final List<FormItem>? formItems;
  final List<String>? dropdownItems;
  final Function(String)? selectedDropdown;
  final ElnLoginController elnLoginController;

  @override
  State<ElnLogin> createState() => _ElnLoginState();
}

class _ElnLoginState extends State<ElnLogin> {
  List<String>? _dropDownItems;
  String? _dropdownValue;
  List<FormItem>? _shownFormItems;
  late ElnLoginController elnLoginController;

  GlobalKey<FormState> _formKey = new GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _dropDownItems = widget.dropdownItems;
    _dropdownValue = _dropDownItems?[0];
    if (widget.formItems != null) {
      _shownFormItems = shownFormItems(_dropdownValue ?? null);
    }
    elnLoginController = widget.elnLoginController;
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
            widget.title,
            style: Theme.of(context).textTheme.displayLarge,
          ),
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: Theme.of(context).iconTheme.color,
            ), //BACK BUTTON
            onPressed: () async {
              elnLoginController.settingsService.setAPI("empty");

              Navigator.restorablePushNamedAndRemoveUntil(
                  Get.context!, Routes.ELN, (route) => false);
              Get.delete<ElnLoginView>();
            },
          ),
          actions: [],
        ),
        body: widget.qrCode != null
            ? widget.qrCode
            : Container(
                padding: EdgeInsets.all(20),
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.background),
                child: SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (widget.imageUrl != null) ...[
                              // Image
                              ElnLoginImage(
                                  imageUrl: widget.imageUrl!,
                                  cachedNetworkImage:
                                      widget.isCachedNetworkImage),
                            ],
                            if (_dropDownItems != null) ...[
                              Padding(
                                padding: const EdgeInsets.only(top: 20.0),
                                child: DropdownButton(
                                  items: _dropDownItems
                                      ?.map<DropdownMenuItem<String>>(
                                          (String value) {
                                    return DropdownMenuItem<String>(
                                      value: value,
                                      child: Text(value),
                                    );
                                  }).toList(),
                                  style: Theme.of(Get.context!)
                                      .textTheme
                                      .labelLarge!
                                      .copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .secondary),
                                  value: _dropdownValue,
                                  onChanged: (String? newValue) {
                                    setState(() {
                                      if (newValue != null) {
                                        _dropdownValue = newValue;
                                        _shownFormItems =
                                            shownFormItems(newValue);
                                        selectedDropdownItem(newValue);
                                      }
                                    });
                                  },
                                  isExpanded: true,
                                ),
                              ),
                            ],
                            if (_shownFormItems != null) ...[
                              Form(
                                key: _formKey,
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: _shownFormItems?.length,
                                  itemBuilder: ((context, index) {
                                    return Column(
                                      children: [
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 20.0),
                                          child: Row(children: [
                                            Expanded(
                                              flex: 5,
                                              child: TextFormField(
                                                onSaved: _shownFormItems?[index]
                                                    .onChanged,
                                                initialValue:
                                                    _shownFormItems?[index]
                                                            .initialValue ??
                                                        null,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .labelLarge!
                                                    .copyWith(
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .secondary),
                                                textInputAction:
                                                    TextInputAction.done,
                                                obscureText:
                                                    _shownFormItems?[index]
                                                            .obscureText ==
                                                        true,
                                                decoration: InputDecoration(
                                                    hintText:
                                                        _shownFormItems?[index]
                                                            .hintText,
                                                    fillColor: Theme.of(context)
                                                        .colorScheme
                                                        .surface),
                                                onChanged: (value) {
                                                  _shownFormItems?[index]
                                                      .value = value;
                                                },
                                              ),
                                            ),
                                            // IF button != null
                                            _shownFormItems?[index].button !=
                                                    null
                                                ? Expanded(
                                                    flex: 2,
                                                    child:
                                                        _shownFormItems![index]
                                                            .button!,
                                                  )
                                                : Container()
                                          ]),
                                        ),
                                      ],
                                    );
                                  }),
                                ),
                              ),
                            ],
                            Spacer(),
                            Column(
                              children: [
                                SizedBox(
                                  height: 45,
                                  width:
                                      MediaQuery.of(context).size.width * 0.7,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            UiConstants.primaryColor,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12))),
                                    onPressed: loginCheck() == true
                                        ? () {
                                            if (_shownFormItems?.isNotEmpty ??
                                                false) {
                                              _formKey.currentState!.save();
                                            }
                                            elnLoginController
                                                .login(widget.eln);
                                          }
                                        : null,
                                    child: Text(
                                      "Login".toUpperCase(),
                                      style: Theme.of(Get.context!)
                                          .textTheme
                                          .labelLarge,
                                    ),
                                  ),
                                ),
                              ],
                            ),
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

  void selectedDropdownItem(String dropdownValue) {
    widget.selectedDropdown!(dropdownValue);
  }

  List<FormItem>? shownFormItems(String? dropdownValue) {
    switch (dropdownValue) {
      case "RSpace Community":
        return [widget.formItems![1]];
      case "RSpace Demos":
        return [widget.formItems![1]];
      default:
        return widget.formItems ?? null;
    }
  }

  bool loginCheck() {
    if (_shownFormItems == null) {
      return true;
    } else if (_shownFormItems!.every(
        (formItem) => (formItem.value != null && formItem.value!.isNotEmpty))) {
      return true;
    } else {
      return false;
    }
  }
}

class FormItem {
  final String hintText;
  final void Function(String?)? onChanged;
  final bool? obscureText;
  final String? initialValue;
  String? value;
  final Widget? button;

  FormItem(
      {required this.hintText,
      required this.onChanged,
      this.button,
      this.obscureText,
      this.value,
      this.initialValue});
}
