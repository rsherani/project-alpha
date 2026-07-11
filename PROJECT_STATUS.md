# Project Alpha Status

Audit date: 2026-07-11
Branch: `codex/live-ai-decision-engine`

## Existing Screens

- `lib/main.dart` - app entry point; launches `NavigationPage`.
- `lib/app/navigation_page.dart` - bottom navigation for Home, Portfolio, News, AI, and Settings.
- `lib/app/home_page.dart` - dashboard/home screen.
- `lib/screens/portfolio_page.dart` - live crypto market portfolio tab.
- `lib/screens/news_page.dart` - crypto news screen.
- `lib/screens/ai_page.dart` - AI dashboard screen.
- `lib/screens/settings_page.dart` - settings screen.
- `lib/screens/watchlist_page.dart` - watchlist screen, present but not in main navigation.
- `lib/screens/profile_page.dart` - profile screen, present but not in main navigation.
- `lib/screens/notification_page.dart` - notifications screen, present but not in main navigation.
- `lib/screens/project_alpha_service.dart` - service-like file currently located in the screens folder.

## Existing Widgets

- `ai_score_card.dart`
- `alpha_brain_card.dart`
- `alpha_card.dart`
- `best_opportunity_card.dart`
- `bitcoin_cycle_card.dart`
- `dashboard_header.dart`
- `fear_greed_card.dart`
- `indicator_card.dart`
- `live_market_card.dart`
- `loading_widget.dart`
- `market_mood_card.dart`
- `market_summary_card.dart`
- `market_tile.dart`
- `mvrv_card.dart`
- `news_card.dart`
- `portfolio_card.dart`
- `portfolio_chart.dart`
- `reserve_risk_card.dart`
- `risk_radar_card.dart`
- `signal_card.dart`
- `smart_money_card.dart`
- `watchlist_card.dart`
- `world_direction_card.dart`

## Existing Services

- `ai_engine_service.dart`
- `ai_master_service.dart`
- `ai_score_service.dart`
- `alpha_brain_service.dart`
- `alpha_controller_service.dart`
- `altseason_service.dart`
- `analytics_service.dart`
- `api_service.dart`
- `auth_service.dart`
- `bitcoin_cycle_service.dart`
- `btc_dominance_service.dart`
- `cache_service.dart`
- `crypto_service.dart`
- `dca_service.dart`
- `decision_engine_service.dart`
- `fear_greed_service.dart`
- `firebase_service.dart`
- `logger_service.dart`
- `market_analysis_service.dart`
- `market_cycle_service.dart`
- `market_mood_service.dart`
- `market_service.dart`
- `mvrv_service.dart`
- `network_service.dart`
- `news_service.dart`
- `notification_service.dart`
- `portfolio_ai_service.dart`
- `portfolio_service.dart`
- `preferences_service.dart`
- `profit_booking_service.dart`
- `reserve_risk_service.dart`
- `risk_management_service.dart`
- `sentiment_service.dart`
- `sip_strategy_service.dart`
- `smart_money_service.dart`
- `storage_service.dart`
- `whale_tracker_service.dart`
- `world_direction_service.dart`

## Existing Models

- `ai_score_model.dart`
- `coin_model.dart`
- `news_model.dart`
- `portfolio_model.dart`

## Working Features

- Bottom navigation is preserved for Home, Portfolio, News, AI, and Settings.
- Home dashboard loads the existing dashboard cards.
- Portfolio tab keeps the live crypto market flow through `CryptoService`.
- News page keeps the existing `NewsService` and `NewsCard` flow, now using public RSS-backed crypto news sources with fallback.
- News page includes loading, error, retry, and empty-state handling.
- AI page now uses the existing AI/market intelligence cards without creating duplicates and loads a unified live AI decision result.
- Settings page opens as a simple settings list.
- Portfolio services for investment, current value, profit/loss, ROI, and DCA allocation are preserved.
- Live crypto price service is preserved and still uses CoinGecko market data.

## Duplicate Files

- `lib/core/theme/app_theme.dart` and `lib/utils/app_theme.dart` both define `AppTheme`.
- `lib/core/theme/app_colors.dart` and `lib/utils/app_colors.dart` both define `AppColors`.
- `lib/main.dart` defines `ProjectAlpha`, while `lib/app/app.dart` defines a separate `ProjectAlphaApp`; only `ProjectAlpha` is currently used by `main.dart`.
- The previous duplicate/confused `ReserveRiskService` implementation inside `risk_management_service.dart` was fixed by making that file define `RiskManagementService`.

## Unused Or Not Currently Reachable From Main Navigation

These files are present but are not reached from `lib/main.dart` through the current Home, Portfolio, News, AI, and Settings navigation path. They may be planned features, so they were not deleted.

- `lib/app/app.dart`
- `lib/app/app_config.dart`
- `lib/app/app_initializer.dart`
- `lib/core/theme/app_colors.dart`
- `lib/core/theme/app_theme.dart`
- `lib/screens/notification_page.dart`
- `lib/screens/profile_page.dart`
- `lib/screens/watchlist_page.dart`
- `lib/services/ai_engine_service.dart`
- `lib/services/alpha_controller_service.dart`
- `lib/services/analytics_service.dart`
- `lib/services/api_service.dart`
- `lib/services/auth_service.dart`
- `lib/services/cache_service.dart`
- `lib/services/dca_service.dart`
- `lib/services/firebase_service.dart`
- `lib/services/logger_service.dart`
- `lib/services/network_service.dart`
- `lib/services/notification_service.dart`
- `lib/services/preferences_service.dart`
- `lib/services/sip_strategy_service.dart`
- `lib/services/storage_service.dart`
- `lib/utils/app_colors.dart`
- `lib/utils/app_theme.dart`
- `lib/utils/constants.dart`
- `lib/utils/formatter.dart`
- `lib/utils/helpers.dart`
- `lib/widgets/indicator_card.dart`
- `lib/widgets/live_market_card.dart`
- `lib/widgets/loading_widget.dart`
- `lib/widgets/market_summary_card.dart`
- `lib/widgets/market_tile.dart`
- `lib/widgets/portfolio_card.dart`
- `lib/widgets/portfolio_chart.dart`
- `lib/widgets/signal_card.dart`
- `lib/widgets/watchlist_card.dart`

## Broken Imports

Fixed:

- `lib/screens/project_alpha_service.dart` imported service files as if they were in the same folder.
- `lib/services/alpha_controller_service.dart` imported `project_alpha_service.dart` from the wrong folder.
- `lib/widgets/alpha_brain_card.dart` imported `project_alpha_service.dart` from the wrong folder.

Current status:

- `flutter analyze` reports no broken imports.

## Compilation Errors

Fixed:

- Missing `AiScoreService.score`, `fearGreed`, `btcDominance`, `altSeason`, and `refresh`.
- Missing `ReserveRiskService.value`.
- Missing `RiskManagementService` class.
- `LiveMarketCard` expected `List<Map<String, dynamic>>` but `CryptoService.getMarketData()` returns `List<CoinModel>`.

Current status:

- `flutter analyze` passes with no issues.
- `flutter test` passes.
- Chrome verification passes for News: the News tab displays real crypto news items from the public RSS-backed feed.
- Chrome verification passes for AI: the AI tab displays the unified live AI score, source rows, estimated metric labels, and reused AI cards.

## News Source Result

Fixed:

- Replaced the unauthorized CryptoCompare news endpoint with public RSS-backed crypto news sources that do not require an API key.
- Primary source: Cointelegraph RSS through `api.rss2json.com`.
- Fallback sources: CoinDesk RSS and Decrypt RSS through `api.rss2json.com`.
- Added visible loading, error, retry, and empty states to the existing News page.
- Preserved the existing `NewsPage`, `NewsService`, `NewsModel`, and `NewsCard` structure without duplicate files.

Current status:

- News page opens in Chrome and displays real news article cards.

## Live AI Decision Engine Result

Built:

- Extended the existing `DecisionEngineService` into the unified live AI decision engine.
- Reused existing AI cards and connected the AI page to one `AiDecisionResult`.
- Added loading, retry, error, cached-data, and offline fallback handling to the AI page.
- Added source names and last updated timestamps for live AI inputs.
- Added focused tests for final AI score and BUY/HOLD/WAIT/REDUCE RISK signal calculation.

Live public sources used:

- CoinGecko Markets: BTC, ETH, BNB, and CAKE live prices plus 24-hour price change.
- Alternative.me: Fear & Greed Index.
- CoinGecko Global: Bitcoin dominance and overall crypto market trend.

Estimated or unavailable metrics:

- Smart Money View is a Project Alpha model estimate based on public market data, not institutional order-flow data.
- Bitcoin Cycle View is a Project Alpha model estimate based on live market trend, BTC change, and sentiment.
- MVRV is shown as an estimated model value, not live on-chain MVRV data.
- Reserve Risk is shown as an estimated model value, not live Reserve Risk data.

Current status:

- `flutter pub get` passes.
- `flutter analyze` passes with no issues.
- `flutter test` passes with 4 tests.
- Chrome verification passes for Home, Portfolio, News, AI, and Settings.

## Recommended Next Steps

- Decide whether `ProjectAlphaService` should be moved from `lib/screens` to `lib/services` in a future cleanup.
- Choose one theme/color location: either `lib/core/theme` or `lib/utils`.
- Decide whether Watchlist, Profile, and Notifications should be added to navigation or kept as future screens.
- Add widget tests for bottom navigation tabs.
- Broaden tests for risk management, portfolio calculations, and DCA allocation.
- Add user-friendly empty/error states for Portfolio network failures.
