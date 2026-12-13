import 'dart:async';

import 'package:flutter/material.dart';

import '../models/app_settings.dart';
import '../models/debug.dart';

class PlayerSection extends StatefulWidget {
  final int playerIndex;
  final int lifeTotal;
  final Color playerColor;
  final int quarterTurns;
  final bool allowDragging;
  final Duration dragDelay;

  final Function(int) onLifeChange;
  final Function(int) onDamage;

  const PlayerSection({
    super.key,
    required this.playerIndex,
    required this.lifeTotal,
    required this.playerColor,
    required this.onLifeChange,
    required this.onDamage,
    required this.quarterTurns,
    this.allowDragging = true,
    this.dragDelay = AppSettings.defaultDragDelay,
  });

  @override
  State<PlayerSection> createState() => _PlayerSectionState();
}

class _PlayerSectionState extends State<PlayerSection> {
  int _lifeChangeDelta = 0;
  bool _showLifeChange = false;

  Timer? _inactivityTimer;

  static const Duration _inactivityDuration = Duration(seconds: 2);

  void _changeLife(int amount) {
    setState(() {
      _lifeChangeDelta += amount;
      _showLifeChange = true;
    });

    // Reset the inactivity timer on every press.
    _inactivityTimer?.cancel();

    _inactivityTimer = Timer(_inactivityDuration, () {
      if (!mounted) return;

      setState(() {
        _showLifeChange = false;
        _lifeChangeDelta = 0;
      });
    });

    // Update the actual life total.
    widget.onLifeChange(amount);
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    super.dispose();
  }

  // Builds the visual ticker shared by both modes.
  Widget _buildTicker() {
    return SizedBox.expand(
      child: Container(
        color: widget.playerColor,
        child: Stack(
          children: [
            // Player name in the corner.
            Positioned(
              bottom: 12,
              left: (widget.playerIndex == 0 || widget.playerIndex == 2)
                  ? 12
                  : (widget.playerIndex == 4 ? 0 : null),
              right: (widget.playerIndex == 1 || widget.playerIndex == 3)
                  ? 12
                  : (widget.playerIndex == 4 ? 0 : null),
              child: Text(
                'Player ${widget.playerIndex + 1}',
                style: const TextStyle(color: Colors.black, fontSize: 18),
              ),
            ),

            // Centered life total, controls, and temporary indicator.
            Center(
              child: Transform.translate(
                offset: const Offset(0, 13),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => _changeLife(-1),
                          icon: const Icon(Icons.remove),
                          color: Colors.black,
                          iconSize: 32,
                        ),
                        Text(
                          '${widget.lifeTotal}',
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => _changeLife(1),
                          icon: const Icon(Icons.add),
                          color: Colors.black,
                          iconSize: 32,
                        ),
                      ],
                    ),

                    // Only visible while a recent life change exists.
                    // Reserved space prevents the life total from shifting.
                    SizedBox(
                      height: 26,
                      child: Visibility(
                        visible: _showLifeChange,
                        maintainSize: true,
                        maintainAnimation: true,
                        maintainState: true,
                        child: Text(
                          _lifeChangeDelta > 0
                              ? '+$_lifeChangeDelta'
                              : '$_lifeChangeDelta',
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: RotatedBox(
        quarterTurns: widget.quarterTurns,
        child: widget.allowDragging
            ? DragTarget<int>(
                onWillAcceptWithDetails: (details) {
                  return details.data != widget.playerIndex;
                },
                onAcceptWithDetails: (details) {
                  widget.onDamage(details.data);
                },
                builder: (context, candidateData, rejectedData) {
                  final feedback = FractionalTranslation(
                    translation: const Offset(-0.5, -0.5),
                    child: Material(
                      color: Colors.transparent,
                      child: Container(
                        width: 150,
                        height: 150,
                        color: widget.playerColor,
                        child: Center(
                          child: Text(
                            'Player ${widget.playerIndex + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );

                  final childWhenDragging = Container(
                    color: widget.playerColor.withValues(alpha: 0.4),
                    child: const Center(
                      child: Text(
                        'Attacking...',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  );

                  if (widget.dragDelay == Duration.zero) {
                    return Draggable<int>(
                      data: widget.playerIndex,
                      maxSimultaneousDrags: 1,
                      dragAnchorStrategy: pointerDragAnchorStrategy,
                      feedback: feedback,
                      childWhenDragging: childWhenDragging,
                      child: _buildTicker(),
                    );
                  }

                  return LongPressDraggable<int>(
                    key: ValueKey(widget.dragDelay),
                    data: widget.playerIndex,
                    delay: widget.dragDelay,
                    maxSimultaneousDrags: 1,
                    dragAnchorStrategy: pointerDragAnchorStrategy,
                    feedback: feedback,
                    childWhenDragging: childWhenDragging,
                    child: _buildTicker(),
                  );
                },
              )
            : _buildTicker(),
      ),
    );
  }
}
