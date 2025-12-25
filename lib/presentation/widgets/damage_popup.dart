import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Animated damage number popup
class DamagePopup extends StatefulWidget {
  final int damage;
  final bool isHeal;
  final bool isCritical;
  final VoidCallback? onComplete;

  const DamagePopup({
    super.key,
    required this.damage,
    this.isHeal = false,
    this.isCritical = false,
    this.onComplete,
  });

  @override
  State<DamagePopup> createState() => _DamagePopupState();
}

class _DamagePopupState extends State<DamagePopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.5), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.5, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 60),
    ]).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.6, 1.0),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -1.5),
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _controller.forward().then((_) {
      widget.onComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isHeal
        ? AppTheme.successColor
        : (widget.isCritical ? AppTheme.currencyColor : AppTheme.dangerColor);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return SlideTransition(
          position: _slideAnimation,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.5),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Text(
                  widget.isHeal ? '+${widget.damage}' : '-${widget.damage}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: widget.isCritical ? 28 : 24,
                    fontWeight: FontWeight.bold,
                    shadows: const [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 4,
                        offset: Offset(1, 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Overlay manager for showing damage popups
class DamagePopupOverlay extends StatefulWidget {
  final Widget child;

  const DamagePopupOverlay({
    super.key,
    required this.child,
  });

  static DamagePopupOverlayState? of(BuildContext context) {
    return context.findAncestorStateOfType<DamagePopupOverlayState>();
  }

  @override
  State<DamagePopupOverlay> createState() => DamagePopupOverlayState();
}

class DamagePopupOverlayState extends State<DamagePopupOverlay> {
  final List<_PopupEntry> _popups = [];
  int _idCounter = 0;

  void showDamage({
    required int damage,
    required Offset position,
    bool isHeal = false,
    bool isCritical = false,
  }) {
    final id = _idCounter++;
    setState(() {
      _popups.add(_PopupEntry(
        id: id,
        damage: damage,
        position: position,
        isHeal: isHeal,
        isCritical: isCritical,
      ));
    });
  }

  void _removePopup(int id) {
    setState(() {
      _popups.removeWhere((p) => p.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        ..._popups.map((popup) {
          return Positioned(
            left: popup.position.dx - 30,
            top: popup.position.dy - 20,
            child: DamagePopup(
              key: ValueKey(popup.id),
              damage: popup.damage,
              isHeal: popup.isHeal,
              isCritical: popup.isCritical,
              onComplete: () => _removePopup(popup.id),
            ),
          );
        }),
      ],
    );
  }
}

class _PopupEntry {
  final int id;
  final int damage;
  final Offset position;
  final bool isHeal;
  final bool isCritical;

  _PopupEntry({
    required this.id,
    required this.damage,
    required this.position,
    this.isHeal = false,
    this.isCritical = false,
  });
}
