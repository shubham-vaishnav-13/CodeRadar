import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme.dart';
import '../services/cache_manager.dart';
import '../services/contest_service.dart';
import '../services/news_service.dart';

class CacheManagementScreen extends StatefulWidget {
  const CacheManagementScreen({super.key});

  @override
  State<CacheManagementScreen> createState() => _CacheManagementScreenState();
}

class _CacheManagementScreenState extends State<CacheManagementScreen> {
  final _cacheManager = CacheManager();
  final _contestService = ContestService();
  final _newsService = NewsService();
  
  CacheStats? _stats;
  String _cacheSize = 'Calculating...';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCacheInfo();
  }

  Future<void> _loadCacheInfo() async {
    setState(() => _isLoading = true);
    
    final stats = await _cacheManager.getCacheStats();
    final size = await _cacheManager.getEstimatedCacheSize();
    
    setState(() {
      _stats = stats;
      _cacheSize = size;
      _isLoading = false;
    });
  }

  Future<void> _clearAllCache() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Clear All Cache?',
          style: GoogleFonts.poppins(color: AppColors.textPrimary),
        ),
        content: Text(
          'This will clear all cached data including contests and news. The data will be fetched from the server on next load.',
          style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Clear',
              style: GoogleFonts.poppins(color: AppColors.primaryAccent),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _cacheManager.clearAllCache();
      await _loadCacheInfo();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'All cache cleared successfully',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: AppColors.primaryAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _clearContestCache() async {
    _contestService.clearCache();
    await _loadCacheInfo();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Contest cache cleared',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: AppColors.primaryAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _clearNewsCache() async {
    await _newsService.clearCache();
    await _loadCacheInfo();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'News cache cleared',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: AppColors.primaryAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          'Cache Management',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildInfoCard(),
                const SizedBox(height: 16),
                _buildCacheCard(
                  title: 'Contest Cache',
                  subtitle: '${_stats?.contestCacheKeys ?? 0} cached items',
                  icon: Icons.emoji_events,
                  onClear: _clearContestCache,
                ),
                const SizedBox(height: 12),
                _buildCacheCard(
                  title: 'News Cache',
                  subtitle: '${_stats?.newsCacheKeys ?? 0} cached items',
                  icon: Icons.article,
                  onClear: _clearNewsCache,
                ),
                const SizedBox(height: 24),
                _buildClearAllButton(),
              ],
            ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cache Overview',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow('Total Cache Size', _cacheSize),
          const SizedBox(height: 8),
          _buildInfoRow('Total Items', '${_stats?.totalKeys ?? 0}'),
          const SizedBox(height: 12),
          Text(
            'Cache improves app performance by storing data locally. Clear cache if you experience issues or want to free up space.',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryAccent,
          ),
        ),
      ],
    );
  }

  Widget _buildCacheCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onClear,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryAccent, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onClear,
            child: Text(
              'Clear',
              style: GoogleFonts.poppins(
                color: AppColors.primaryAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClearAllButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: _clearAllCache,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryAccent.withOpacity(0.2),
          foregroundColor: AppColors.primaryAccent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.delete_sweep, size: 20),
            const SizedBox(width: 8),
            Text(
              'Clear All Cache',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
