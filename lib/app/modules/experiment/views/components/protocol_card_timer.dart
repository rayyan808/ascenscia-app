import 'package:ascenscia/app/data/models/protocol_step_model.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProtocolCardTimer extends StatelessWidget {
  final ProtocolStepTimer protocolStepTimer;

  const ProtocolCardTimer({super.key, required this.protocolStepTimer});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          GestureDetector(
            onLongPress: () {},
            child: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
              margin: EdgeInsets.fromLTRB(0, 0, 5, 0),
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(10)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                 
                  Center(
                    child: Text(
                        protocolStepTimer.formatTime(),
                        style: GoogleFonts.openSans(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
