/// Every picture on the home screen, in one place. Drop a file with the
/// same name into `assets/images/home/` (or change a path here) and it
/// shows up; until then each spot falls back to a plain colour or a drawn
/// stand-in, so nothing breaks. Sizes are the design's (390 px wide frame);
/// export at 3x for sharp phones.
class HomeImages {
  HomeImages._();

  static const _dir = 'assets/images/home';

  // -- header --------------------------------------------------------------

  /// Header background with the TV illustration (390 x 393).
  static const headerBg = '$_dir/header_bg.png';

  /// Grid-line decoration over the header's top right (345 x 91, shown at
  /// 60 % opacity).
  static const headerGrid = '$_dir/header_grid.png';

  /// The user's avatar (44 x 46).
  static const avatar = '$_dir/avatar.png';

  // -- category tiles: background (tile size) + picture ----------------------

  static const tileDataScienceBg = '$_dir/tile_data_science_bg.png'; // 114 x 118
  static const tileDataScience = '$_dir/tile_data_science.png'; // 71 x 65
  static const tileFullStackBg = '$_dir/tile_full_stack_bg.png'; // 114 x 118
  static const tileFullStack = '$_dir/tile_full_stack.png'; // 56 x 62
  static const tileMarketingBg = '$_dir/tile_marketing_bg.png'; // 114 x 118
  static const tileMarketing = '$_dir/tile_marketing.png'; // 57 x 60
  static const tileAiBg = '$_dir/tile_ai_bg.png'; // 174 x 86
  static const tileAi = '$_dir/tile_ai.png'; // 59 x 43
  static const tileSaleBg = '$_dir/tile_sale_bg.png'; // 174 x 86
  static const tileSale = '$_dir/tile_sale.png'; // 53 x 61

  // -- course banners (the person on the right, 185 x 216) -------------------

  static const bannerCrowd = 'assets/images/home_banner_crowd.png';
  static const bannerMust = 'assets/images/home_banner_must.png';
  static const bannerFresh = '$_dir/banner_fresh.png';

  /// Logos in the banners' badge strip (about 23 x 23 each).
  static const techHtml = '$_dir/tech_html.png';
  static const techCss = '$_dir/tech_css.png';
  static const techJs = '$_dir/tech_js.png';
  static const techTailwind = '$_dir/tech_tailwind.png';

  // -- Coding Zone ------------------------------------------------------------

  /// The section's background picture (390 x 477).
  static const codingZoneBg = '$_dir/coding_zone_bg.png';

  /// "CODING ZONE" with the magnifier and gamepad (440 x 94).
  static const codingZoneTitle = '$_dir/coding_zone_title.png';

  /// The zip line along the top and bottom edges (462 x 17).
  static const zipLine = '$_dir/zip_line.png';

  static const zoneWeb = '$_dir/zone_web.png'; // 71 x 50
  static const zoneGame = '$_dir/zone_game.png'; // 105 x 53
  static const zoneApp = '$_dir/zone_app.png'; // 71 x 54
  static const zoneCloud = '$_dir/zone_cloud.png'; // 79 x 60
  static const zoneCyber = '$_dir/zone_cyber.png'; // 76 x 58
  static const zoneAi = '$_dir/zone_ai.png'; // 70 x 53

  // -- promo carousel (213 x 300 each) ----------------------------------------

  static const promoGraphicDesign = '$_dir/promo_graphic_design.png';
  static const promoWebDev = '$_dir/promo_web_dev.png';
  static const promoGameDev = '$_dir/promo_game_dev.png';

  // -- Data and AI Lab ----------------------------------------------------------

  /// The whole yellow arch: dots, curve and sketched border (390 x 436).
  static const dataAiTexture = '$_dir/data_ai_texture.png';

  /// "DATA AND AI LAB" heading (204 x 31).
  static const dataAiTitle = '$_dir/data_ai_title.png';

  /// The AI chip on the left (87 x 86) and the laptop on the right (85 x 71).
  static const dataAiLeft = '$_dir/data_ai_left.png';
  static const dataAiRight = '$_dir/data_ai_right.png';

  static const labDataAnalysis = '$_dir/lab_data_analysis.png'; // 61 x 49
  static const labMachineLearning = '$_dir/lab_machine_learning.png'; // 53 x 56
  static const labDeepLearning = '$_dir/lab_deep_learning.png'; // 59 x 64
  static const labGenerativeAi = '$_dir/lab_generative_ai.png'; // 63 x 59
  static const labDataEngineering = '$_dir/lab_data_engineering.png'; // 59 x 59
  static const labBusinessAnalytics = '$_dir/lab_business_analytics.png'; // 64 x 75

  // -- career cards ------------------------------------------------------------

  /// Soft wave texture laid over both cards (179 x 154).
  static const careerTexture = '$_dir/career_texture.png';
  static const careerDesign = '$_dir/career_design.png'; // 100 x 94
  static const careerGame = '$_dir/career_game.png'; // 100 x 94

  // -- footer ------------------------------------------------------------------

  /// The campus illustration at the bottom (389 x 265).
  static const footerCampus = '$_dir/footer_campus.png';
}
