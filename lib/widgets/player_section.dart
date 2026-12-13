import 'dart:async';

import 'package:flutter/material.dart';

import '../models/app_settings.dart';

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

    _inactivityTimer?.cancel();

    _inactivityTimer = Timer(_inactivityDuration, () {
      if (!mounted) return;

      setState(() {
        _showLifeChange = false;
        _lifeChangeDelta = 0;
      });
    });

    widget.onLifeChange(amount);
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    super.dispose();
  }

  Widget _buildTicker() {
    return SizedBox.expand(
      child: Container(
        color: widget.playerColor,
        child: Stack(
          children: [
            // Invisible left and right touch zones
            Row(
              children: [
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      splashColor: Colors.black.withValues(alpha: 0.15),
                      highlightColor: Colors.black.withValues(alpha: 0.08),
                      onTap: () => _changeLife(-1),
                    ),
                  ),
                ),
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      splashColor: Colors.black.withValues(alpha: 0.15),
                      highlightColor: Colors.black.withValues(alpha: 0.08),
                      onTap: () => _changeLife(1),
                    ),
                  ),
                ),
              ],
            ),

            // Player name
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

            // Life total and controls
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

                    // Temporary life-change indicator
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
