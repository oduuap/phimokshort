import 'dart:async';

import 'package:flutter/material.dart';
import 'package:okshort/core/services/connectivity_service.dart';

/// Wrap bất kỳ widget nào với banner "Mất kết nối" trượt từ trên xuống.
class NoInternetBanner extends StatefulWidget {
  final Widget child;

  const NoInternetBanner({super.key, required this.child});

  @override
  State<NoInternetBanner> createState() => _NoInternetBannerState();
}

class _NoInternetBannerState extends State<NoInternetBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;

  bool _isOffline = false;
  StreamSubscription<bool>? _sub;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _checkInitial();
    _listenChanges();
  }

  Future<void> _checkInitial() async {
    final connected = await ConnectivityService.instance.isConnected;
    if (!mounted) return;
    if (!connected) _showBanner();
  }

  void _listenChanges() {
    _sub = ConnectivityService.instance.onConnectivityChanged.listen((connected) {
      if (!mounted) return;
      if (connected) {
        _hideBanner();
      } else {
        _showBanner();
      }
    });
  }

  void _showBanner() {
    setState(() => _isOffline = true);
    _controller.forward();
  }

  void _hideBanner() {
    _controller.reverse().then((_) {
      if (mounted) setState(() => _isOffline = false);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_isOffline)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SlideTransition(
              position: _slideAnimation,
              child: _BannerContent(),
            ),
          ),
      ],
    );
  }
}

class _BannerContent extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      color: const Color(0xFFD32F2F),
      padding: EdgeInsets.fromLTRB(16, topPadding + 8, 16, 10),
      child: const Row(
        children: [
          Icon(Icons.wifi_off_rounded, color: Colors.white, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Không có kết nối internet',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
