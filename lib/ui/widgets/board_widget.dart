// lib/ui/widgets/board_widget.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../game/game_state.dart';
import '../painters/board_painter.dart';
import '../../models/position.dart';

class BoardWidget extends StatefulWidget {
  const BoardWidget({super.key});

  @override
  State<BoardWidget> createState() => _BoardWidgetState();
}

class _BoardWidgetState extends State<BoardWidget> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  Size? _lastSize;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim = CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _handleTap(Offset localPos, GameState state) {
    if (_lastSize == null) return;
    final tester = BoardHitTester(_lastSize!);
    final pos = tester.hitTest(localPos);
    if (pos != null) {
      state.handleTap(pos);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();

    return LayoutBuilder(
      builder: (context, constraints) {
        return AspectRatio(
          aspectRatio: 9 / 5.4,
          child: GestureDetector(
            onTapDown: (details) => _handleTap(details.localPosition, state),
            child: AnimatedBuilder(
              animation: _pulseAnim,
              builder: (context, _) {
                return CustomPaint(
                  painter: BoardPainter(
                    state: state,
                    animProgress: _pulseAnim.value,
                  ),
                  child: LayoutBuilder(
                    builder: (ctx, c) {
                      _lastSize = Size(c.maxWidth, c.maxHeight);
                      return const SizedBox.expand();
                    },
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}