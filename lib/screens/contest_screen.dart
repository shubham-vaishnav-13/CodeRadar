import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import '../services/contest_service.dart';
import '../services/notification_service.dart';
import '../models/user.dart';
import '../../theme.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dashboard_screen.dart';
import 'profile_screen.dart';
import 'news_screen.dart';

class ContestsScreen extends StatefulWidget {
  final User1 user;
  const ContestsScreen({super.key, required this.user});

  @override
  State<ContestsScreen> createState() => _ContestsScreenState();
}

class _ContestsScreenState extends State<ContestsScreen> {
  final ContestService _contestService = ContestService();
  final NotificationService _notificationService = NotificationService();
  List<Contest> _contests = [];
  bool _isLoading = true;
  String _errorMessage = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadContests();
    // Update countdown every minute
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  Future<void> _loadContests({bool forceRefresh = false}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final contests = await _contestService.fetchUpcomingContests(forceRefresh: forceRefresh);
      // Sort by start time (earliest first). API already returns upcoming.
      final upcomingContests = [...contests]..sort((a, b) => a.startTime.compareTo(b.startTime));

      setState(() {
        _contests = upcomingContests;
        _isLoading = false;
      });
      
      if (forceRefresh && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Contests refreshed from server',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: AppColors.primaryAccent,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _launchUrl(String rawUrl) async {
    if (rawUrl.trim().isEmpty) {
      _showLaunchError('Contest link is unavailable right now.');
      return;
    }

    Uri uri;
    try {
      uri = Uri.parse(rawUrl.trim());
    } catch (_) {
      _showLaunchError('Contest link is invalid.');
      return;
    }

    if (!uri.hasScheme) {
      uri = Uri.parse('https://${uri.toString()}');
    }

    try {
      final didLaunch = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!didLaunch) {
        final fallback = await launchUrl(
          uri,
          mode: LaunchMode.inAppBrowserView,
        );
        if (!fallback) {
          _showLaunchError('Could not open contest link. Please try again later.');
        }
      }
    } catch (_) {
      _showLaunchError('Could not open contest link. Please try again later.');
    }
  }

  void _showLaunchError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _navigateTo(WidgetBuilder builder) {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(_noAnimationRoute(builder));
  }

  Future<void> _showNotificationDialog(Contest contest) async {
    final selectedTimes = await showDialog<List<Duration>>(
      context: context,
      builder: (context) => _NotificationDialog(contest: contest),
    );

    if (selectedTimes != null && selectedTimes.isNotEmpty) {
      // Schedule notifications for selected times
      for (final duration in selectedTimes) {
        await _notificationService.scheduleContestNotification(
          contest,
          beforeStart: duration,
        );
      }

      if (mounted) {
        final timeText = selectedTimes.map((d) {
          if (d.inDays > 0) return '${d.inDays}d';
          if (d.inHours > 0) return '${d.inHours}h';
          return '${d.inMinutes}m';
        }).join(', ');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Reminders set for $timeText before contest',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: AppColors.primaryAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // countdown now comes from model (Contest.countdownDisplay in IST)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          'Upcoming Contests',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primaryAccent),
            onPressed: () => _loadContests(forceRefresh: true),
            tooltip: 'Refresh from server',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.textPrimary),
            onSelected: (value) async {
              if (value == 'clear_cache') {
                _contestService.clearCache();
                _loadContests(forceRefresh: true);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Cache cleared',
                        style: GoogleFonts.poppins(),
                      ),
                      backgroundColor: AppColors.primaryAccent,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'clear_cache',
                child: Row(
                  children: [
                    const Icon(Icons.delete_outline, size: 20),
                    const SizedBox(width: 8),
                    Text('Clear Cache', style: GoogleFonts.poppins(fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryAccent),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to load contests',
              style: GoogleFonts.poppins(
                fontSize: 18,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadContests,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryAccent,
              ),
              child: Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_contests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.event_busy,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'No upcoming contests',
              style: GoogleFonts.poppins(
                fontSize: 18,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadContests,
      color: AppColors.primaryAccent,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _contests.length,
        itemBuilder: (context, index) {
          final contest = _contests[index];
          return _buildContestCard(contest);
        },
      ),
    );
  }

  Widget _buildContestCard(Contest contest) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primaryAccent.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primaryAccent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      contest.resource,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryAccent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      contest.startTimeIstFormatted,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  contest.title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.notifications_active,
                  color: AppColors.primaryAccent,
                  size: 20,
                ),
                onPressed: () => _showNotificationDialog(contest),
                tooltip: 'Set Reminder',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Starts in: ${contest.countdownDisplay}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.primaryAccent,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 32,
                child: TextButton(
                  onPressed: () => _launchUrl(contest.url),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Join',
                    style: GoogleFonts.poppins(
                      color: AppColors.primaryAccent,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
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
          GestureDetector(
            onTap: () {
              _navigateTo((_) => ProfileScreen(user: widget.user));
            },
            child: _buildNavItem(Icons.person, 'Profiles', false),
          ),
          GestureDetector(
            onTap: () {
              _navigateTo((_) => DashboardScreen(user: widget.user));
            },
            child: _buildNavItem(Icons.dashboard, 'Dashboard', false),
          ),
          _buildNavItem(Icons.emoji_events, 'Contests', true),
          GestureDetector(
            onTap: () {
              _navigateTo((_) => NewsScreen(user: widget.user));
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

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose(); //  removed _contestService.dispose()
  }
}

Route<T> _noAnimationRoute<T>(WidgetBuilder builder) => PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      transitionsBuilder: (context, animation, secondaryAnimation, child) => child,
    );

// Notification time selection dialog
class _NotificationDialog extends StatefulWidget {
  final Contest contest;
  
  const _NotificationDialog({required this.contest});

  @override
  State<_NotificationDialog> createState() => _NotificationDialogState();
}

class _NotificationDialogState extends State<_NotificationDialog> {
  final Map<Duration, bool> _selectedTimes = {
    const Duration(days: 1): false,
    const Duration(hours: 12): false,
    const Duration(hours: 6): false,
    const Duration(hours: 3): false,
    const Duration(hours: 1): false,
    const Duration(minutes: 30): false,
    const Duration(minutes: 15): false,
  };

  String _formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays} day${duration.inDays > 1 ? 's' : ''} before';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} hour${duration.inHours > 1 ? 's' : ''} before';
    } else {
      return '${duration.inMinutes} minute${duration.inMinutes > 1 ? 's' : ''} before';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Set Reminders',
            style: GoogleFonts.poppins(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.contest.title,
            style: GoogleFonts.poppins(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: _selectedTimes.keys.map((duration) {
            return CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(
                _formatDuration(duration),
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
              value: _selectedTimes[duration],
              activeColor: AppColors.primaryAccent,
              onChanged: (value) {
                setState(() {
                  _selectedTimes[duration] = value ?? false;
                });
              },
            );
          }).toList(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: GoogleFonts.poppins(color: AppColors.textSecondary),
          ),
        ),
        TextButton(
          onPressed: () {
            final selected = _selectedTimes.entries
                .where((e) => e.value)
                .map((e) => e.key)
                .toList();
            
            if (selected.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Please select at least one reminder time',
                    style: GoogleFonts.poppins(),
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
              return;
            }
            
            Navigator.pop(context, selected);
          },
          child: Text(
            'Set Reminders',
            style: GoogleFonts.poppins(
              color: AppColors.primaryAccent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
