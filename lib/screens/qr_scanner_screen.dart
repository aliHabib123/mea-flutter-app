import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  bool _isScanning = true;
  bool _hasScanned = false;
  bool _isTorchOn = false;
  String? _scanResult;
  
  final MobileScannerController _scannerController = MobileScannerController();
  
  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Scan QR Code"),
        backgroundColor: AppTheme.meaGrey.withOpacity(0.3),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        elevation: 1,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
            decoration: BoxDecoration(
              color: AppTheme.meaBlue,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(4.0),
                bottomRight: Radius.circular(4.0),
              ),
            ),
            child: Column(
              children: [
                const Text(
                  "User Verification",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Scan the user's QR code to verify their identity",
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          
          // QR Scanner
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Camera Scanner
                MobileScanner(
                  controller: _scannerController,
                  onDetect: _onQRCodeDetected,
                ),
                
                // Scan Target Frame
                Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 3),
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                ),
                
                // Scanning Indicator
                if (_isScanning && !_hasScanned)
                  Positioned(
                    bottom: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.meaRed),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "Scanning...",
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                
                // Controls
                Positioned(
                  top: 20,
                  right: 20,
                  child: Column(
                    children: [
                      // Torch toggle
                      FloatingActionButton.small(
                        onPressed: _toggleTorch,
                        backgroundColor: _isTorchOn ? AppTheme.meaRed : Colors.white,
                        child: Icon(
                          _isTorchOn ? Icons.flash_on : Icons.flash_off,
                          color: _isTorchOn ? Colors.white : Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Reset scan button (only visible after scan)
                      if (_hasScanned)
                        FloatingActionButton.small(
                          onPressed: _resetScan,
                          backgroundColor: Colors.white,
                          child: const Icon(
                            Icons.refresh,
                            color: Colors.black54,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Scan Result
          if (_scanResult != null) 
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4.0),
                  topRight: Radius.circular(4.0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Scan Result",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _scanResult!,
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
  
  void _onQRCodeDetected(BarcodeCapture capture) {
    if (_hasScanned || capture.barcodes.isEmpty) return;
    
    final barcode = capture.barcodes.first;
    if (barcode.rawValue == null) return;
    
    setState(() {
      _isScanning = false;
      _hasScanned = true;
      _scanResult = barcode.rawValue;
    });
    
    try {
      final Map<String, dynamic> data = jsonDecode(_scanResult!);
      if (data.containsKey('userId')) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("User ID: ${data['userId']} verified successfully"),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Invalid QR Code: Missing user ID"),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Invalid QR Code format"),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
  
  void _toggleTorch() async {
    await _scannerController.toggleTorch();
    setState(() {
      _isTorchOn = !_isTorchOn;
    });
  }
  
  void _resetScan() {
    setState(() {
      _hasScanned = false;
      _isScanning = true;
      _scanResult = null;
    });
  }
}
