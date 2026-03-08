import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../constants/app_colors.dart';
import '../models/pin_model.dart';
import '../widgets/animated_pin_card.dart';
import '../services/saved_pins_service.dart';
import '../services/liked_pins_service.dart';

// ── Comment model ─────────────────────────────────────────────────────────────

class _Comment {
  final String id;
  final String username;
  final String avatarUrl;
  final String text;
  final DateTime time;

  _Comment({
    this.id = '',
    required this.username,
    required this.avatarUrl,
    required this.text,
    required this.time,
  });
}

// ── Firestore comment helpers ─────────────────────────────────────────────────

String _encodeKey(String url) =>
    Uri.encodeComponent(url).replaceAll('.', '%2E');

CollectionReference? _commentsRef(String imageUrl) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return null;
  return FirebaseFirestore.instance
      .collection('pins')
      .doc(_encodeKey(imageUrl))
      .collection('comments');
}

Future<List<_Comment>> _loadComments(String imageUrl) async {
  final ref = _commentsRef(imageUrl);
  if (ref == null) return [];

  // Fetch current user's latest displayName and avatarUrl from Firestore
  final currentUid = FirebaseAuth.instance.currentUser?.uid;
  Map<String, dynamic>? myData;
  if (currentUid != null) {
    final myDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUid)
        .get();
    myData = myDoc.data();
  }

  final snap = await ref.orderBy('time').get();
  return snap.docs.map((doc) {
    final d = doc.data() as Map<String, dynamic>;
    final isMyComment = d['uid'] == currentUid;

    // If this comment belongs to current user, use their latest profile data
    final username = isMyComment
        ? (myData?['displayName'] ?? myData?['username'] ?? d['username'] ?? '')
        : (d['username'] ?? '');
    final avatarUrl = isMyComment
        ? (myData?['avatarUrl'] ?? d['avatarUrl'] ?? '')
        : (d['avatarUrl'] ?? '');

    return _Comment(
      id: doc.id,
      username: username,
      avatarUrl: avatarUrl,
      text: d['text'] ?? '',
      time: (d['time'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }).toList();
}

Future<_Comment> _addCommentToFirestore(String imageUrl, String text, String avatarUrl) async {
  final ref = _commentsRef(imageUrl);
  final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
  final userData = (await FirebaseFirestore.instance.collection('users').doc(uid).get()).data();
  final username = userData?['displayName'] ?? userData?['username'] ?? 'you';

  final doc = await ref!.add({
    'username': username,
    'avatarUrl': avatarUrl,
    'text': text,
    'time': FieldValue.serverTimestamp(),
    'uid': uid,
  });

  return _Comment(
    id: doc.id,
    username: username,
    avatarUrl: avatarUrl,
    text: text,
    time: DateTime.now(),
  );
}

// ── PinDetailScreen ───────────────────────────────────────────────────────────

class PinDetailScreen extends StatefulWidget {
  final PinModel pin;
  final String? currentUserAvatar;

  const PinDetailScreen({super.key, required this.pin, this.currentUserAvatar});

  @override
  State<PinDetailScreen> createState() => _PinDetailScreenState();
}

class _PinDetailScreenState extends State<PinDetailScreen> {
  bool _isSaved = false;
  bool _isLiked = false;
  List<_Comment> _comments = [];
  bool _commentsLoaded = false;
  String _currentUserAvatar = '';
  String _currentUserName = '';

  @override
  void initState() {
    super.initState();
    _checkIfSaved();
    _checkIfLiked();
    SavedPinsService.changeNotifier.addListener(_checkIfSaved);
    LikedPinsService.changeNotifier.addListener(_checkIfLiked);
    _fetchComments();
    _loadCurrentUserAvatar();
  }

  @override
  void dispose() {
    SavedPinsService.changeNotifier.removeListener(_checkIfSaved);
    LikedPinsService.changeNotifier.removeListener(_checkIfLiked);
    super.dispose();
  }

  Future<void> _fetchComments() async {
    final loaded = await _loadComments(widget.pin.imageUrl);
    if (mounted) {
      setState(() {
        _comments = loaded;
        _commentsLoaded = true;
      });
    }
  }

  Future<void> _loadCurrentUserAvatar() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = doc.data();
    final url = data?['avatarUrl'] ?? '';
    final name = data?['displayName'] ?? data?['username'] ?? 'you';
    if (mounted) setState(() {
      _currentUserAvatar = url;
      _currentUserName = name;
    });
  }

  Future<void> _checkIfSaved() async {
    final saved = await SavedPinsService.isSaved(widget.pin.imageUrl);
    if (mounted) setState(() => _isSaved = saved);
  }

  Future<void> _checkIfLiked() async {
    final liked = await LikedPinsService.isLiked(widget.pin.imageUrl);
    if (mounted && _isLiked != liked) setState(() => _isLiked = liked);
  }

  Future<void> _toggleSave() async {
    final wasSaved = _isSaved;
    if (wasSaved) {
      await SavedPinsService.removePin(widget.pin);
    } else {
      await SavedPinsService.savePin(widget.pin);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(!wasSaved ? 'Saved to board!' : 'Removed from board'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  /// Single source of truth for adding a comment.
  /// Saves to Firestore and updates parent state — sheet does NOT add separately.
  Future<void> _addComment(String text) async {
    final comment = await _addCommentToFirestore(
      widget.pin.imageUrl,
      text,
      _currentUserAvatar.isNotEmpty ? _currentUserAvatar : 'https://picsum.photos/50/50?random=400',
    );
    if (mounted) setState(() => _comments = [..._comments, comment]);
  }

  void _showComments(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _CommentsSheet(
        initialComments: List.from(_comments),
        onCommentAdded: _addComment,
        currentUserAvatar: _currentUserAvatar,
        currentUserName: _currentUserName,
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final recommendedPins = PinModel.samplePins
        .where((p) => p.imageUrl != widget.pin.imageUrl)
        .toList()
      ..shuffle();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // ── Pin card ─────────────────────────────────────────────
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Action row
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              // Like
                              IconButton(
                                onPressed: () async {
                                  final newState = await LikedPinsService.toggle(widget.pin.imageUrl);
                                  if (mounted) setState(() => _isLiked = newState);
                                },
                                icon: Icon(
                                  _isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                  color: _isLiked ? Colors.red : Colors.black,
                                  size: 24,
                                ),
                              ),
                              // Comment with badge
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  IconButton(
                                    onPressed: () => _showComments(context),
                                    icon: const Icon(Icons.chat_bubble_outline_rounded,
                                        size: 22, color: Colors.black),
                                  ),
                                  if (_commentsLoaded && _comments.isNotEmpty)
                                    Positioned(
                                      top: 6,
                                      right: 6,
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: const BoxDecoration(
                                          color: AppColors.accent,
                                          shape: BoxShape.circle,
                                        ),
                                        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                                        child: Text(
                                          '${_comments.length}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              // Share
                              IconButton(
                                onPressed: () {},
                                icon: const Icon(Icons.ios_share_rounded, size: 22, color: Colors.black),
                              ),

                              const Spacer(),
                              // Save
                              GestureDetector(
                                onTap: _toggleSave,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: _isSaved ? Colors.black : Colors.red,
                                    borderRadius: BorderRadius.circular(28),
                                  ),
                                  child: Text(
                                    _isSaved ? 'Saved' : 'Save',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Image
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Center(
                            child: Hero(
                              tag: widget.pin.imageUrl,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight: MediaQuery.of(context).size.height * 0.55,
                                  ),
                                  child: Image.network(
                                    widget.pin.imageUrl,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Author + title + comment preview
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const CircleAvatar(
                                    radius: 14,
                                    backgroundImage: NetworkImage('https://picsum.photos/50/50?random=44'),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Collage created by visual_kel',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.black.withOpacity(0.7),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                widget.pin.title,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 16),
                              GestureDetector(
                                onTap: () => _showComments(context),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5F5F5),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.chat_bubble_outline_rounded,
                                          size: 18, color: Colors.black54),
                                      const SizedBox(width: 10),
                                      Text(
                                        !_commentsLoaded
                                            ? 'Loading comments...'
                                            : _comments.isEmpty
                                            ? 'Add a comment...'
                                            : '${_comments.length} comment${_comments.length == 1 ? '' : 's'} — tap to view',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.black54,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── More like this ────────────────────────────────────────
            const SizedBox(height: 24),
            const Text(
              'More like this',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: MasonryGridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                itemCount: recommendedPins.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) => AnimatedPinCard(
                  pin: recommendedPins[index],
                  index: index,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PinDetailScreen(pin: recommendedPins[index]),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

// ── Comments Bottom Sheet ─────────────────────────────────────────────────────

class _CommentsSheet extends StatefulWidget {
  final List<_Comment> initialComments;
  final Future<void> Function(String text) onCommentAdded;
  final String? currentUserAvatar;
  final String? currentUserName;

  const _CommentsSheet({
    required this.initialComments,
    required this.onCommentAdded,
    this.currentUserAvatar,
    this.currentUserName,
  });

  @override
  State<_CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<_CommentsSheet> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late List<_Comment> _localComments;
  bool _hasText = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    // Copy the list — sheet manages its own display copy
    _localComments = List.from(widget.initialComments);
    _textController.addListener(() {
      final hasText = _textController.text.trim().isNotEmpty;
      if (hasText != _hasText) setState(() => _hasText = hasText);
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _submitComment() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _submitting) return;

    setState(() => _submitting = true);
    _textController.clear();

    // Parent saves to Firestore and updates its _comments list
    await widget.onCommentAdded(text);

    // Update local sheet display immediately
    if (mounted) {
      setState(() {
        _localComments.add(_Comment(
          username: widget.currentUserName?.isNotEmpty == true ? widget.currentUserName! : 'you',
          avatarUrl: widget.currentUserAvatar?.isNotEmpty == true ? widget.currentUserAvatar! : 'https://picsum.photos/50/50?random=400',
          text: text,
          time: DateTime.now(),
        ));
        _submitting = false;
      });
    }
  }

  ImageProvider _buildAvatarImage(String? url) {
    if (url == null || url.isEmpty) {
      return const NetworkImage('https://picsum.photos/50/50?random=400');
    }
    // Base64 image
    if (url.startsWith('data:image')) {
      final base64Data = url.split(',').last;
      return MemoryImage(base64Decode(base64Data));
    }
    return NetworkImage(url);
  }

  String _timeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.black12,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Comments (${_localComments.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Colors.black12),

          // Comment list
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.45,
            ),
            child: _localComments.isEmpty
                ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  Icon(Icons.chat_bubble_outline_rounded,
                      size: 40, color: Colors.black26),
                  SizedBox(height: 12),
                  Text(
                    'No comments yet.\nBe the first to comment!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black45, fontSize: 14),
                  ),
                ],
              ),
            )
                : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              itemCount: _localComments.length,
              separatorBuilder: (_, __) =>
              const Divider(height: 1, indent: 64, color: Colors.black12),
              itemBuilder: (context, i) {
                final c = _localComments[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundImage: _buildAvatarImage(c.avatarUrl),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  c.username,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _timeAgo(c.time),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.black45,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              c.text,
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black87,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          const Divider(height: 1, color: Colors.black12),

          // Input row
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundImage: _buildAvatarImage(widget.currentUserAvatar?.isNotEmpty == true ? widget.currentUserAvatar : null),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _textController,
                    focusNode: _focusNode,
                    minLines: 1,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    style: const TextStyle(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Add a comment...',
                      hintStyle: const TextStyle(color: Colors.black38, fontSize: 14),
                      filled: true,
                      fillColor: const Color(0xFFF5F5F5),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _submitComment(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: (_hasText && !_submitting) ? _submitComment : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: (_hasText && !_submitting)
                          ? AppColors.accent
                          : Colors.black12,
                      shape: BoxShape.circle,
                    ),
                    child: _submitting
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : Icon(
                      Icons.send_rounded,
                      size: 18,
                      color: _hasText ? Colors.white : Colors.black38,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}