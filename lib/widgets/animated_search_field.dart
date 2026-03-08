import 'package:flutter/material.dart';

/// Search bar with:
/// - Clear (✕) button that appears instantly when the field has text,
///   and deletes everything in one tap.
class AnimatedSearchField extends StatefulWidget {
  final ValueChanged<String>? onSearch;

  const AnimatedSearchField({super.key, this.onSearch});

  @override
  State<AnimatedSearchField> createState() => _AnimatedSearchFieldState();
}

class _AnimatedSearchFieldState extends State<AnimatedSearchField>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  late final AnimationController _clearAnim;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
    _clearAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _controller.addListener(() {
      final hasText = _controller.text.isNotEmpty;
      if (hasText != _hasText) {
        setState(() => _hasText = hasText);
        hasText ? _clearAnim.forward() : _clearAnim.reverse();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _clearAnim.dispose();
    super.dispose();
  }

  void _clearText() {
    _controller.clear();
    widget.onSearch?.call('');
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    focusNode: _focusNode,
    onChanged: widget.onSearch,
    style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
    decoration: InputDecoration(
      hintText: 'Search...',
      hintStyle: const TextStyle(
        color: Colors.black45,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),

      // ── Search icon ─────────────────────────────────────────────
      prefixIcon: const Icon(
        Icons.search_rounded,
        color: Colors.black87,
        size: 22,
      ),

      // ── Clear button ──────────────────────────────────
      suffixIcon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Clear button — fades + slides in when field has text
          FadeTransition(
            opacity: _clearAnim,
            child: ScaleTransition(
              scale: _clearAnim,
              child: _hasText
                  ? GestureDetector(
                onTap: _clearText,
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: Colors.black87,
                  ),
                ),
              )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),

      border: InputBorder.none,
      contentPadding:
      const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
    ),
  );
}