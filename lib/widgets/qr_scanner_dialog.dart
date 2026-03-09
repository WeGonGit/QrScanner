import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/qr_scanner_service.dart';

class QRScannerDialog extends StatefulWidget {
  const QRScannerDialog({super.key});

  @override
  State<QRScannerDialog> createState() => _QRScannerDialogState();
}

class _QRScannerDialogState extends State<QRScannerDialog> {
  final MobileScannerController controller = MobileScannerController();
  bool _isScanned = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        height: 400,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF13348B), width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            children: [
              MobileScanner(
                controller: controller,
                onDetect: _handleQrDetect,
              ),

              Positioned(
                right: 10,
                top: 10,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () {
                    controller.stop();
                    Navigator.pop(context);
                  },
                ),
              ),

              _buildScanFrame(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScanFrame() {
    return Center(
      child: Container(
        width: 220,
        height: 220,
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.5),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  void _handleQrDetect(BarcodeCapture capture) async {
    if (_isScanned) return;

    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    setState(() => _isScanned = true);

    String rawQR = barcodes.first.rawValue ?? "";
    debugPrint("QR SCANNED: $rawQR");

    String qrId = QRScannerService.extractQrId(rawQR);

    if (qrId.isEmpty) {
      _showResult("Invalid QR Code");
      return;
    }

    controller.stop();
    _showApprovalDialog(qrId);
  }

  void _showApprovalDialog(String qrId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Login Request"),
        content: const Text(
          "A login request was detected.\nDo you want to approve this login?",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showResult("Login Rejected");
              controller.start();
              setState(() => _isScanned = false);
            },
            child: const Text(
              "Reject",
              style: TextStyle(color: Colors.red),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _processValidation(qrId);
            },
            child: const Text(
              "Approve",
              style: TextStyle(color: Colors.green),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _processValidation(String qrId) async {
    String result = await QRScannerService.validateQr(qrId);

    if (!mounted) return;

    _showResult(result);
  }

  void _showResult(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("QR Validation Result"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // close result dialog

              // if login successful -> close scanner dialog
              if (message.toLowerCase().contains("success") ||
                  message.toLowerCase().contains("approved") ||
                  message.toLowerCase().contains("validated")) {
                Navigator.of(context).pop();
              } else {
                controller.start();
                setState(() => _isScanned = false);
              }
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.stop();
    controller.dispose();
    super.dispose();
  }
}