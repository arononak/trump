import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

class TrumpSpeechOverlay extends StatefulWidget {
  const TrumpSpeechOverlay({
    super.key,
    required this.quote,
    required this.artAsset,
    required this.normalizedPosition,
    required this.visible,
    required this.onDismiss,
  });

  static const enterDuration = Duration(milliseconds: 420);
  static const exitDuration = Duration(milliseconds: 260);

  final String quote;
  final String artAsset;
  final Offset normalizedPosition;
  final bool visible;
  final VoidCallback onDismiss;

  @override
  State<TrumpSpeechOverlay> createState() => _TrumpSpeechOverlayState();
}

class _TrumpSpeechOverlayState extends State<TrumpSpeechOverlay> {
  static const _navy = Color(0xFF17243A);
  static const _orange = Color(0xFFFF9800);
  static const _cream = Color(0xFFFFFCF5);
  static const _muted = Color(0xFF596579);
  static const _darkSurface = Color(0xFF202938);
  static const _darkText = Color(0xFFF5F0E8);
  static const _darkMuted = Color(0xFFC2CBD8);
  bool _hasEntered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.visible) {
        setState(() => _hasEntered = true);
      }
    });
  }

  @override
  void didUpdateWidget(covariant TrumpSpeechOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visible != widget.visible) {
      _hasEntered = widget.visible;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = math.max(
              0.0,
              math.min(constraints.maxWidth - 24, 392.0),
            );
            final cardHeight = math.min(constraints.maxHeight, 180.0);
            final availableLeft = math.max(
              0.0,
              constraints.maxWidth - cardWidth,
            );
            final availableTop = math.max(
              0.0,
              constraints.maxHeight - cardHeight,
            );
            final shouldShow = widget.visible && _hasEntered;
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final cardColor = isDark ? _darkSurface : _cream;
            final textColor = isDark ? _darkText : _navy;
            final mutedColor = isDark ? _darkMuted : _muted;

            return Stack(
              children: [
                Positioned(
                  key: const ValueKey('trump-speech-card-position'),
                  left: availableLeft * widget.normalizedPosition.dx,
                  top: availableTop * widget.normalizedPosition.dy,
                  child: IgnorePointer(
                    ignoring: !widget.visible,
                    child: AnimatedSlide(
                      offset: shouldShow ? Offset.zero : const Offset(0, 0.07),
                      duration: shouldShow
                          ? TrumpSpeechOverlay.enterDuration
                          : TrumpSpeechOverlay.exitDuration,
                      curve: Curves.easeOutCubic,
                      child: AnimatedScale(
                        scale: shouldShow ? 1 : 0.94,
                        duration: shouldShow
                            ? TrumpSpeechOverlay.enterDuration
                            : TrumpSpeechOverlay.exitDuration,
                        curve: Curves.easeOutBack,
                        child: AnimatedOpacity(
                          opacity: shouldShow ? 1 : 0,
                          duration: shouldShow
                              ? TrumpSpeechOverlay.enterDuration
                              : TrumpSpeechOverlay.exitDuration,
                          curve: Curves.easeOut,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: cardWidth,
                              maxHeight: cardHeight,
                            ),
                            child: SizedBox(
                              width: cardWidth,
                              child: DecoratedBox(
                                key: const ValueKey('trump-tip-surface'),
                                decoration: BoxDecoration(
                                  color: cardColor,
                                  borderRadius: BorderRadius.circular(26),
                                  border: Border.all(
                                    color: _orange.withAlpha(179),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _navy.withAlpha(61),
                                      blurRadius: 32,
                                      offset: const Offset(0, 16),
                                    ),
                                    BoxShadow(
                                      color: _orange.withAlpha(46),
                                      blurRadius: 28,
                                      spreadRadius: -4,
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      _Portrait(
                                        asset: widget.artAsset,
                                        navy: _navy,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: _SpeechCard(
                                          quote: widget.quote,
                                          onDismiss: widget.onDismiss,
                                          textColor: textColor,
                                          orange: _orange,
                                          muted: mutedColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Portrait extends StatelessWidget {
  const _Portrait({required this.asset, required this.navy});

  final String asset;
  final Color navy;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      height: 96,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: navy.withAlpha(46),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: Image.asset(
          asset,
          package: 'trump',
          fit: BoxFit.cover,
          filterQuality: FilterQuality.none,
          semanticLabel: 'Random Trump pixel art',
        ),
      ),
    );
  }
}

class _SpeechCard extends StatelessWidget {
  const _SpeechCard({
    required this.quote,
    required this.onDismiss,
    required this.textColor,
    required this.orange,
    required this.muted,
  });

  final String quote;
  final VoidCallback onDismiss;
  final Color textColor;
  final Color orange;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: orange,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: orange.withAlpha(115),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                'TRUMP SAYS',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: muted,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            SizedBox(
              width: 32,
              height: 32,
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: 'Dismiss quote',
                onPressed: onDismiss,
                style: IconButton.styleFrom(
                  foregroundColor: muted,
                  backgroundColor: textColor.withAlpha(15),
                ),
                icon: const Icon(Icons.close_rounded, size: 17),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        _TypingQuote(quote: quote, color: textColor),
      ],
    );
  }
}

class _TypingQuote extends StatefulWidget {
  const _TypingQuote({required this.quote, required this.color});

  final String quote;
  final Color color;

  @override
  State<_TypingQuote> createState() => _TypingQuoteState();
}

class _TypingQuoteState extends State<_TypingQuote> {
  static const _typingSpeed = Duration(milliseconds: 24);

  late final List<int> _characters;
  Timer? _typingTimer;
  int _visibleCharacters = 0;

  @override
  void initState() {
    super.initState();
    _characters = widget.quote.runes.toList();
    _typingTimer = Timer.periodic(_typingSpeed, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _visibleCharacters++);
      if (_visibleCharacters >= _characters.length) {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      String.fromCharCodes(_characters.take(_visibleCharacters)),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: widget.color,
        fontWeight: FontWeight.w600,
        height: 1.25,
      ),
    );
  }
}
