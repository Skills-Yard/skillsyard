import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/provider/auth_provider.dart';
import '../data/promotional_campaign_api.dart';
import '../models/course.dart';
import '../models/promotional_campaign.dart';
import 'catalog_provider.dart';

final promotionalCampaignApiProvider = Provider<PromotionalCampaignApi>(
  (ref) => PromotionalCampaignApi(ref.watch(dioProvider)),
);

/// A live campaign paired with the real course it promotes, resolved by
/// matching the campaign's course slug against the catalog already fetched
/// for Home (the campaign endpoint itself only gives a slug, not full
/// course data).
class PromoBanner {
  const PromoBanner({required this.campaign, required this.course});

  final PromotionalCampaign campaign;
  final Course course;
}

/// Live campaigns (active + inside their date window) matched to a real
/// course — campaigns whose course isn't in the catalog are dropped rather
/// than shown with no course to open.
final activePromoBannersProvider = FutureProvider<List<PromoBanner>>((ref) async {
  final campaigns = await ref.watch(promotionalCampaignApiProvider).fetchCampaigns();
  final catalog = await ref.watch(catalogProvider.future);
  final now = DateTime.now();

  final banners = <PromoBanner>[];
  for (final campaign in campaigns) {
    if (!campaign.isLiveAt(now)) continue;
    for (final summary in catalog.courses) {
      if (summary.slug == campaign.courseSlug) {
        banners.add(PromoBanner(campaign: campaign, course: Course.fromRemoteSummary(summary)));
        break;
      }
    }
  }
  return banners;
});
