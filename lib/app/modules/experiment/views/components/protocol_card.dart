import 'package:ascenscia/app/data/models/protocol_step_model.dart';
import 'package:ascenscia/app/data/models/table_model.dart';
import 'package:ascenscia/app/modules/experiment/controllers/experiment_controller.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/services/settings_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class ProtocolCard extends StatelessWidget {
  final int index;
  final ProtocolStepModel protocolStep;
  final bool isActive;
  ProtocolCard(
      {required this.index,
      required this.protocolStep,
      required this.isActive});
  @override
  Widget build(BuildContext context) {
    ExperimentController controller = Get.find<ExperimentController>();
    SettingsService settingsService = Get.find<SettingsService>();
    return GestureDetector(
      onLongPress: () => {
        controller.onLongPressProtocolStep(index),
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: isActive
                  ? Theme.of(context).disabledColor
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10)),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    height: 28,
                    width: 28,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(13),
                        color: isActive
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.secondary),
                    child: Center(
                        child: Text(
                            settingsService.getAPI() == "LabOperator"
                                ? protocolStep.textContent.split(":")[1]
                                : "${index + 1}",
                            style: GoogleFonts.openSans(
                                color: isActive
                                    ? Colors.white
                                    : Theme.of(context).colorScheme.background,
                                fontWeight: FontWeight.w400,
                                fontSize: 16))),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Expanded(
                    child: Text(
                        settingsService.getAPI() == "LabOperator"
                            ? protocolStep.textContent.split(":")[0]
                            : protocolStep.textContent,
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge!
                            .copyWith(fontSize: 16)),
                  )
                ],
              ),
              protocolStep.tableData.name != ''
                  ? table(protocolStep.tableData)
                  : Container()
            ],
          ),
        ),
      ),
    );
  }
}

Widget table(TableModel tableModel) {
  print("TABLEDATA");
  // Extract column headers and row data
  final List<String> headers = tableModel.matrix.first;
  final List<List<String>> rows = tableModel.matrix
      .sublist(1)
      .map((row) => List<String>.from(row))
      .toList();
  return SingleChildScrollView(
      scrollDirection: Axis.horizontal, // Horizontal scrolling
      child: GestureDetector(
        onLongPress: () {
          Get.toNamed(Routes.TABLE, arguments: [tableModel, false, true]);
        },
        child: Container(
          constraints: BoxConstraints(maxHeight: 200),
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical, // Vertical scrolling
            child: DataTable(
              columns: headers
                  .map((header) => DataColumn(label: Text(header)))
                  .toList(),
              rows: rows
                  .map(
                    (row) => DataRow(
                      cells: row.map((cell) => DataCell(Text(cell))).toList(),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ));
}
