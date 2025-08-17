// lib/widgets/chatbot_view.dart

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ChatbotView extends StatefulWidget {
  const ChatbotView({super.key});

  @override
  State<ChatbotView> createState() => _ChatbotViewState();
}

class _ChatbotViewState extends State<ChatbotView> {
  late final WebViewController _controller;
  bool _isLoadingPage = true;

  // <<<--- IMPORTANT: REPLACE THIS WITH YOUR BOTPRESS URL ---
  final String botpressUrl = "https://cdn.botpress.cloud/webchat/v3.2/shareable.html?configUrl=https://files.bpcontent.cloud/2025/08/14/12/20250814121037-3KV50KST.json";

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (String url) {
            if (mounted) {
              setState(() {
                _isLoadingPage = false;
              });
            }
          },
          onWebResourceError: (WebResourceError error) {
            // Optional: Handle errors here, maybe show a message.
            print("Webview error: ${error.description}");
          },
        ),
      )
      ..loadRequest(Uri.parse(botpressUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // This is the little drag handle at the top of the bottom sheet
        Container(
          width: 40,
          height: 5,
          margin: const EdgeInsets.symmetric(vertical: 10.0),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(10.0),
          ),
        ),
        // The WebView will take up the rest of the available space
        Expanded(
          child: Stack(
            children: [
              WebViewWidget(controller: _controller),
              if (_isLoadingPage)
                const Center(
                  child: CircularProgressIndicator(),
                ),
            ],
          ),
        ),
      ],
    );
  }
}