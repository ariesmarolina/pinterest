import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// A horizontally scrollable category chip with entrance animation
/// and hover / selection effects.
class AnimatedCategoryChip extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final int index;
  final ValueChanged<bool>? onSelected;

  const AnimatedCategoryChip({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.index,
    this.onSelected,
  });

  @override
  State<AnimatedCategoryChip> createState() => _AnimatedCategoryChipState();
}

class _AnimatedCategoryChipState extends State<AnimatedCategoryChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hover = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    Future.delayed(
      Duration(milliseconds: 100 + widget.index * 50),
          () {
        if (mounted) _controller.forward();
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;

    // Design Tokens
    final bool isSelected = widget.selected;
    final bool isHovered = _hover;
    
    // Background logic: Solid orange when selected, subtle tint when hovering
    final Color bgColor = isSelected 
        ? AppColors.accent 
        : (isHovered ? AppColors.accent.withOpacity(0.12) : Colors.white);
        
    final Color contentColor = isSelected 
        ? Colors.white 
        : (isHovered ? AppColors.accent : Colors.black87);
        
    final Color borderColor = isSelected 
        ? AppColors.accent 
        : (isHovered ? AppColors.accent.withOpacity(0.4) : Colors.black12);

    // Responsive sizing - Optimized to be smaller but still premium
    final double horizontalPadding = isMobile ? 12.0 : 16.0;
    final double verticalPadding = isMobile ? 7.0 : 9.0;
    final double fontSize = isMobile ? 12.5 : 14.0;
    final double iconSize = isMobile ? 15.0 : 17.0;
    final double borderRadius = isMobile ? 22.0 : 24.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) => Transform.scale(
          scale: _controller.value * (isHovered ? 1.03 : 1.0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: borderColor, width: 1.5),
              boxShadow: isSelected ? [
                BoxShadow(
                  color: AppColors.accent.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                )
              ] : [],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => widget.onSelected?.call(!widget.selected),
                borderRadius: BorderRadius.circular(borderRadius),
                splashColor: AppColors.accent.withOpacity(0.2),
                highlightColor: Colors.transparent,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: verticalPadding,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(widget.icon, size: iconSize, color: contentColor),
                      const SizedBox(width: 8),
                      Text(
                        widget.label,
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight: FontWeight.w700,
                          color: contentColor,
                          letterSpacing: 0.1,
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
    );
  }
}
