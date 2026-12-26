import 'dart:async';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:musify/main.dart';
import 'package:musify/models/position_data.dart';
import 'package:musify/services/lyrics/lyrics_models.dart';

class SyncedLyricsView extends StatefulWidget {
  const SyncedLyricsView({super.key, required this.lyrics});

  final Lyrics lyrics;

  @override
  State<SyncedLyricsView> createState() => _SyncedLyricsViewState();
}

class _SyncedLyricsViewState extends State<SyncedLyricsView> {
  StreamSubscription<PositionData>? _sub;
  List<GlobalKey> _keys = const [];
  Duration _position = Duration.zero;
  int _active = -1;

  List<LyricLine> get _lines => widget.lyrics.synced ?? const [];

  @override
  void initState() {
    super.initState();
    _prepare();
    _position = audioHandler.currentPositionData.position;
    _active = widget.lyrics.lineIndexAt(_position);
    _sub = audioHandler.positionDataStream.listen((data) {
      _position = data.position;
      final next = widget.lyrics.lineIndexAt(_position);
      if (next != _active && mounted) {
        setState(() => _active = next);
        _scrollToActive();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToActive());
  }

  @override
  void didUpdateWidget(covariant SyncedLyricsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.lyrics, widget.lyrics)) {
      _prepare();
      _active = widget.lyrics.lineIndexAt(_position);
      _scrollToActive();
    }
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    super.dispose();
  }

  void _prepare() {
    _keys = List.generate(_lines.length, (_) => GlobalKey());
  }

  void _scrollToActive() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_active < 0 || _active >= _keys.length) return;
      final ctx = _keys[_active].currentContext;
      if (ctx == null) return;
      unawaited(
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.35,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        ),
      );
    });
  }

  double _blur(int index) {
    if (_active < 0) return 2.0;
    final d = index - _active;
    if (d == 0) return 0.0;
    if (d == -1) return 1.8;
    if (d < -1) return 4.0;
    if (d == 1) return 1.2;
    return 4.0;
  }

  double _opacity(int index) {
    if (_active < 0) return 0.5;
    final d = index - _active;
    if (d == 0) return 1.0;
    if (d == -1) return 0.5;
    if (d < -1) return 0.3;
    if (d == 1) return 0.6;
    return 0.3;
  }

  @override
  Widget build(BuildContext context) {
    final lines = _lines;
    return LayoutBuilder(
      builder: (context, c) {
        final pad = c.maxHeight * 0.25;
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(18, pad, 18, pad),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < lines.length; i++) _buildLine(i, lines[i]),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLine(int i, LyricLine line) {
    final isActive = i == _active;
    final blur = _blur(i);
    final op = _opacity(i);

    Widget w = AnimatedDefaultTextStyle(
      duration: const Duration(milliseconds: 180),
      style: TextStyle(
        fontSize: isActive ? 26 : 21,
        height: 1.32,
        fontWeight: isActive ? FontWeight.w800 : FontWeight.w500,
        color: Colors.white.withValues(alpha: op),
      ),
      textAlign: TextAlign.left,
      child: Text(
        line.text.isEmpty ? '♪' : line.text,
        softWrap: true,
        overflow: TextOverflow.visible,
      ),
    );

    if (blur > 0) {
      w = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: w,
      );
    }

    return GestureDetector(
      key: _keys[i],
      behavior: HitTestBehavior.opaque,
      onTap: () => unawaited(audioHandler.seek(line.start)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: w,
      ),
    );
  }
}