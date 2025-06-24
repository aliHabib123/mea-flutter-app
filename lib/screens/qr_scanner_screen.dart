import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mea_mobile/services/api/vendor_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  bool _isScanning = true;
  bool _hasScanned = false;
  bool _isTorchOn = false;
  bool _isProcessing = false;
  String? _scanResult;
  
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  final VendorService _vendorService = VendorService();
  
  // In order to get hot reload to work we need to pause the camera if the platform
  // is android, or resume the camera if the platform is iOS.
  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid) {
      controller?.pauseCamera();
    } else if (Platform.isIOS) {
      controller?.resumeCamera();
    }
  }
  
  @override
  void dispose() {
    controller?.dispose();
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
                QRView(
                  key: qrKey,
                  onQRViewCreated: _onQRViewCreated,
                  overlay: QrScannerOverlayShape(
                    borderColor: Colors.white,
                    borderRadius: 10,
                    borderLength: 30,
                    borderWidth: 10,
                    cutOutSize: 250,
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
                  Row(
                    children: [
                      const Text(
                        "Scan Result",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 16),
                      if (_isProcessing)
                        const SizedBox(
                          width: 20, 
                          height: 20, 
                          child: CircularProgressIndicator(strokeWidth: 2.0),
                        ),
                    ],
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
  
  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {
      if (_hasScanned || scanData.code == null) return;
      
      setState(() {
        _isScanning = false;
        _hasScanned = true;
        _isProcessing = true;
        _scanResult = scanData.code;
      });
      
      try {
        final Map<String, dynamic> data = jsonDecode(_scanResult!);
        if (data.containsKey('userId')) {
          // Extract user ID from QR code
          final userId = data['userId'];
          if (userId is int || userId is String) {
            // Call vendor scan API
            _logVendorScan(int.parse(userId.toString()));
          } else {
            _showErrorMessage("Invalid user ID format");
            setState(() => _isProcessing = false);
          }
        } else {
          _showErrorMessage("Invalid QR Code: Missing user ID");
          setState(() => _isProcessing = false);
        }
      } catch (e) {
        _showErrorMessage("Invalid QR Code format");
        setState(() => _isProcessing = false);
      }
    });
  }
  
  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }
  
  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }
  
  Future<void> _logVendorScan(int userId) async {
    try {
      await _vendorService.logVendorScan(userId); // Call API without storing unused response
      setState(() => _isProcessing = false);
      
      _showSuccessMessage("User ID: $userId verified and logged successfully");
      
      // Optional: Navigate back after successful scan
      // Future.delayed(const Duration(seconds: 2), () {
      //   if (mounted) Navigator.of(context).pop();
      // });
      
    } catch (e) {
      setState(() => _isProcessing = false);
      _showErrorMessage("Error logging scan: ${e.toString()}");
    }
  }
  
  void _toggleTorch() async {
    await controller?.toggleFlash();
    final flashStatus = await controller?.getFlashStatus() ?? false;
    setState(() {
      _isTorchOn = flashStatus;
    });
  }
  
  void _resetScan() {
    setState(() {
      _hasScanned = false;
      _isScanning = true;
      _scanResult = null;
    });
    // Resume scanning
    controller?.resumeCamera();
  }
}
