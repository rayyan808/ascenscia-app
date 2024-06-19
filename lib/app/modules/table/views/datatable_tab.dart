import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DatatableTab extends StatefulWidget {
  final List<String>? tableData;
  final int? columnLength;
  final List<Widget>? guidanceText;
  final List<String>? instructionText;

  final Widget? wave;
  final Widget? onBack;
  final Widget? onProceed;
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
      resizeToAvoidBottomInset: false,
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
                    e,
                    SizedBox(
                      height: 10,
                    )
                  ],
                ),
              ),
            Expanded(
              child: Column(
                children: [
                  Padding(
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
                  if (widget.instructionText != null &&
                      widget.instructionText!.isNotEmpty)
                    ...widget.instructionText!.map(
                      (e) => Column(
                        children: [
                          Text(
                            e,
                            style: Theme.of(context)
                                .textTheme
                                .displayLarge!
                                .copyWith(
                                    color:
                                        Theme.of(context).colorScheme.secondary,
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic),
                          ),
                          SizedBox(
                            height: 5,
                          )
                        ],
                      ),
                    ),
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
                      SizedBox(height: 45, child: widget.onBack),
                    ],
                    if (widget.onProceed != null) ...[
                      SizedBox(height: 45, child: widget.onProceed),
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
