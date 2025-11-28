import 'package:flutter/material.dart';

class Avatar {
  final String id;
  final String name;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  const Avatar({
    required this.id,
    required this.name,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });
}

class AvatarService {
  static const List<Avatar> _presetAvatars = [
    Avatar(
      id: 'developer',
      name: 'Developer',
      icon: Icons.code,
      backgroundColor: Color(0xFF1F8ACB),
      iconColor: Colors.white,
    ),
    Avatar(
      id: 'gamer',
      name: 'Gamer',
      icon: Icons.sports_esports,
      backgroundColor: Color(0xFF9C27B0),
      iconColor: Colors.white,
    ),
    Avatar(
      id: 'robot',
      name: 'Robot',
      icon: Icons.smart_toy,
      backgroundColor: Color(0xFF607D8B),
      iconColor: Colors.white,
    ),
    Avatar(
      id: 'brain',
      name: 'Brain',
      icon: Icons.psychology,
      backgroundColor: Color(0xFFE91E63),
      iconColor: Colors.white,
    ),
    Avatar(
      id: 'lightning',
      name: 'Lightning',
      icon: Icons.flash_on,
      backgroundColor: Color(0xFFFFC107),
      iconColor: Colors.black87,
    ),
    Avatar(
      id: 'rocket',
      name: 'Rocket',
      icon: Icons.rocket_launch,
      backgroundColor: Color(0xFFFF5722),
      iconColor: Colors.white,
    ),
    Avatar(
      id: 'trophy',
      name: 'Trophy',
      icon: Icons.emoji_events,
      backgroundColor: Color(0xFFFF9800),
      iconColor: Colors.white,
    ),
    Avatar(
      id: 'target',
      name: 'Target',
      icon: Icons.gps_fixed,
      backgroundColor: Color(0xFF4CAF50),
      iconColor: Colors.white,
    ),
    Avatar(
      id: 'diamond',
      name: 'Diamond',
      icon: Icons.diamond,
      backgroundColor: Color(0xFF00BCD4),
      iconColor: Colors.white,
    ),
    Avatar(
      id: 'fire',
      name: 'Fire',
      icon: Icons.local_fire_department,
      backgroundColor: Color(0xFFF44336),
      iconColor: Colors.white,
    ),
    Avatar(
      id: 'star',
      name: 'Star',
      icon: Icons.star,
      backgroundColor: Color(0xFF3F51B5),
      iconColor: Colors.white,
    ),
    Avatar(
      id: 'ninja',
      name: 'Ninja',
      icon: Icons.person_4,
      backgroundColor: Color(0xFF212121),
      iconColor: Colors.white,
    ),
    Avatar(
      id: 'wizard',
      name: 'Wizard',
      icon: Icons.auto_fix_high,
      backgroundColor: Color(0xFF673AB7),
      iconColor: Colors.white,
    ),
    Avatar(
      id: 'shield',
      name: 'Shield',
      icon: Icons.shield,
      backgroundColor: Color(0xFF795548),
      iconColor: Colors.white,
    ),
    Avatar(
      id: 'compass',
      name: 'Compass',
      icon: Icons.explore,
      backgroundColor: Color(0xFF009688),
      iconColor: Colors.white,
    ),
    Avatar(
      id: 'bulb',
      name: 'Idea',
      icon: Icons.lightbulb,
      backgroundColor: Color(0xFFFDD835),
      iconColor: Colors.black87,
    ),
  ];

  static List<Avatar> get presetAvatars => _presetAvatars;

  static Avatar? getAvatarById(String? id) {
    if (id == null) return null;
    try {
      return _presetAvatars.firstWhere((avatar) => avatar.id == id);
    } catch (e) {
      return null;
    }
  }

  static Avatar get defaultAvatar => _presetAvatars[0]; // Developer avatar
  
  static Widget buildAvatarWidget(Avatar? avatar, String fallbackText, {double radius = 30}) {
    if (avatar != null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: avatar.backgroundColor,
        child: Icon(
          avatar.icon,
          size: radius * 0.8,
          color: avatar.iconColor,
        ),
      );
    }
    
    // Fallback to text-based avatar
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFF1F8ACB).withOpacity(0.3),
      child: Text(
        fallbackText.isNotEmpty ? fallbackText[0].toUpperCase() : 'U',
        style: TextStyle(
          fontSize: radius * 0.8,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF1F8ACB),
        ),
      ),
    );
  }
}
