import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/avatar_service.dart';
import '../firebase_service.dart';
import '../theme.dart';

class AvatarSelectionScreen extends StatefulWidget {
  final String userId;
  final String? currentAvatarId;

  const AvatarSelectionScreen({
    super.key,
    required this.userId,
    this.currentAvatarId,
  });

  @override
  State<AvatarSelectionScreen> createState() => _AvatarSelectionScreenState();
}

class _AvatarSelectionScreenState extends State<AvatarSelectionScreen> {
  final _firebaseService = FirebaseService();
  String? _selectedAvatarId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedAvatarId = widget.currentAvatarId;
  }

  Future<void> _saveAvatar() async {
    setState(() => _isLoading = true);
    
    try {
      await _firebaseService.updateUserAvatar(widget.userId, _selectedAvatarId);
      
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Avatar updated successfully!',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: AppColors.primaryAccent,
        ),
      );
      
      Navigator.pop(context, _selectedAvatarId);
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to update avatar. Please try again.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: AppColors.destructiveAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Choose Avatar',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveAvatar,
            child: _isLoading
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppColors.primaryAccent),
                    ),
                  )
                : Text(
                    'Save',
                    style: GoogleFonts.poppins(
                      color: AppColors.primaryAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preview Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    'Preview',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AvatarService.buildAvatarWidget(
                    AvatarService.getAvatarById(_selectedAvatarId),
                    'U',
                    radius: 50,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _selectedAvatarId != null
                        ? AvatarService.getAvatarById(_selectedAvatarId)?.name ?? 'Custom Avatar'
                        : 'Default Avatar',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Avatar Options
            Text(
              'Choose Your Avatar',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            
            // Grid of Avatar Options
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.8,
              ),
              itemCount: AvatarService.presetAvatars.length + 1, // +1 for default
              itemBuilder: (context, index) {
                if (index == 0) {
                  // Default avatar option (no preset)
                  return _buildAvatarOption(
                    id: null,
                    name: 'Default',
                    widget: CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primaryAccent.withOpacity(0.3),
                      child: Text(
                        'U',
                        style: GoogleFonts.poppins(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryAccent,
                        ),
                      ),
                    ),
                  );
                }
                
                final avatar = AvatarService.presetAvatars[index - 1];
                return _buildAvatarOption(
                  id: avatar.id,
                  name: avatar.name,
                  widget: CircleAvatar(
                    radius: 30,
                    backgroundColor: avatar.backgroundColor,
                    child: Icon(
                      avatar.icon,
                      size: 24,
                      color: avatar.iconColor,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarOption({
    required String? id,
    required String name,
    required Widget widget,
  }) {
    final isSelected = _selectedAvatarId == id;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedAvatarId = id;
        });
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: AppColors.primaryAccent, width: 3)
              : Border.all(color: AppColors.textSecondary.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            widget,
            const SizedBox(height: 8),
            Text(
              name,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: isSelected ? AppColors.primaryAccent : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
