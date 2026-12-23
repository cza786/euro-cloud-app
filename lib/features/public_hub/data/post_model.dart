import 'package:material_ui/material_ui.dart';

@immutable
class AnnouncementPost {
  const AnnouncementPost({
    required this.id,
    required this.category,
    required this.isMintTag,
    required this.timestamp,
    required this.title,
    required this.body,
    required this.footerMeta,
    required this.imageAssetPath,
    this.arabicExcerpt,
  });

  final String id;
  final String category;
  final bool isMintTag;
  final String timestamp;
  final String title;
  final String body;
  final String footerMeta;
  final String imageAssetPath;
  final String? arabicExcerpt;
}

const List<AnnouncementPost> kMockPosts = [
  AnnouncementPost(
    id: 'post-1',
    category: 'Treasury & FX',
    isMintTag: true,
    timestamp: '2h ago',
    title: 'Instant SEPA & GCC Cross-Border Settlement',
    body: 'Treasury teams can now settle EUR and SAR corridor transfers in under 45 seconds with automated FX rate locking.',
    footerMeta: 'v4.12 Release',
    imageAssetPath: 'assets/images/post_1.png',
  ),
  AnnouncementPost(
    id: 'post-2',
    category: 'Ledger & Compliance',
    isMintTag: false,
    timestamp: '1d ago',
    title: 'Q4 Multi-Branch Reconciliation & Bilingual Statements',
    arabicExcerpt:
        'تحديث نظام الخزينة وإصدار كشوف الحسابات باللغتين العربية والإنجليزية',
    body: 'Export audit-ready Arabic/English PDF ledgers with aligned tabular balances across all active cost centers.',
    footerMeta: 'Audit Ready',
    imageAssetPath: 'assets/images/post_2.png',
  ),
];
