import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../services/firestore_service.dart';

class ScanQRScreen extends StatefulWidget {
  const ScanQRScreen({super.key});

  @override
  State<ScanQRScreen> createState() => _ScanQRScreenState();
}

class _ScanQRScreenState extends State<ScanQRScreen> {
  final firestore = FirestoreService();

  bool isScanning = true;
  String lastScanned = "";

  void handleScan(String code) async {
    if (!isScanning) return;

    setState(() {
      isScanning = false;
      lastScanned = code;
    });

    final result = await firestore.verifyQR(code);

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0E3B43),
        title: Text(
          result ? "Valid QR ✅" : "Invalid QR ❌",
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          result
              ? "Attendance marked successfully"
              : "This QR is not valid or already used",
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                isScanning = true;
              });
            },
            child: const Text(
              "SCAN AGAIN",
              style: TextStyle(color: Colors.orange),
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E3B43),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text("Scan QR"),
      ),
      body: Column(
        children: [
          /// 📷 SCANNER VIEW
          Expanded(
            child: MobileScanner(
              controller: MobileScannerController(
                detectionSpeed: DetectionSpeed.noDuplicates,
              ),
              onDetect: (barcodeCapture) {
                final List<Barcode> barcodes = barcodeCapture.barcodes;

                for (final barcode in barcodes) {
                  final String? code = barcode.rawValue;

                  if (code != null) {
                    handleScan(code);
                    break; // prevent multiple triggers
                  }
                }
              },
            ),
          ),

          /// 📄 LAST SCANNED INFO
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Colors.orange)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Last Scanned:",
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 5),
                Text(
                  lastScanned.isEmpty ? "None" : lastScanned,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}