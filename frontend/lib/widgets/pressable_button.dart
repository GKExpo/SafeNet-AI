import 'package:flutter/material.dart';

import '../theme.dart';

enum ButtonVariant { primary, secondary }

class PressableButton extends StatefulWidget {
  const PressableButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final ButtonVariant variant;

  @override
  State<PressableButton> createState() => _PressableButtonState();
}

class _PressableButtonState extends State<PressableButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isPrimary = widget.variant == ButtonVariant.primary;
    final enabled = widget.onPressed != null;
    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 120),
        child: SizedBox(
          height: 56,
          child: ElevatedButton.icon(
            onPressed: widget.onPressed,
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: enabled
                  ? (isPrimary ? AppTheme.primary : Colors.white)
                  : AppTheme.primary.withOpacity(0.35),
              foregroundColor: isPrimary ? Colors.white : AppTheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: isPrimary
                    ? BorderSide.none
                    : BorderSide(color: AppTheme.primary.withOpacity(0.12)),
              ),
            ),
            icon: Icon(widget.icon),
            label: Text(
              widget.label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}

