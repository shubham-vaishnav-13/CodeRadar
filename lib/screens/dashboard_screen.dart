import 'package:coderadar/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/user.dart';
import '../firebase_service.dart';
import '../services/competitive_api_service.dart';
import '../../theme.dart';
import 'contest_screen.dart';
// import 'login_screen.dart';
// Add this import for Firebase Auth
import 'package:firebase_auth/firebase_auth.dart';
// Avatar selection + rendering
import 'avatar_selection_screen.dart';
import '../services/avatar_service.dart';
import 'news_screen.dart';

class DashboardScreen extends StatefulWidget {
  final User1 user;
  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with RouteAware {
  final _service = FirebaseService();
  final _apiService = CompetitiveApiService();

  late User1 _user; // keep a local, refreshable copy
  List<CompetitiveProfile> _profiles = [];
  bool _loadingProfiles = true;
  int _totalSolved = 0;
  int _currentRating = 0;

  Map<String, String> _handles = {};

  @override
  void initState() {
    super.initState();
    _user = widget.user;
    _refreshUser();
    _loadCompetitiveData();
  }

  Future<void> _loadCompetitiveData({bool forceRefresh = false}) async {
    // Clear cache if force refresh
    if (forceRefresh) {
      await _apiService.clearCache();
    }
    
    setState(() => _loadingProfiles = true);
    try {
      final current = FirebaseAuth.instance.currentUser;
      if (current == null) {
        if (!mounted) return;
        setState(() {
          _profiles = [];
          _totalSolved = 0;
          _currentRating = 0;
          _loadingProfiles = false;
        });
        return;
      }
      final userId = current.uid;
      var handles = await _service.getCompetitiveHandles(userId);
      if (handles.isEmpty) {
        final raw = await _service.getUserHandles(userId);
        if (raw.isNotEmpty) handles = raw;
      }
      // Normalize keys and sanitize values (strip urls and @)
      Map<String, String> clean = {};
      String sanitize(String v) {
        var s = v.trim();
        s = s.replaceAll(RegExp(r'^https?://[^/]+/'), ''); // strip domain
        s = s.replaceAll('/', '').replaceAll('@', '');
        return s;
      }
      handles.forEach((k, v) {
        final key = k.toLowerCase();
        if (key.contains('codeforce')) {
          clean['codeforces'] = sanitize(v);
        } else if (key.contains('leetcode')) clean['leetcode'] = sanitize(v);
        else if (key.contains('gfg') || key.contains('geeks')) clean['geeksforgeeks'] = sanitize(v);
        else if (key.contains('chef')) clean['codechef'] = sanitize(v);
      });
      _handles = clean;
      debugPrint('Loaded handles (normalized): $_handles');

      if (_handles.isEmpty) {
        if (!mounted) return;
        setState(() {
          _profiles = [];
          _totalSolved = 0;
          _currentRating = 0;
          _loadingProfiles = false;
        });
        return;
      }

      final futures = <Future<CompetitiveProfile?>>[];
      if (_handles['codeforces'] != null && _handles['codeforces']!.isNotEmpty) {
        debugPrint('Fetching Codeforces for ${_handles['codeforces']}');
        futures.add(_apiService.fetchCodeforcesProfile(_handles['codeforces']!));
      }
      if (_handles['leetcode'] != null && _handles['leetcode']!.isNotEmpty) {
        debugPrint('Fetching LeetCode for ${_handles['leetcode']}');
        futures.add(_apiService.fetchLeetCodeProfile(_handles['leetcode']!));
      }
      if (_handles['geeksforgeeks'] != null && _handles['geeksforgeeks']!.isNotEmpty) {
        debugPrint('Fetching GFG for ${_handles['geeksforgeeks']}');
        futures.add(_apiService.fetchGeeksForGeeksProfile(_handles['geeksforgeeks']!));
      }
      if (_handles['codechef'] != null && _handles['codechef']!.isNotEmpty) {
        debugPrint('Fetching CodeChef for ${_handles['codechef']}');
        futures.add(_apiService.fetchCodeChefProfileVercel(_handles['codechef']!));
      }

      final results = await Future.wait(futures);
      final profiles = results.whereType<CompetitiveProfile>().toList();
      debugPrint('Fetched profiles count: ${profiles.length}');

      int totalSolved = 0; int bestRating = 0;
      for (final p in profiles) {
        totalSolved += p.solved;
        if (p.rating != null && p.rating! > bestRating) bestRating = p.rating!;
      }

      if (!mounted) return;
      setState(() {
        _profiles = profiles;
        _totalSolved = totalSolved;
        _currentRating = bestRating;
        _loadingProfiles = false;
      });

      if (profiles.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No data returned. Check handles or network connectivity.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e, st) {
      debugPrint('Error loading competitive data: $e\n$st');
      if (!mounted) return;
      setState(() {
        _profiles = [];
        _totalSolved = 0;
        _currentRating = 0;
        _loadingProfiles = false;
      });
      
      String errorMessage = 'Failed to load profiles';
      if (e.toString().contains('SocketException') || e.toString().contains('TimeoutException')) {
        errorMessage = 'Network error. Please check your internet connection.';
      } else if (e.toString().contains('FormatException')) {
        errorMessage = 'Invalid response from API. Try again later.';
      } else if (e.toString().contains('HTTP')) {
        errorMessage = 'Server error. Please try again later.';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.destructiveAccent,
          action: SnackBarAction(
            label: 'Retry',
            textColor: Colors.white,
            onPressed: _loadCompetitiveData,
          ),
        ),
      );
    }
  }

  // Future<void> _logout() async {
  //   await _service.logout();
  //   if (!mounted) return;
  //   Navigator.pushReplacement(
  //       context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  // }

  Future<void> _refreshUser() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      final fresh = await _service.getUserData(uid);
      if (!mounted || fresh == null) return;
      setState(() {
        _user = fresh;
      });
    } catch (_) {}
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
    // If user changed avatar, update local state and optionally refresh from DB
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

  void _navigateTo(WidgetBuilder builder) {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(_noAnimationRoute(builder));
  }

  @override
  void didPopNext() {
    // Called when coming back to this screen
    _loadCompetitiveData();
    _refreshUser();
    super.didPopNext();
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
        automaticallyImplyLeading: false,
        title: Text(
          'Dashboard',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.primaryAccent),
            onPressed: () async {
              await _loadCompetitiveData(forceRefresh: true);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Dashboard refreshed',
                      style: GoogleFonts.poppins(),
                    ),
                    backgroundColor: AppColors.primaryAccent,
                    behavior: SnackBarBehavior.floating,
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            tooltip: 'Refresh data',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.textPrimary),
            onSelected: (value) async {
              if (value == 'clear_cache') {
                await _apiService.clearCache();
                _loadCompetitiveData(forceRefresh: true);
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Profile Section
            _buildUserProfile(name, email),
            const SizedBox(height: 24),

            // Stats Cards
            _buildStatsSection(),
            const SizedBox(height: 24),

            // Add this new section for competitive profiles
            _buildCompetitiveProfilesSection(),
            const SizedBox(height: 24),

            // Coding Activity Chart
            _buildCodingActivity(),
            const SizedBox(height: 24),

            // Platform Distribution Pie Chart
            _buildPlatformDistribution(),
            const SizedBox(height: 24),

            // Activity Feed
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildUserProfile(String name, String email) {
    return Row(
      children: [
        GestureDetector(
          onTap: _openAvatarSelection,
          child: AvatarService.buildAvatarWidget(
            AvatarService.getAvatarById(_user.avatar),
            name,
            radius: 30,
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Update _buildStatsSection to match the new layout
  Widget _buildStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Stats',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        // Full-width Questions Solved
        _buildStatCard(
          'Questions\nSolved',
          _loadingProfiles ? '...' : '$_totalSolved',
          isWide: true,
        ),
        const SizedBox(height: 16),
        // Full-width Rating
        _buildStatCard(
          'Rating',
          _loadingProfiles ? '...' : '$_currentRating',
          isWide: true,
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, {bool isWide = false}) {
    return Container(
      padding: const EdgeInsets.all(20),
      width: isWide ? double.infinity : null,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // Add this new method for the competitive profiles section
  Widget _buildCompetitiveProfilesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Competitive Profiles',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        if (_loadingProfiles)
          const Center(child: CircularProgressIndicator())
        else if (_profiles.isEmpty)
          Text(
            _handles.isEmpty ? 'No competitive profiles linked.' : 'No data fetched for provided handles.',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          )
        else
          Column(
            children: _profiles.map(_buildPlatformCard).toList(),
          ),
      ],
    );
  }

  // Add this new method for building platform cards
  Widget _buildPlatformCard(CompetitiveProfile profile) {
    final canOpen = profile.profileUrl != null && profile.profileUrl!.trim().isNotEmpty;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: canOpen ? () => _launchProfileUrl(profile.profileUrl!) : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primaryAccent.withOpacity(0.2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryAccent.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _getPlatformColor(profile.platform),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getPlatformIcon(profile.platform),
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          profile.platform.toUpperCase(),
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (canOpen)
                          Icon(
                            Icons.open_in_new,
                            size: 16,
                            color: AppColors.primaryAccent,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '@${profile.username}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
            const SizedBox(height: 16),
            Row(
            children: [
              Expanded(
                child: _buildStatColumn(
                  'Solved',
                  '${profile.solved}',
                  Icons.check_circle_outline,
                ),
              ),
              Container(
                height: 40,
                width: 1,
                color: AppColors.textSecondary.withOpacity(0.2),
              ),
              Expanded(
                child: _buildStatColumn(
                  _getPlatformRatingLabel(profile.platform),
                  profile.rating != null ? '${profile.rating}' : 'N/A',
                  _getPlatformRatingIcon(profile.platform),
                ),
              ),
              Container(
                height: 40,
                width: 1,
                color: AppColors.textSecondary.withOpacity(0.2),
              ),
              Expanded(
                child: _buildStatColumn(
                  _getPlatformThirdStatLabel(profile.platform),
                  _getPlatformThirdStatValue(profile),
                  _getPlatformThirdStatIcon(profile.platform),
                ),
              ),
            ],
          ),
          // Add additional info for LeetCode
            if (profile.platform.toLowerCase() == 'leetcode' && profile.raw != null)
              _buildLeetCodeAdditionalStats(profile),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.primaryAccent,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Color _getPlatformColor(String platform) {
    switch (platform.toLowerCase()) {
      case 'codeforces':
        return const Color(0xFF1F8ACB); // Codeforces Blue
      case 'leetcode':
        return const Color(0xFFFF8C00); // LeetCode Orange
      case 'geeksforgeeks':
        return const Color(0xFF0F9D58); // GeeksforGeeks Green
      case 'codechef':
        return const Color(0xFF8B4513); // CodeChef Brown
      case 'hackerrank':
        return const Color(0xFF1BA94C); // HackerRank Green
      case 'atcoder':
        return const Color(0xFF3F51B5); // AtCoder Indigo
      case 'topcoder':
        return const Color(0xFFE91E63); // TopCoder Pink
      case 'spoj':
        return const Color(0xFF9C27B0); // SPOJ Purple
      default:
        return AppColors.primaryAccent; // Fallback teal
    }
  }

  IconData _getPlatformIcon(String platform) {
    switch (platform.toLowerCase()) {
      case 'codeforces':
        return Icons.code;
      case 'leetcode':
        return Icons.terminal;
      case 'geeksforgeeks':
        return Icons.school;
      case 'codechef':
        return Icons.restaurant;
      default:
        return Icons.computer;
    }
  }

  String _getPlatformRatingLabel(String platform) {
    switch (platform.toLowerCase()) {
      case 'geeksforgeeks':
        return 'Coding Score';
      case 'leetcode':
        return 'Rating';
      case 'codeforces':
        return 'Rating';
      default:
        return 'Rating';
    }
  }

  IconData _getPlatformRatingIcon(String platform) {
    switch (platform.toLowerCase()) {
      case 'geeksforgeeks':
        return Icons.score;
      case 'leetcode':
        return Icons.star_outline;
      case 'codeforces':
        return Icons.star_outline;
      default:
        return Icons.star_outline;
    }
  }

  String _getPlatformThirdStatLabel(String platform) {
    switch (platform.toLowerCase()) {
      case 'geeksforgeeks':
        return 'Max Streak';
      case 'leetcode':
        return 'Streak';
      case 'codeforces':
        return 'Max Rating';
      default:
        return 'Max Rating';
    }
  }

  String _getPlatformThirdStatValue(CompetitiveProfile profile) {
    switch (profile.platform.toLowerCase()) {
      case 'geeksforgeeks':
        return profile.maxRating != null ? '${profile.maxRating}' : 'N/A';
      case 'leetcode':
        final streak = profile.raw?['streak'];
        return streak != null ? '$streak' : 'N/A';
      case 'codeforces':
        return profile.maxRating != null ? '${profile.maxRating}' : 'N/A';
      default:
        return profile.maxRating != null ? '${profile.maxRating}' : 'N/A';
    }
  }

  IconData _getPlatformThirdStatIcon(String platform) {
    switch (platform.toLowerCase()) {
      case 'geeksforgeeks':
        return Icons.local_fire_department;
      case 'leetcode':
        return Icons.local_fire_department;
      case 'codeforces':
        return Icons.trending_up;
      default:
        return Icons.trending_up;
    }
  }

  Widget _buildLeetCodeAdditionalStats(CompetitiveProfile profile) {
    final globalRanking = profile.raw?['globalRanking'];
    final topPercentage = profile.raw?['topPercentage'];
    final attendedContests = profile.raw?['attendedContests'];
    
    if (globalRanking == null && topPercentage == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primaryAccent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.emoji_events,
                size: 16,
                color: AppColors.primaryAccent,
              ),
              const SizedBox(width: 6),
              Text(
                'Contest Stats',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              if (globalRanking != null)
                Column(
                  children: [
                    Text(
                      '#$globalRanking',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryAccent,
                      ),
                    ),
                    Text(
                      'Global Rank',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              if (topPercentage != null)
                Column(
                  children: [
                    Text(
                      '${topPercentage.toStringAsFixed(1)}%',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryAccent,
                      ),
                    ),
                    Text(
                      'Top Percentile',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              if (attendedContests != null)
                Column(
                  children: [
                    Text(
                      '$attendedContests',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryAccent,
                      ),
                    ),
                    Text(
                      'Contests',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _launchProfileUrl(String rawUrl) async {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return;

    Uri? uri;
    try {
      uri = Uri.parse(trimmed);
    } catch (_) {
      uri = null;
    }

    if (uri == null) {
      _showDashboardSnack('Could not open profile link.');
      return;
    }

    if (!uri.hasScheme) {
      uri = Uri.parse('https://${uri.toString()}');
    }

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        final fallback = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
        if (!fallback) {
          _showDashboardSnack('Could not open profile link.');
        }
      }
    } catch (_) {
      _showDashboardSnack('Could not open profile link.');
    }
  }

  void _showDashboardSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: GoogleFonts.poppins()),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildCodingActivity() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Platform Statistics',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Icon(
                Icons.bar_chart,
                color: AppColors.primaryAccent,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_loadingProfiles)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_profiles.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Text(
                  'No data available',
                  style: GoogleFonts.poppins(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ),
            )
          else
            // Build chart only with platforms that have solved > 0
            SizedBox(
              height: 200,
              child: Builder(
                builder: (_) {
                  final chartProfiles = _profiles.where((p) => p.solved > 0).toList();
                  if (chartProfiles.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Text(
                          'No chart data (all platforms have 0 solved)',
                          style: GoogleFonts.poppins(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  }

                  double getMaxProblemsFor(List<CompetitiveProfile> list) {
                    final max = list.map((p) => p.solved).reduce((a, b) => a > b ? a : b);
                    return (max * 1.2).toDouble();
                  }

                  final maxY = getMaxProblemsFor(chartProfiles);

                  return BarChart(
                    BarChartData(
                  maxY: maxY,
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: true,
                    horizontalInterval: maxY / 5,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: AppColors.textSecondary.withOpacity(0.1),
                      strokeWidth: 1,
                    ),
                    drawVerticalLine: false,
                  ),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() < chartProfiles.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                chartProfiles[value.toInt()].platform.toUpperCase(),
                                style: GoogleFonts.poppins(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: GoogleFonts.poppins(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  barGroups: chartProfiles.asMap().entries.map((entry) {
                    return BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: entry.value.solved.toDouble(),
                          gradient: LinearGradient(
                            colors: [
                              _getPlatformColor(entry.value.platform),
                              _getPlatformColor(entry.value.platform).withOpacity(0.7),
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                          width: 30,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(6),
                            topRight: Radius.circular(6),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  // max problems helper now computed inline for filtered lists

  Widget _buildPlatformDistribution() {
    if (_loadingProfiles || _profiles.isEmpty) {
      return const SizedBox.shrink();
    }

    // Exclude platforms with 0 solved from distribution
    final chartProfiles = _profiles.where((p) => p.solved > 0).toList();
    if (chartProfiles.isEmpty) {
      return const SizedBox.shrink();
    }

    final localTotalSolved = chartProfiles.fold<int>(0, (sum, p) => sum + p.solved);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Problems Distribution',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Icon(
                Icons.pie_chart,
                color: AppColors.primaryAccent,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 60,
                sectionsSpace: 4,
                sections: chartProfiles.asMap().entries.map((entry) {
                  final profile = entry.value;
                  final percentage = (localTotalSolved > 0)
                      ? (profile.solved / localTotalSolved * 100)
                      : 0.0;
                  return PieChartSectionData(
                    color: _getPlatformColor(profile.platform),
                    value: profile.solved.toDouble(),
                    title: '${percentage.toStringAsFixed(1)}%',
                    radius: 50,
                    titleStyle: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.8),
                          offset: const Offset(1, 1),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Legend
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: chartProfiles.map((profile) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: _getPlatformColor(profile.platform),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    profile.platform.toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // Activity feed removed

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
          _buildNavItem(Icons.person, 'Profiles', false,
              onTap: () => _navigateTo((_) => ProfileScreen(user: _user))),
          _buildNavItem(Icons.dashboard, 'Dashboard', true),
          _buildNavItem(Icons.emoji_events, 'Contests', false,
              onTap: () => _navigateTo((_) => ContestsScreen(user: _user))),
          _buildNavItem(Icons.article, 'News', false,
              onTap: () => _navigateTo((_) => NewsScreen(user: _user))),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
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
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}

Route<T> _noAnimationRoute<T>(WidgetBuilder builder) => PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      transitionsBuilder: (context, animation, secondaryAnimation, child) => child,
    );
