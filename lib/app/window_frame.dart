import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:yaru/yaru.dart';

/// Rounds the corners of the application window.
///
/// GTK draws the shadow and border of the window with rounded corners, but
/// the window background and Flutter's frame are rectangles that cover them.
/// While the window floats, the Linux runner makes both transparent
/// (`kWindowCss` in `linux/runner/my_application.cc`, same radius), and this
/// widget leaves the corners unpainted. Maximized and fullscreen windows have
/// square corners and are not clipped.
///
/// A tiled window is square too, but is not reported as such: the corners
/// left there show the native window background, which gets the colour of
/// the pages so that they do not show.
class WindowFrame extends StatefulWidget {
  const WindowFrame({super.key, required this.child});

  /// [kYaruWindowRadius]; the runner uses the same value.
  static const radius = kYaruWindowRadius;

  final Widget child;

  @override
  State<WindowFrame> createState() => _WindowFrameState();
}

class _WindowFrameState extends State<WindowFrame> {
  StreamSubscription<YaruWindowState>? _states;
  bool _square = false;
  Color? _background;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _states ??= YaruWindow.states(context).listen(
      (state) {
        final square =
            (state.isMaximized ?? false) || (state.isFullscreen ?? false);
        if (square != _square && mounted) setState(() => _square = square);
      },
      // Without the native window plugin (tests, other platforms) the
      // window simply keeps its rounded corners.
      onError: (Object _) {},
    );
    final background = Theme.of(context).scaffoldBackgroundColor;
    if (background != _background) {
      _background = background;
      unawaited(
        YaruWindow.setBackground(context, background).catchError((Object _) {}),
      );
    }
  }

  @override
  void dispose() {
    unawaited(_states?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _square
      ? widget.child
      : ClipRRect(
          borderRadius: BorderRadius.circular(WindowFrame.radius),
          child: widget.child,
        );
}
