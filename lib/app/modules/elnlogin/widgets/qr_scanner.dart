import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/modules/elnlogin/controllers/eln_login_controller.dart';
import 'package:ascenscia/app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

class QRScanner extends StatefulWidget {
  final ElnLoginController elnLoginController;

  const QRScanner(this.elnLoginController, {Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _QRScannerState();
}

class _QRScannerState extends State<QRScanner> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  late ElnLoginController elnLoginController;
  late QRViewController controller;
  bool loadingQR = false;

  @override
  void initState() {
    super.initState();
    elnLoginController = widget.elnLoginController;
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Stack(
          alignment: Alignment.center,
          children: [
            QRView(
              key: qrKey,
              onQRViewCreated: _onQRViewCreated,
            ),
            if (loadingQR)
              Container(
                width: MediaQuery.of(context).size.width * 0.7,
                height: MediaQuery.of(context).size.height * 0.35,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Lottie.asset('assets/lottie/loading.json'),
              ),
          ],
        ),
      ),
    );
  }

void _onQRViewCreated(QRViewController qrController) {
  controller = qrController;
  controller.scannedDataStream.listen((Barcode scanData) async {
    final code = scanData.code;
    if (code == null) {
      Navigator.restorablePushNamedAndRemoveUntil(
        context,
        Routes.ELEMENTALOGIN,
        (route) => false,
      );
    } else if (code.contains(';') && !loadingQR) {
      setState(() => loadingQR = true);
      await controller.pauseCamera(); // 🔒 Stop multiple triggers

      elnLoginController.qrCode = code;
      elnLoginController.login(Eln.ElabJournal, context);

      if (mounted) {
        setState(() => loadingQR = false);
        await controller.resumeCamera(); // 🔓 Optionally resume
      }
    }
  });
}
}
