import 'package:flutter/material.dart';
import '../models/quote_model.dart';
import '../utils/app_theme.dart';

class QuoteCard extends StatelessWidget {
  final Quote? quote;
  final bool isLoading;
  final VoidCallback? onRefresh;

  const QuoteCard({
    super.key,
    this.quote,
    this.isLoading = false,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primary, AppTheme.primaryDark],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: isLoading
          ? const SizedBox(
        height: 80,
        child: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      )
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(children: [
            const Icon(Icons.format_quote,
                color: Colors.white70, size: 20),
            const SizedBox(width: 8),
            const Text(
              'DAILY INSPIRATION',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
              ),
            ),
            const Spacer(),
            if (onRefresh != null)
              GestureDetector(
                onTap: onRefresh,
                child: const Icon(Icons.refresh_rounded,
                    color: Colors.white70, size: 20),
              ),
          ]),
          const SizedBox(height: 12),

          // Quote text
          Text(
            '"${quote?.content ?? ''}"',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 12),

          // Author
          Row(children: [
            const Icon(Icons.person_outline,
                color: Colors.white60, size: 14),
            const SizedBox(width: 4),
            Text(
              '— ${quote?.author ?? ''}',
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 13,
                fontStyle: FontStyle.italic,
              ),
            ),
          ]),
        ],
      ),
    );
  }
}