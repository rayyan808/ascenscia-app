import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/routes/app_pages.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScanner extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _QRScannerState();
}

class _QRScannerState extends State<QRScanner> {
  final qrKey = GlobalKey(debugLabel: 'QR');
  final loginController = Get.find<ElnLoginController>();
  MobileScannerController controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates, detectionTimeoutMs: 1500);
  Barcode? barcode;
  bool loggedIn = false;
  bool loadingQR = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  void reassemble() async {
    super.reassemble();
/*    if (Platform.isAndroid) {
      controller!.pauseCamera();
    } else if (Platform.isIOS) {
      controller!.resumeCamera();
    }
    controller!.resumeCamera();*/
  }

  @override
  Widget build(BuildContext context) => SafeArea(
          child: Scaffold(
              body: Stack(
        alignment: Alignment.center,
        children: [buildQrView(context), Container(child: QRText())],
      )));

  Widget QRText() => barcode != null && loadingQR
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
      : Container();

  Widget buildQrView(BuildContext context) => MobileScanner(
      controller: controller,
      onDetect: (capture) {
        final List<Barcode> barcodes = capture.barcodes;
        if (barcodes[0].rawValue == null) {
          Get.snackbar("Error", "Could not read QR.",
              backgroundColor: UiConstants.redAccent, colorText: Colors.white);
          Get.offAndToNamed(Routes.ELEMENTALOGIN);
        } else {
          final String code = barcodes[0].rawValue!;
          if (code.contains(';')) {

            loginController.qrCode = code;
            loginController.login(ElnType.elabJournal);




            // loginController.elabJournalLogin(code).then((value) => {
            //       if (value)
            //         {Get.offAndToNamed(Routes.HOME), this.controller.dispose()}
            //       else
            //         {
            //           Get.snackbar("Error", "Invalid QR.",
            //               backgroundColor: UiConstants.redAccent,
            //               colorText: Colors.white)
            //         }
            //     }
            //     );
          }
        }
      });
/*
  void onQRViewCreated(QRViewController controller) {
    
    this.controller = controller;
    String code;
    controller.scannedDataStream.listen((barcode) async => {
          code = barcode.code ?? "null",
          if (!loggedIn)
            { 
                    this.barcode = barcode,
                    controller.pauseCamera(),
                    this.loadingQR = true,
                    await loginController.qrLogin(code).then((value) => 
                    {
                      loggedIn = value,
                      if (loggedIn) {
                        this.loadingQR= false,
                        controller.stopCamera(),
                        Get.offAndToNamed(Routes.HOME),
                      }
                    }),
                    
            }
        });
  }*/
}
