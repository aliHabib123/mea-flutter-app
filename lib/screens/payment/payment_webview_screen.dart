import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentWebViewScreen extends StatefulWidget {
  final String paymentUrl;
  const PaymentWebViewScreen({super.key, required this.paymentUrl});

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  // String? _previousInvoicePayUrl;

  @override
  void initState() {
    super.initState();
    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageStarted: (url) {
                // Show loading indicator
                setState(() => _isLoading = true);
              },
              onPageFinished: (url) {
                setState(() => _isLoading = false);
              },
              onNavigationRequest: (NavigationRequest request) {
                debugPrint('Navigation request: ${request.url}');
                
                // Check if URL contains the success path (more flexible matching)
                if (request.url.contains('/payment-success')) {
                  debugPrint('Payment success detected: ${request.url}');
                  Navigator.of(context).pop('success');
                  return NavigationDecision.prevent;
                }
                
                // Check if URL contains the failure path
                if (request.url.contains('/payment-failure')) {
                  debugPrint('Payment failure detected: ${request.url}');
                  Navigator.of(context).pop('failure');
                  return NavigationDecision.prevent;
                }
                // If redirected to /invoice/pay/ and matches previous, treat as failure
                // if (request.url.contains('/invoice/pay/')) {
                //   if (_previousInvoicePayUrl == request.url) {
                //     Navigator.of(context).pop('failure');
                //     return NavigationDecision.prevent;
                //   }
                //   _previousInvoicePayUrl = request.url;
                // }
                return NavigationDecision.navigate;
              },
            ),
          )
          ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Payment'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
