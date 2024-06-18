import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DatatableTab extends StatefulWidget {
  final List<String>? tableData;
  final int? columnLength;
  final List<String>? guidanceText;
  final List<String>? instructionText;

  final Widget? wave;
  final void Function()? onBack;
  final void Function()? onProceed;
  final String? backText;
  final String? proceedText;
  final Widget datatable;

  const DatatableTab(
      {super.key,
      this.columnLength,
      this.tableData,
      this.guidanceText,
      this.instructionText,
      this.wave,
      this.onBack,
      this.onProceed,
      this.backText = 'Back',
      this.proceedText = 'Continue',
      required this.datatable});

  @override
  State<StatefulWidget> createState() {
    return _TableDynamicCellsTabWithState();
  }
}

class _TableDynamicCellsTabWithState extends State<DatatableTab> {
  TableController tableController = Get.find<TableController>();

  List<String> tableData = [];
  int columnLength = 0;
  late TableDirection tableDirection;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(20),
        width: double.infinity,
        height: double.infinity,
        decoration:
            BoxDecoration(color: Theme.of(context).colorScheme.background),
        child: SafeArea(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
            if (widget.guidanceText != null && widget.guidanceText!.isNotEmpty)
              ...widget.guidanceText!.map(
                (e) => Column(
                  children: [
                    Text(e,
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall!
                            .copyWith(
                                color:
                                    Theme.of(context).colorScheme.secondary)),
                    SizedBox(
                      height: 10,
                    )
                  ],
                ),
              ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(0, 10, 0, 10),
                child: InteractiveViewer(
                  constrained: true,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: widget.datatable,
                    ),
                  ),
                ),
              ),
            ),
            if (widget.instructionText != null &&
                widget.instructionText!.isNotEmpty)
              ...widget.instructionText!.map(
                (e) => Column(
                  children: [
                    Text(
                      e,
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                          fontSize: 12,
                          fontStyle: FontStyle.italic),
                    ),
                    SizedBox(
                      height: 10,
                    )
                  ],
                ),
              ),
            if (widget.wave != null) ...[widget.wave!],
            SizedBox(height: 20),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (widget.onBack != null) ...[
                      SizedBox(
                        height: 45,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  Theme.of(context).colorScheme.shadow,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12))),
                          onPressed: widget.onBack,
                          child: Text(
                            widget.backText!.toUpperCase(),
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                      ),
                    ],
                    if (widget.onProceed != null) ...[
                      SizedBox(
                        height: 45,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: UiConstants.primaryColor,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12))),
                          onPressed: widget.onProceed,
                          child: Text(
                            widget.proceedText!.toUpperCase(),
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                      ),
                    ],
                  ],
                )
              ],
            ),
          ]),
        ),
      ),
    );
  }
}
