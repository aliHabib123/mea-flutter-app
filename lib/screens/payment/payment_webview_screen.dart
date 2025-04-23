import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:mea_mobile/services/api/api_constants.dart';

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
                final successUrl = '${ApiConstants.baseUrl}/payment-success';
                final failureUrl = '${ApiConstants.baseUrl}/payment-failure';
                if (request.url == successUrl) {
                  Navigator.of(context).pop('success');
                  return NavigationDecision.prevent;
                }
                if (request.url == failureUrl) {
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
