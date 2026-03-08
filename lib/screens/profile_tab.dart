import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import '../constants/app_colors.dart';
import '../models/user_profile.dart';
import '../widgets/animated_board_grid.dart';
import '../widgets/glass_morphism.dart';
import '../services/saved_pins_service.dart';
import '../services/local_auth_service.dart';
import '../models/pin_model.dart';
import 'pin_detail_screen.dart';

double _hPad(double w) {
  if (w < 600) return 16;
  if (w < 900) return 24;
  if (w < 1200) return 40;
  return 56;
}

class ProfileTab extends StatefulWidget {
  final VoidCallback onLogout;

  const ProfileTab({super.key, required this.onLogout});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  UserProfile _currentProfile = UserProfile.demo;
  List<PinModel> _savedPins = [];
  final ImagePicker _picker = ImagePicker();
  final LocalAuthService _auth = LocalAuthService();

  @override
  void initState() {
    super.initState();
    _loadProfileData();
    _loadSavedPins();
    // Refresh boards when saved pins change
    SavedPinsService.changeNotifier.addListener(_loadSavedPins);
  }

  @override
  void dispose() {
    SavedPinsService.changeNotifier.removeListener(_loadSavedPins);
    super.dispose();
  }

  /// Loads all persisted profile fields from SharedPreferences.
  Future<void> _loadProfileData() async {
    final username    = await _auth.getUsername();
    final displayName = await _auth.getDisplayName();
    final bio         = await _auth.getBio();
    final avatarUrl   = await _auth.getAvatarUrl();

    if (mounted) {
      setState(() {
        _currentProfile = _currentProfile.copyWith(
          displayName: displayName ?? _currentProfile.displayName,
          username: username != null
              ? '@${username.toLowerCase().replaceAll(' ', '_')}'
              : _currentProfile.username,
          bio: bio ?? _currentProfile.bio,
          avatarUrl: avatarUrl ?? _currentProfile.avatarUrl,
        );
      });
    }
  }

  Future<void> _loadSavedPins() async {
    final pins = await SavedPinsService.getSavedPins();
    if (mounted) setState(() => _savedPins = pins);
  }

  Future<void> _pickImage(StateSetter modalSetState, ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );
      if (image == null) return;

      // Convert image to Base64 and store directly in Firestore (no Storage needed)
      final bytes = await image.readAsBytes();
      final base64String = 'data:image/jpeg;base64,${base64Encode(bytes)}';

      modalSetState(() {
        _currentProfile = _currentProfile.copyWith(avatarUrl: base64String);
      });
      setState(() {});
    } catch (e) {
      _showError('Error picking image: $e');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _showImagePreview(ImageProvider image) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.9),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) => GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: InteractiveViewer(
              child: Image(image: image, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }

  void _showEditProfile() {
    final nameController = TextEditingController(text: _currentProfile.displayName);
    final bioController  = TextEditingController(text: _currentProfile.bio);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (context) => StatefulBuilder(
        builder: (context, modalSetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 32,
            left: 24,
            right: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Edit Profile',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 24),

              // Avatar picker
              Center(
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border, width: 2),
                      ),
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: AppColors.surfaceVariant,
                        backgroundImage:
                        _buildProfileImage(_currentProfile.avatarUrl),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () => _pickImage(modalSetState, ImageSource.gallery),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.photo_library_rounded,
                              color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              _buildTextField(label: 'Name', controller: nameController),
              _buildTextField(label: 'Bio', controller: bioController, maxLines: 3),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    // Update in-memory profile
                    setState(() {
                      _currentProfile = _currentProfile.copyWith(
                        displayName: nameController.text.trim(),
                        bio: bioController.text.trim(),
                      );
                    });

                    // Persist all fields to SharedPreferences
                    await _auth.saveProfile(
                      displayName: nameController.text.trim(),
                      bio: bioController.text.trim(),
                      avatarUrl: _currentProfile.avatarUrl,
                    );

                    if (mounted) Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Save Changes',
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  ImageProvider _buildProfileImage(String url) {
    if (url.isEmpty) {
      return const NetworkImage('https://picsum.photos/300/300?random=400');
    }
    // Base64 image saved from gallery
    if (url.startsWith('data:image')) {
      final base64Data = url.split(',').last;
      return MemoryImage(base64Decode(base64Data));
    }
    // Regular network URL
    return NetworkImage(url);
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.black54),
          filled: true,
          fillColor: AppColors.surfaceVariant,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none),
        ),
      ),
    );
  }

  static const double _avatarRadius    = 55.0;
  static const double _avatarOverlap   = 55.0;
  static const double _maxContentWidth = 1080.0;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final hPad = _hPad(screenWidth);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: RefreshIndicator(
        onRefresh: () async {
          await _loadProfileData();
          await _loadSavedPins();
        },
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Cover image
                          GestureDetector(
                            onTap: () => _showImagePreview(
                                NetworkImage(_currentProfile.coverUrl)),
                            child: ClipRRect(
                              borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(20),
                                bottomRight: Radius.circular(20),
                              ),
                              child: SizedBox(
                                height: 240,
                                width: double.infinity,
                                child: Image.network(_currentProfile.coverUrl,
                                    fit: BoxFit.cover),
                              ),
                            ),
                          ),

                          // Gradient overlay
                          Positioned(
                            left: 0, right: 0, top: 0,
                            height: 240,
                            child: ClipRRect(
                              borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(20),
                                bottomRight: Radius.circular(20),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                    gradient: AppColors.headerGradient),
                              ),
                            ),
                          ),

                          // Settings / logout menu
                          Positioned(
                            top: 16,
                            right: 16,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.surface.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: PopupMenuButton<String>(
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                color: AppColors.surface,
                                elevation: 4,
                                onSelected: (value) async {
                                  if (value == 'logout') {
                                    final shouldLogout = await showDialog<bool>(
                                      context: context,
                                      barrierColor:
                                      AppColors.shadow.withOpacity(0.45),
                                      builder: (ctx) => const _LogoutDialog(),
                                    );
                                    if (shouldLogout == true) widget.onLogout();
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem<String>(
                                    value: 'logout',
                                    child: Row(children: [
                                      Icon(Icons.logout_rounded,
                                          color: AppColors.accent, size: 20),
                                      SizedBox(width: 8),
                                      Text('Logout'),
                                    ]),
                                  ),
                                ],
                                child: const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Icon(Icons.settings_outlined,
                                      color: AppColors.primary),
                                ),
                              ),
                            ),
                          ),

                          // Avatar
                          Positioned(
                            bottom: -_avatarOverlap,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: GestureDetector(
                                onTap: () => _showImagePreview(
                                    _buildProfileImage(_currentProfile.avatarUrl)),
                                child: CircleAvatar(
                                  radius: _avatarRadius + 4,
                                  backgroundColor: Colors.white,
                                  child: CircleAvatar(
                                    radius: _avatarRadius,
                                    backgroundImage: _buildProfileImage(
                                        _currentProfile.avatarUrl),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: _avatarOverlap + 16),

                      // Display name
                      Text(_currentProfile.displayName,
                          style: const TextStyle(
                              fontSize: 26, fontWeight: FontWeight.w800)),
                      // Username
                      Text(_currentProfile.username,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 15)),

                      // Verified badge
                      if (_currentProfile.isVerified) ...[
                        const SizedBox(height: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.verified_rounded,
                                color: AppColors.accent, size: 18),
                            const SizedBox(width: 4),
                            Text('Verified',
                                style: TextStyle(
                                    color: AppColors.accent,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ],

                      // Bio
                      if (_currentProfile.bio.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: hPad),
                          child: Text(
                            _currentProfile.bio,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 14,
                                height: 1.5),
                          ),
                        ),
                      ],

                      const SizedBox(height: 28),

                      // Stats
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        child: GlassMorphism(
                          blur: 40,
                          opacity: 0.14,
                          borderRadius: BorderRadius.circular(32),
                          padding: const EdgeInsets.symmetric(vertical: 22),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _StatItem(_currentProfile.postCount, 'Posts'),
                              _StatItem(_currentProfile.followerCount, 'Followers'),
                              _StatItem(_currentProfile.followingCount, 'Following'),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Action buttons
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        child: Row(children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _showEditProfile,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.surfaceVariant,
                                foregroundColor: Colors.black,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(22)),
                              ),
                              child: const Text('Edit Profile'),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accent,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(22)),
                              ),
                              child: const Text('Share Profile'),
                            ),
                          ),
                        ]),
                      ),

                      const SizedBox(height: 36),

                      // Boards section
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('My Boards',
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700)),
                            _ViewAllButton(onTap: _loadSavedPins),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: hPad),
                        child: AnimatedBoardGrid(
                          savedPins: _savedPins,
                          onPinTap: (pin) async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PinDetailScreen(
                                  pin: pin,
                                  // Pass current avatar so comments show the right pic
                                  currentUserAvatar: _currentProfile.avatarUrl,
                                ),
                              ),
                            );
                            _loadSavedPins();
                          },
                        ),
                      ),
                      const SizedBox(height: 48),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Supporting widgets ────────────────────────────────────────────────────────

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  const _StatItem(this.value, this.label);

  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value,
        style: const TextStyle(
            fontSize: 20, fontWeight: FontWeight.w800)),
    const SizedBox(height: 4),
    Text(label,
        style: const TextStyle(
            color: AppColors.textSecondary, fontSize: 12.5)),
  ]);
}

class _ViewAllButton extends StatelessWidget {
  final VoidCallback? onTap;
  const _ViewAllButton({this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10)),
      child: const Row(children: [
        Icon(Icons.refresh_rounded,
            size: 16, color: AppColors.textSecondary),
        SizedBox(width: 4),
        Text('Sync',
            style: TextStyle(
                fontSize: 13, color: AppColors.textSecondary)),
      ]),
    ),
  );
}

class _LogoutDialog extends StatelessWidget {
  const _LogoutDialog();

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: Colors.transparent,
    elevation: 0,
    child: GlassMorphism(
      blur: 20,
      opacity: 0.1,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.logout_rounded,
                  color: AppColors.accent, size: 32),
            ),
            const SizedBox(height: 24),
            const Text(
              'Log Out',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Are you sure you want to log out of your account?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context, false),
                    child: Container(
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(27),
                        border: Border.all(color: Colors.white24),
                      ),
                      alignment: Alignment.center,
                      child: const Text('Cancel',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            decoration: TextDecoration.none,
                          )),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context, true),
                    child: Container(
                      height: 54,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(27),
                      ),
                      alignment: Alignment.center,
                      child: const Text('Log Out',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            decoration: TextDecoration.none,
                          )),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}