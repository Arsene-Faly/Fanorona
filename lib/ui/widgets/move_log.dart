// lib/ui/widgets/move_log.dart

import 'package:flutter/material.dart';
import '../../theme/fanorona_theme.dart';

class MoveLog extends StatefulWidget {
  final List<String> moves;

  const MoveLog({super.key, required this.moves});

  @override
  State<MoveLog> createState() => _MoveLogState();
}

class _MoveLogState extends State<MoveLog> {
  final ScrollController _controller = ScrollController();

  @override
  void didUpdateWidget(MoveLog old) {
    super.didUpdateWidget(old);
    if (widget.moves.length != old.moves.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_controller.hasClients) {
          _controller.animateTo(
            _controller.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: FanoronaColors.panelBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: FanoronaColors.borderColor),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('HISTORIQUE', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 4),
          Expanded(
            child: widget.moves.isEmpty
                ? Center(
                    child: Text(
                      'Aucun coup joué',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  )
                : ListView.builder(
                    controller: _controller,
                    itemCount: widget.moves.length,
                    itemBuilder: (ctx, i) {
                      final isLast = i == widget.moves.length - 1;
                      final isWhite = i % 2 == 0;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1),
                        child: Row(
                          children: [
                            Text(
                              '${i + 1}.',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: FanoronaColors.textDim,
                                fontSize: 8,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isWhite
                                    ? const Color(0xFFF5F0E8)
                                    : const Color(0xFF2A1F14),
                                border: Border.all(
                                  color: isWhite
                                      ? const Color(0xFFBDB5A8)
                                      : const Color(0xFF4A3020),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                widget.moves[i],
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: isLast
                                      ? FanoronaColors.textPrimary
                                      : FanoronaColors.textMuted,
                                  fontSize: 9,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}