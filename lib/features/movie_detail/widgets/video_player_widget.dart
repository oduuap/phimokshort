import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:okshort/core/models/movie.dart';
import 'package:okshort/core/theme/app_colors.dart';

/// Full-screen vertical video player.
/// Supports direct URL (video_player) and embed URL (WebView).
///
/// Controls (play/pause, seek bar) are intentionally NOT rendered here —
/// they live in the parent overlay so gestures don't conflict.
class VideoPlayerWidget extends StatefulWidget {
  final Episode episode;
  final VoidCallback? onVideoEnd;

  /// Called with the [VideoPlayerController] once it is initialised,
  /// and with `null` just before it is disposed.
  final void Function(VideoPlayerController?)? onControllerReady;

  const VideoPlayerWidget({
    super.key,
    required this.episode,
    this.onVideoEnd,
    this.onControllerReady,
  });

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  bool _useEmbed = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  @override
  void didUpdateWidget(VideoPlayerWidget old) {
    super.didUpdateWidget(old);
    if (old.episode.id != widget.episode.id) {
      _disposeController();
      _initPlayer();
    }
  }

  void _initPlayer() {
    final source = widget.episode.defaultSource;
    if (source == null) return;

    final directUrl = source.playableUrl;
    if (directUrl != null) {
      _useEmbed = false;
      _controller = VideoPlayerController.networkUrl(Uri.parse(directUrl))
        ..addListener(_onVideoProgress)
        ..initialize().then((_) {
          if (!mounted) return;
          setState(() => _initialized = true);
          _controller!.play();
          widget.onControllerReady?.call(_controller!);
        });
    } else if (source.embedUrl != null) {
      _useEmbed = true;
      setState(() => _initialized = true);
    }
  }

  void _onVideoProgress() {
    final ctrl = _controller;
    if (ctrl == null) return;
    final pos = ctrl.value.position;
    final dur = ctrl.value.duration;
    if (dur.inSeconds > 0 &&
        pos.inSeconds >= dur.inSeconds - 1 &&
        !ctrl.value.isPlaying) {
      widget.onVideoEnd?.call();
    }
  }

  void _disposeController() {
    widget.onControllerReady?.call(null); // notify parent: controller gone
    _controller?.removeListener(_onVideoProgress);
    _controller?.dispose();
    _controller = null;
    _initialized = false;
    _useEmbed = false;
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // No GestureDetector here — gesture handling belongs to the parent overlay.
    return SizedBox.expand(child: _buildContent());
  }

  Widget _buildContent() {
    if (!_initialized) {
      return const ColoredBox(
        color: Colors.black,
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
            strokeWidth: 2,
          ),
        ),
      );
    }

    if (_useEmbed) {
      final url = widget.episode.defaultSource?.embedUrl ?? '';
      return _EmbedWebView(url: url);
    }

    final ctrl = _controller;
    if (ctrl == null || !ctrl.value.isInitialized) {
      return const ColoredBox(color: Colors.black);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Colors.black),
        Center(
          child: AspectRatio(
            aspectRatio: ctrl.value.aspectRatio,
            child: VideoPlayer(ctrl),
          ),
        ),
      ],
    );
  }
}

class _EmbedWebView extends StatefulWidget {
  final String url;
  const _EmbedWebView({required this.url});

  @override
  State<_EmbedWebView> createState() => _EmbedWebViewState();
}

class _EmbedWebViewState extends State<_EmbedWebView> {
  late final WebViewController _webCtrl;

  @override
  void initState() {
    super.initState();
    _webCtrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _webCtrl);
}
