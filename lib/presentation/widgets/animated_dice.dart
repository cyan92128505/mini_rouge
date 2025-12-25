import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/state/dice_result.dart';
import '../providers/settings_providers.dart';
import '../theme/app_theme.dart';

/// Animated dice widget with roll animation
class AnimatedDice extends ConsumerStatefulWidget {
  final DiceResult? result;
  final bool isRolling;
  final VoidCallback? onTap;
  final double size;

  const AnimatedDice({
    super.key,
    this.result,
    this.isRolling = false,
    this.onTap,
    this.size = 56,
  });

  @override
  ConsumerState<AnimatedDice> createState() => _AnimatedDiceState();
}

class _AnimatedDiceState extends ConsumerState<AnimatedDice>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;
  final Random _random = Random();
  int _displayValue = 1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 2 * pi,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    ));

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 0.9), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.9, end: 1.0), weight: 40),
    ]).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _controller.addListener(_onAnimationTick);
  }

  void _onAnimationTick() {
    if (_controller.isAnimating && _controller.value < 0.8) {
      setState(() {
        _displayValue = _random.nextInt(6) + 1;
      });
    }
  }

  @override
  void didUpdateWidget(AnimatedDice oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isRolling && !oldWidget.isRolling) {
      _startRollAnimation();
    } else if (widget.result != null && oldWidget.result != widget.result) {
      _showResult();
    }
  }

  void _startRollAnimation() {
    final multiplier = ref.read(animationDurationMultiplierProvider);
    if (multiplier == 0) {
      // Skip animation
      if (widget.result != null) {
        setState(() {
          _displayValue = widget.result!.faceValue;
        });
      }
      return;
    }

    _controller.duration = Duration(
      milliseconds: (600 * multiplier).round(),
    );
    _controller.forward(from: 0);
  }

  void _showResult() {
    if (widget.result != null) {
      setState(() {
        _displayValue = widget.result!.faceValue;
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onAnimationTick);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final displayValue = result?.faceValue ?? _displayValue;

    Color dieColor;
    Color textColor;

    if (result != null) {
      if (result.isMiss) {
        dieColor = AppTheme.dangerColor;
        textColor = Colors.white;
      } else if (result.isCritical) {
        dieColor = AppTheme.currencyColor;
        textColor = Colors.black;
      } else if (result.isSuccess) {
        dieColor = AppTheme.successColor;
        textColor = Colors.white;
      } else {
        dieColor = AppTheme.cardDark;
        textColor = AppTheme.textPrimary;
      }
    } else {
      dieColor = AppTheme.cardDark;
      textColor = AppTheme.textPrimary;
    }

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.scale(
            scale: _controller.isAnimating ? _scaleAnimation.value : 1.0,
            child: Transform.rotate(
              angle: _controller.isAnimating ? _rotationAnimation.value : 0,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  color: dieColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: result?.wasRerolled == true
                        ? AppTheme.textSecondary
                        : (widget.onTap != null
                            ? AppTheme.secondaryColor
                            : Colors.transparent),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: dieColor.withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    result?.isMiss == true ? 'X' : displayValue.toString(),
                    style: TextStyle(
                      color: textColor,
                      fontSize: widget.size * 0.4,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Dice tray with animated dice rolling
class AnimatedDiceTray extends ConsumerStatefulWidget {
  final List<DiceResult>? results;
  final bool isRolling;
  final void Function(int index)? onDieTap;

  const AnimatedDiceTray({
    super.key,
    this.results,
    this.isRolling = false,
    this.onDieTap,
  });

  @override
  ConsumerState<AnimatedDiceTray> createState() => _AnimatedDiceTrayState();
}

class _AnimatedDiceTrayState extends ConsumerState<AnimatedDiceTray>
    with SingleTickerProviderStateMixin {
  late AnimationController _staggerController;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(AnimatedDiceTray oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRolling && !oldWidget.isRolling) {
      _staggerController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = widget.results;
    final count = results?.length ?? 0;

    if (count == 0 && !widget.isRolling) {
      return const SizedBox(
        height: 80,
        child: Center(
          child: Text(
            'Tap ROLL to attack!',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: List.generate(
        count > 0 ? count : 1,
        (index) {
          final delay = index * 0.1;
          return AnimatedBuilder(
            animation: _staggerController,
            builder: (context, child) {
              final progress = (_staggerController.value - delay).clamp(0.0, 1.0);
              return Opacity(
                opacity: widget.isRolling ? progress : 1.0,
                child: AnimatedDice(
                  result: results != null && index < results.length
                      ? results[index]
                      : null,
                  isRolling: widget.isRolling && progress > 0,
                  onTap: widget.onDieTap != null &&
                          results != null &&
                          index < results.length &&
                          !results[index].wasRerolled
                      ? () => widget.onDieTap!(index)
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
