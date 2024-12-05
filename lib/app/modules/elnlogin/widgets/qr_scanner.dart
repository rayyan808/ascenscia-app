import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:ascenscia/main.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScanner extends StatefulWidget {
  final ElnLoginController elnLoginController;

  const QRScanner(this.elnLoginController);

  @override
  State<StatefulWidget> createState() => _QRScannerState();
}

class _QRScannerState extends State<QRScanner> {
  final qrKey = GlobalKey(debugLabel: 'QR');
  late ElnLoginController elnLoginController;
  MobileScannerController controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates, detectionTimeoutMs: 1500);
  Barcode? barcode;
  bool loggedIn = false;
  bool loadingQR = false;

  @override
  void initState() {
    elnLoginController = widget.elnLoginController;
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Scaffold(
          body: Stack(
            alignment: Alignment.center,
            children: [
              MobileScanner(
                  controller: controller,
                  onDetect: (capture) {
                    final List<Barcode> barcodes = capture.barcodes;
                    if (barcodes[0].rawValue == null) {
                      Navigator.restorablePushNamedAndRemoveUntil(
                          context, Routes.ELEMENTALOGIN, (route) => false);
                    } else {
                      final String code = barcodes[0].rawValue!;
                      if (code.contains(';')) {
                        elnLoginController.qrCode = code;
                        elnLoginController.login(Eln.ElabJournal, context);
                      }
                    }
                  }),
              Container(
                  child: barcode != null && loadingQR
                      ? Container(
                          width: MediaQuery.of(context).size.width * 0.7,
                          height: MediaQuery.of(context).size.height * 0.35,
                          alignment: Alignment.center,
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            //color: Colors.green,
                          ),
                          child: Lottie.asset('assets/lottie/loading.json'),

                          //Text(
                          //     barcode != null ? 'Result : ${barcode!.code}' :'',
                          //     maxLines: 3,
                          // )
                        )
                      : Container())
            ],
          ),
        ),
      );
}
