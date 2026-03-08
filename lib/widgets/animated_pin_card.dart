import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/pin_model.dart';
import '../services/saved_pins_service.dart';
import '../services/liked_pins_service.dart';
import 'glass_morphism.dart';

/// A Pinterest-style masonry card with save, like, hover, and shine effects.
class AnimatedPinCard extends StatefulWidget {
  final PinModel pin;
  final int index;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onSave;
  final ValueChanged<bool>? onLike;

  const AnimatedPinCard({
    super.key,
    required this.pin,
    required this.index,
    this.onTap,
    this.onSave,
    this.onLike,
  });

  @override
  State<AnimatedPinCard> createState() => _AnimatedPinCardState();
}

class _AnimatedPinCardState extends State<AnimatedPinCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _hover = false;
  bool _saved = false;
  bool _liked = false;
  double _shine = -1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    Future.delayed(
      Duration(milliseconds: 200 + widget.index * 80),
          () { if (mounted) _controller.forward(); },
    );
    _checkIfSaved();
    _checkIfLiked();
    SavedPinsService.changeNotifier.addListener(_checkIfSaved);
    LikedPinsService.changeNotifier.addListener(_checkIfLiked);
  }

  @override
  void didUpdateWidget(covariant AnimatedPinCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pin.imageUrl != widget.pin.imageUrl) {
      _checkIfSaved();
      _checkIfLiked();
    }
  }

  Future<void> _checkIfSaved() async {
    final isSaved = await SavedPinsService.isSaved(widget.pin.imageUrl);
    if (mounted && _saved != isSaved) {
      setState(() => _saved = isSaved);
    }
  }

  Future<void> _checkIfLiked() async {
    final isLiked = await LikedPinsService.isLiked(widget.pin.imageUrl);
    if (mounted && _liked != isLiked) {
      setState(() => _liked = isLiked);
    }
  }

  @override
  void dispose() {
    SavedPinsService.changeNotifier.removeListener(_checkIfSaved);
    LikedPinsService.changeNotifier.removeListener(_checkIfLiked);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _toggleSave() async {
    if (_saved) {
      await SavedPinsService.removePin(widget.pin);
    } else {
      await SavedPinsService.savePin(widget.pin);
    }

    if (mounted) {
      widget.onSave?.call(_saved);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_saved ? 'Saved!' : 'Removed from board'),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
          width: 200,
        ),
      );
    }
  }

  Future<void> _toggleLike() async {
    final newState = await LikedPinsService.toggle(widget.pin.imageUrl);
    if (mounted) {
      setState(() => _liked = newState);
      widget.onLike?.call(newState);
    }
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 8, bottom: 20),
              child: Text(
                'Options',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
            ),
            _buildOptionItem(
              icon: Icons.auto_awesome_mosaic_rounded,
              title: 'Add to collage',
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Added to collage')),
                );
              },
            ),
            const SizedBox(height: 12),
            _buildOptionItem(
              icon: Icons.search_rounded,
              title: 'See more like this',
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 24, color: Colors.black87),
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool compact      = screenWidth > 1100;
    final double titleSize  = compact ? 12.0 : 14.5;
    final double metaSize   = compact ? 10.5 : 12.5;
    final double savesSize  = compact ? 10.0 : 12.0;
    final double avatarRadius = compact ? 10.0 : 13.0;
    final double iconSize   = compact ? 13.0 : 15.0;
    final double cardRadius = compact ? 16.0 : 24.0;
    final double bookmarkSize = compact ? 18.0 : 22.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit:  (_) => setState(() => _hover = false),
      child: FadeTransition(
        opacity: _controller,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.2),
            end: Offset.zero,
          ).animate(CurvedAnimation(
              parent: _controller, curve: Curves.easeOutQuint)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            transform: Matrix4.identity()..scale(_hover ? 1.02 : 1.0),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(cardRadius),
              child: InkWell(
                onTap: widget.onTap,
                onLongPress: () => _showMoreOptions(context),
                onTapDown: (_) => setState(() => _shine = 2),
                borderRadius: BorderRadius.circular(cardRadius),
                child: Stack(children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(children: [
                        Hero(
                          tag: widget.pin.imageUrl,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(cardRadius),
                            child: AspectRatio(
                              aspectRatio: widget.pin.aspectRatio,
                              child: Image.network(
                                widget.pin.imageUrl,
                                fit: BoxFit.cover,
                                loadingBuilder: (_, child, progress) =>
                                progress == null
                                    ? child
                                    : Container(color: AppColors.surfaceVariant),
                              ),
                            ),
                          ),
                        ),
                        // ── Bookmark ──
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.55),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white24, width: 1),
                            ),
                            padding: const EdgeInsets.all(6),
                            child: GestureDetector(
                              onTap: _toggleSave,
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                child: Icon(
                                  _saved
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  key: ValueKey(_saved),
                                  size: bookmarkSize,
                                  color: _saved ? AppColors.accent : Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // ── More ──
                        Positioned(
                          bottom: 10,
                          right: 10,
                          child: GestureDetector(
                            onTap: () => _showMoreOptions(context),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.55),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white24, width: 1),
                              ),
                              child: const Icon(Icons.more_horiz_rounded,
                                  size: 20, color: Colors.white),
                            ),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 8),
                      Text(
                        widget.pin.title,
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: titleSize,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(children: [
                        CircleAvatar(
                          radius: avatarRadius,
                          backgroundImage: const NetworkImage(
                              'https://picsum.photos/80/80?random=80'),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'user_${widget.pin.title.length % 1000}',
                            style: TextStyle(
                                fontSize: metaSize,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GestureDetector(
                          onTap: _toggleLike,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            transform: Matrix4.identity()
                              ..scale(_liked ? 1.25 : 1.0),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: Icon(
                                _liked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                key: ValueKey(_liked),
                                size: iconSize,
                                color: _liked ? AppColors.accent : Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 3),
                        Text(widget.pin.saves,
                            style: TextStyle(
                                fontSize: savesSize,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87)),
                      ]),
                      const SizedBox(height: 14),
                    ],
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}