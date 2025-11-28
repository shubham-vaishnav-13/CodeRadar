import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme.dart';
import '../services/news_service.dart';

class NewsDetailScreen extends StatelessWidget {
  final NewsArticle article;

  const NewsDetailScreen({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          article.sourceName?.isNotEmpty == true ? (article.sourceName!) : 'Article',
          style: GoogleFonts.poppins(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            if (article.imageUrl != null && article.imageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  article.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 180,
                    alignment: Alignment.center,
                    color: AppColors.surface,
                    child: const Icon(Icons.image, color: Colors.white24, size: 40),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            // Title
            Text(
              article.title,
              style: GoogleFonts.poppins(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            // Meta
            Row(
              children: [
                if (article.sourceName != null && article.sourceName!.isNotEmpty)
                  Text(
                    article.sourceName!,
                    style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 12),
                  ),
                const Spacer(),
                Text(
                  formatRelativeTime(article.publishedAt),
                  style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Description
            if (article.description != null && article.description!.isNotEmpty)
              Text(
                article.description!,
                style: GoogleFonts.poppins(color: AppColors.textPrimary, fontSize: 14, height: 1.5),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
