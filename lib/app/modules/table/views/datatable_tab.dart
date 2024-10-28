import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/table/controllers/table_controller.dart';
import 'package:flutter/material.dart';

class DatatableTab extends StatefulWidget {
  final List<Widget>? guidanceText;
  final List<String>? instructionText;

  // TODO: check if these two value can be removed
  final List<String>? tableData;
  final int? columnLength;

  final Widget? wave;
  final Widget? onBack;
  final Widget? onProceed;
  final Widget datatable;

  final TableController tableController;

  const DatatableTab(
      {super.key,
      this.columnLength,
      this.tableData,
      this.guidanceText,
      this.instructionText,
      this.wave,
      this.onBack,
      this.onProceed,
      required this.datatable,
      required this.tableController});

  @override
  State<StatefulWidget> createState() {
    return _TableDynamicCellsTabWithState();
  }
}

class _TableDynamicCellsTabWithState extends State<DatatableTab> {
  // TODO: check if this serves any purpose
  // List<String> tableData = [];
  // int columnLength = 0;
  late TableDirection tableDirection;
  late TableController tableController;

  @override
  void initState() {
    tableController = widget.tableController;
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (widget.guidanceText != null &&
                  widget.guidanceText!.isNotEmpty)
                ...widget.guidanceText!.map((e) => Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: e,
                    )),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(0, 20, 0, 20),
                  child: InteractiveViewer(
                    constrained: true,
                    child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SingleChildScrollView(
                            scrollDirection: Axis.vertical,
                            child: widget.datatable)),
                  ),
                ),
              ),
              if (widget.instructionText != null &&
                  widget.instructionText!.isNotEmpty)
                ...widget.instructionText!.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 5.0),
                    child: Text(
                      e,
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                          fontSize: 12,
                          fontStyle: FontStyle.italic),
                    ),
                  ),
                ),
              if (widget.wave != null) ...[widget.wave!],
              SizedBox(height: 20),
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
        ),
      ),
    );
  }
}
