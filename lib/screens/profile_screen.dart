import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/user.dart';
import '../firebase_service.dart';
import '../../theme.dart';
import 'contest_screen.dart';
import 'dashboard_screen.dart';
import 'login_screen.dart';
import '../services/avatar_service.dart';
import 'avatar_selection_screen.dart';
import 'news_screen.dart';

class ProfileScreen extends StatefulWidget {
  final User1 user;
  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _service = FirebaseService();

  late User1 _user; 
  String _leetcode = "";
  String _codeforces = "";
  String _gfg = "";
  String _codechef = "";
  bool _isUpdatingName = false;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _loadHandles();
  }

  // edit a name
  Future<void> _editDisplayName() async {
    final controller = TextEditingController(text: _user.name);

    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Update Display Name',
          style: GoogleFonts.poppins(color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: controller,
          textInputAction: TextInputAction.done,
          style: GoogleFonts.poppins(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Enter your name',
            hintStyle: GoogleFonts.poppins(color: AppColors.textSecondary),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.primaryAccent),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryAccent),
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newName == null) return;

    final trimmed = newName.trim();
    if (trimmed.isEmpty || trimmed == _user.name) {
      return;
    }

    setState(() => _isUpdatingName = true);
    try {
      await _service.updateUserName(_user.uid, trimmed);
      if (!mounted) return;
      setState(() {
        _user = User1(
          uid: _user.uid,
          name: trimmed,
          email: _user.email,
          avatar: _user.avatar,
        );
        _isUpdatingName = false;
      });
      _showSnack('Name updated successfully');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUpdatingName = false);
      _showSnack('Failed to update name. Please try again.');
    }
  }

  Future<void> _loadHandles() async {
    final handles = await _service.getUserHandles(widget.user.uid);
    setState(() {
      _leetcode = handles['leetcode'] ?? "";
      _codeforces = handles['codeforces'] ?? "";
      _gfg = handles['geeksforgeeks'] ?? "";
      _codechef = handles['codechef'] ?? "";
    });
  }


  // update handles

  Future<void> _updateHandle(String platform, String currentValue) async {
    final controller = TextEditingController(text: currentValue);

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          "Update $platform Handle",
          style: GoogleFonts.poppins(color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: controller,
          style: GoogleFonts.poppins(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: "Enter your $platform username",
            hintStyle: GoogleFonts.poppins(color: AppColors.textSecondary),
          ),
        ),
        actions: [
          TextButton(
            child: Text("Cancel", style: TextStyle(color: AppColors.textSecondary)),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryAccent,
            ),
            child: const Text("Save"),
            onPressed: () => Navigator.pop(context, controller.text.trim()),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      await _service.updateUserHandle(widget.user.uid, platform, result);
      _loadHandles();
    }
  }

  // logout

  Future<void> _logout() async {
    await _service.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _navigateTo(WidgetBuilder builder) {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(_noAnimationRoute(builder));
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = _user.name;
    final email = _user.email;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          "Profile",
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // User Info
            Row(
              children: [
                GestureDetector(
                  onTap: _openAvatarSelection,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AvatarService.buildAvatarWidget(
                        AvatarService.getAvatarById(_user.avatar),
                        name,
                        radius: 35,
                      ),
                      Positioned(
                        right: -3,
                        bottom: -3,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: AppColors.primaryAccent,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.4),
                                blurRadius: 2,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.edit,
                            size: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              name,
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.edit,
                              size: 20,
                              color: _isUpdatingName
                                  ? AppColors.textSecondary.withOpacity(0.5)
                                  : AppColors.primaryAccent,
                            ),
                            tooltip: 'Edit name',
                            onPressed: _isUpdatingName ? null : _editDisplayName,
                          ),
                        ],
                      ),
                      Text(
                        email,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Handles Section
            _buildHandleCard("LeetCode", _leetcode),
            const SizedBox(height: 16),
            _buildHandleCard("Codeforces", _codeforces),
            const SizedBox(height: 16),
            _buildHandleCard("GeeksforGeeks", _gfg),
            const SizedBox(height: 16),
            _buildHandleCard("CodeChef", _codechef),
            const SizedBox(height: 32),

            // Logout Button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.destructiveAccent,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              icon: const Icon(Icons.logout, color: Colors.white),
              label: Text(
                "Logout",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              onPressed: _logout,
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Future<void> _openAvatarSelection() async {
    final selected = await Navigator.push<String?>(
      context,
      MaterialPageRoute(
        builder: (_) => AvatarSelectionScreen(
          userId: _user.uid,
          currentAvatarId: _user.avatar,
        ),
      ),
    );
    if (!mounted) return;
    if (selected != null && selected != _user.avatar) {
      setState(() {
        _user = User1(
          uid: _user.uid,
          name: _user.name,
          email: _user.email,
          avatar: selected,
        );
      });
    }
  }

  Widget _buildHandleCard(String platform, String handle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.code, color: AppColors.primaryAccent),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              handle.isNotEmpty ? "$platform: $handle" : "Add your $platform handle",
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: handle.isNotEmpty ? AppColors.textPrimary : AppColors.textSecondary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white70),
            onPressed: () => _updateHandle(platform.toLowerCase(), handle),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.person, 'Profiles', true), // Active tab
          GestureDetector(
            onTap: () {
              _navigateTo((_) => DashboardScreen(user: _user));
            },
            child: _buildNavItem(Icons.dashboard, 'Dashboard', false),
          ),
          GestureDetector(
            onTap: () {
              _navigateTo((_) => ContestsScreen(user: _user));
            },
            child: _buildNavItem(Icons.emoji_events, 'Contests', false),
          ),
          GestureDetector(
            onTap: () {
              _navigateTo((_) => NewsScreen(user: _user));
            },
            child: _buildNavItem(Icons.article, 'News', false),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: isActive ? AppColors.primaryAccent : AppColors.textSecondary,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: isActive ? AppColors.primaryAccent : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

Route<T> _noAnimationRoute<T>(WidgetBuilder builder) => PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      transitionsBuilder: (context, animation, secondaryAnimation, child) => child,
    );
