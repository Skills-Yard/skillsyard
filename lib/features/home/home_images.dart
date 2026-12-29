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

  // -- category pages: header picture (390 wide), 28 px line icons -----------

  static const headerCode = '$_dir/header_code.jpg';
  static const headerData = '$_dir/header_data.jpg';
  static const headerDataStar = '$_dir/header_data_star.png'; // 82 x 56
  static const headerMarketing = '$_dir/header_marketing.jpg';
  static const headerDesign = '$_dir/header_design.jpg';

  static const iconAll = '$_dir/ic_all.png';
  static const iconCode = '$_dir/ic_code.png';
  static const iconData = '$_dir/ic_data.png';
  static const iconMarketing = '$_dir/ic_marketing.png';
  static const iconDesign = '$_dir/ic_design.png';
  static const iconBell = '$_dir/ic_bell.png';
  static const iconFilter = '$_dir/ic_filter.png';
  static const iconSearch = '$_dir/ic_search.png';

  // -- category tiles: background (tile size) + picture ----------------------

  static const tileCodeBg = '$_dir/tile_code_bg.jpg'; // 115 x 116
  static const tileCode = '$_dir/tile_full_stack.png'; // 56 x 62
  static const tileDataBg = '$_dir/tile_data_bg.jpg'; // 115 x 116
  static const tileData = '$_dir/tile_data_science.png'; // 71 x 65
  static const tileMarketingBg = '$_dir/tile_marketing_green_bg.jpg'; // 115 x 116
  static const tileMarketing = '$_dir/tile_marketing.png'; // 57 x 60
  static const tileDesignBg = '$_dir/tile_design_bg.jpg'; // 176 x 85
  static const tileDesign = topicGraphic;
  static const tileSaleBg = '$_dir/tile_sale_lime_bg.jpg'; // 174 x 85
  static const tileSale = '$_dir/tile_sale.png'; // 53 x 61

  // -- course banners (the person on the right, 185 x 216) -------------------

  static const bannerCrowd = 'assets/images/home_banner_crowd.png';
  static const bannerMust = 'assets/images/home_banner_must.png';
  static const bannerFresh = '$_dir/banner_fresh.png';

  /// The right side of the category pages' banners, person and background
  /// (198 x 218). It fades out on the left, into the banner's gradient.
  static const bannerCode1 = '$_dir/banner_c1.png';
  static const bannerCode3 = '$_dir/banner_c3.png';
  static const bannerData1 = '$_dir/banner_t1.png';
  static const bannerData2 = '$_dir/banner_t2.png';
  static const bannerMarketing1 = '$_dir/banner_m1.png';
  static const bannerMarketing2 = '$_dir/banner_m2.png';
  static const bannerDesign1 = '$_dir/banner_d1.png';
  static const bannerDesign2 = '$_dir/banner_d2.png';
  static const bannerDesign3 = '$_dir/banner_d3.png';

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

  // -- marketing and design topics --------------------------------------------

  static const topicContent = '$_dir/topic_content.png'; // 77 x 41
  static const topicPerformance = '$_dir/topic_performance.png'; // 64 x 41
  static const topicBrand = '$_dir/topic_brand.png'; // 68 x 44
  static const topicGraphicBg = '$_dir/topic_graphic_bg.jpg'; // 236 x 116
  static const topicGraphic = '$_dir/topic_graphic.png'; // 84 x 50
  static const topic3dBg = '$_dir/topic_3d_bg.jpg'; // 116 x 116
  static const topic3d = '$_dir/topic_3d.png'; // 76 x 58
  static const topicMotionBg = '$_dir/topic_motion_bg.jpg'; // 116 x 116
  static const topicMotion = '$_dir/topic_motion.png'; // 58 x 48
  static const topicUiUxBg = '$_dir/topic_uiux_bg.jpg'; // 236 x 116
  static const topicUiUx = '$_dir/topic_uiux.png'; // 72 x 50

  // -- career cards ------------------------------------------------------------

  /// Soft wave texture laid over both cards (179 x 154).
  static const careerTexture = '$_dir/career_texture.png';
  static const careerDesign = '$_dir/career_design.png'; // 100 x 94
  static const careerGame = '$_dir/career_game.png'; // 100 x 94

  // -- footer ------------------------------------------------------------------

  /// The campus illustration at the bottom (389 x 265).
  static const footerCampus = '$_dir/footer_campus.png';
}
