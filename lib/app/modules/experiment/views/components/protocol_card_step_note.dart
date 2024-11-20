import 'package:flutter/material.dart';

class ProtocolCardStepNotes extends StatelessWidget {
  final List<String> protocolStepNotes;

  const ProtocolCardStepNotes({super.key, required this.protocolStepNotes});

  @override
  Widget build(BuildContext context) {
    return Container(
      child: ExpansionTile(
        shape: const Border(),
        title: Text('Step notes'),
        children: [
          Container(
            child: ListView.builder(
                shrinkWrap: true,
                itemCount: protocolStepNotes.length,
                itemBuilder: (context, index) => ListTile(title: Text(protocolStepNotes[index]))),
          ),
        ],
      ),
    );
  }
}
