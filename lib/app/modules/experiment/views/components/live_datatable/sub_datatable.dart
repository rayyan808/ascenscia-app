import 'package:flutter/material.dart';

class SubDataTable extends StatefulWidget {
  final double cellWidth;
  final double cellHeight;
  final double cellMargin;
  final double cellSpacing;
  final int selectedIndex;
  final List<dynamic> fillingInCells;
  final List<dynamic> rowCells;
  final List<List<String>> subTable;
  final Function(int int) selectedIndexCallback;

  const SubDataTable(
      {super.key,
      this.cellHeight = 70.0,
      this.cellWidth = 140.0,
      this.cellMargin = 20.0,
      this.cellSpacing = 20.0,
      required this.selectedIndex,
      required this.selectedIndexCallback,
      required this.fillingInCells,
      required this.rowCells,
      required this.subTable});

  @override
  State<SubDataTable> createState() => _SubDataTableState();
}

class _SubDataTableState extends State<SubDataTable> {
  late List<TextEditingController> _controllers;
  late List<FocusNode> _focusnodes;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
        widget.subTable.length * widget.subTable.first.length,
        (i) => TextEditingController());

    // Map through values to set values
    widget.subTable.asMap().entries.map((row) {
      row.value.asMap().entries.map((c) {
        // Based on i * 4 + j
        int index = row.key * row.value.length + c.key;
        // _controllers[index].text = c.value;
        print(index);
      }).toList();
    }).toList();

    _focusnodes = List.generate(
        widget.subTable.length * widget.subTable.first.length,
        (i) => FocusNode());

    for (var i = 0; i < _focusnodes.length; i++) {
      _focusnodes[i].addListener(_requestFocus);
    }
  }

  @override
  void didUpdateWidget(covariant SubDataTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _selectedIndex = widget.selectedIndex;
      _focusnodes[_selectedIndex].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return DataTable(
        horizontalMargin: widget.cellMargin,
        columnSpacing: widget.cellSpacing,
        headingRowHeight: widget.cellHeight,
        dataRowMaxHeight: widget.cellHeight,
        columns: widget.rowCells.map((c) {

          return DataColumn(
              label: SizedBox(width: widget.cellWidth, child: Text('')));
        }).toList(),
        rows: widget.subTable.asMap().entries.map((row) {
          return DataRow(
              cells: row.value.asMap().entries.map((c) {
            // Based on i * 4 + j
            int index = row.key * row.value.length + c.key;
                  _controllers[index].text = c.value;

            return DataCell(
              SizedBox.expand(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  color: widget.fillingInCells.contains(index)
                      ? Colors.lightGreen
                      : Colors.transparent,
                  child: TextFormField(
                    decoration: InputDecoration(
                        fillColor: _focusnodes[index].hasFocus
                            ? Colors.green
                            : Colors.transparent),
                    controller: _controllers[index],
                    focusNode: _focusnodes[index],
                    onChanged: (value) {
                      _controllers[_selectedIndex].text = value;
                    },
                    onTap: () {
                      setState(
                        () {
                          print(index);
                          _selectedIndex = index;
                          widget.selectedIndexCallback(index);
                        },
                      );
                    },
                  ),
                ),
              ),
            );
          }).toList());
        }).toList());
  }

  void _requestFocus() {
    setState(() {
      _focusnodes[_selectedIndex].requestFocus();
    });
  }
}
