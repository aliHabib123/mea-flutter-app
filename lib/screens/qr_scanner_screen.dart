import 'package:flutter/material.dart';
import 'package:mea_mobile/theme/app_theme.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  bool _isScanning = false;
  String? _scanResult;
  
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16.0),
              decoration: BoxDecoration(
                color: AppTheme.meaBlue,
                borderRadius: BorderRadius.circular(4.0),
              ),
              child: Column(
                children: [
                  const Text(
                    "User Verification",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Scan the user's QR code to verify their identity",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.8),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // QR Scanner Placeholder
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // This will be replaced with an actual camera view for scanning
                    Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.meaBlue, width: 3),
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                      child: _isScanning
                          ? const Center(child: CircularProgressIndicator())
                          : const Center(
                              child: Icon(
                                Icons.qr_code_scanner,
                                size: 100,
                                color: Colors.grey,
                              ),
                            ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Scan button
                    ElevatedButton.icon(
                      onPressed: _toggleScanner,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.meaRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      icon: Icon(_isScanning ? Icons.stop : Icons.qr_code_scanner),
                      label: Text(_isScanning ? "STOP SCANNING" : "START SCANNING"),
                    ),
                    
                    if (_scanResult != null) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              "Scan Result",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _scanResult!,
                              style: const TextStyle(fontSize: 16),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  void _toggleScanner() {
    setState(() {
      _isScanning = !_isScanning;
      
      // Simulate scan result after a delay (for demo purposes)
      if (_isScanning) {
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _isScanning = false;
              _scanResult = "{\"userId\":\"user-123\",\"timestamp\":\"2025-06-24T18:15:00.000Z\"}";
              
              // Show verification success message
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("User verified successfully"),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 2),
                ),
              );
            });
          }
        });
      } else {
        _scanResult = null;
      }
    });
  }
}
