# Project Alpha Status

Audit date: 2026-07-11
Branch: `codex/portfolio-dca-engine`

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

- **1. Premium Home Dashboard**: Complete 🟢
  - Modern Material 3 UI (Done)
  - Overall Market Mood (Done)
  - AI Conclusion (Done)
  - Smart Money View (Done)
  - Bitcoin Cycle (Done)
  - Risk Radar (Done)
  - Best Opportunity (Done)
  - Live Market Snapshot (Done)
  - Fear & Greed (Done)
  - BTC Dominance (Done)
  - News Intelligence Summary (Done)
  - Portfolio Performance Summary (Done)
  - Quick Actions Menu (Done)
  - Data Source Health Indicator (Done)
  - Alerts Preview (Done)
  - Dynamic responsive layout (Mobile/Tablet/Web) (Done)

- Smart Money View is a Project Alpha model estimate based on public market data, not institutional order-flow data.
- Bitcoin Cycle View is a Project Alpha model estimate based on live market trend, BTC change, and sentiment.
- MVRV is shown as an estimated model value, not live on-chain MVRV data.
- Reserve Risk is shown as an estimated model value, not live Reserve Risk data.

Current status:

- `flutter pub get` passes.
- `flutter analyze` passes with no issues.
- `flutter test` passes with 4 tests.
- Chrome verification passes for Home, Portfolio, News, AI, and Settings.

## Portfolio/DCA Engine Result

Built:

- Upgraded the existing `lib/screens/portfolio_page.dart`; no duplicate Portfolio screen was created.
- Added Portfolio Summary, New DCA Entry, Coin-wise Holdings, Allocation Breakdown, DCA Transaction History, Profit/Loss and ROI, and Average Price per coin sections.
- User inputs are limited to INR Deposit Amount and USDT Buy Price in INR.
- Fixed allocation is BTC 50%, ETH 30%, BNB 10%, and CAKE 10%.
- New DCA entries use live CoinGecko prices for BTC, ETH, BNB, and CAKE. Cached prices can be displayed, but new purchases are blocked unless status is Live.
- The page shows Live, Cached, or Unavailable price status, CoinGecko source name, and last updated time.
- Added validation for empty, zero, negative, invalid, and unavailable price inputs.
- Added duplicate-submit protection while saving.
- Added edit support using the transaction's saved verified price snapshot.
- Added delete support with a confirmation dialog; portfolio data is never silently deleted.
- Added persistent reload verification for DCA entries.

Storage method used:

- Reused and upgraded `lib/services/storage_service.dart`.
- Storage now uses `shared_preferences` with JSON encoding.
- DCA transactions are saved under `PortfolioService.dcaStorageKey`: `portfolio_dca_transactions_v1`.
- Cached live price snapshots are saved under `portfolio_price_cache_v1`.
- The existing storage API shape (`save`, `read`, `remove`, `clear`, `contains`) remains available, with `readAsync` added for persistent reads.

Calculation formulas:

- Total USDT Purchased = INR Deposit / USDT Buy Price in INR.
- Coin Allocated USDT = Total USDT Purchased * fixed allocation.
- Coin Quantity = Coin Allocated USDT / saved coin price snapshot.
- Coin Total Investment = sum of allocated USDT for that coin.
- Coin Total Quantity = sum of saved quantities for that coin.
- Average Buy Price = Coin Total Investment / Coin Total Quantity.
- Current Portfolio Value = Coin Total Quantity * Current Price.
- Profit/Loss = Current Portfolio Value - Total Investment.
- ROI % = Profit/Loss / Total Investment * 100.
- Current Allocation % = Coin Current Portfolio Value / Total Portfolio Value * 100.
- Total ROI % = Total Profit/Loss / Total USDT Purchased * 100.

Files changed for Portfolio/DCA functionality:

- `lib/models/portfolio_model.dart`
- `lib/screens/portfolio_page.dart`
- `lib/services/dca_service.dart`
- `lib/services/portfolio_service.dart`
- `lib/services/storage_service.dart`
- `lib/utils/formatter.dart`
- `pubspec.yaml`
- `pubspec.lock`
- `macos/Flutter/GeneratedPluginRegistrant.swift`
- `test/dca_portfolio_service_test.dart`

Branch cleanup:

- Unrelated formatter-only changes from the earlier full-project format pass were reverted.
- Final branch changes are limited to Portfolio/DCA code, required storage dependency files, tests, and this status document.

Tests added:

- INR to USDT calculation.
- 50/30/10/10 allocation.
- Coin quantity calculation.
- Average buy price.
- Portfolio value.
- Profit/Loss.
- ROI %.
- Multiple DCA transaction aggregation.
- Edit/delete transaction calculations.
- Invalid input and unavailable price handling.

Current status:

- `dart format` on necessary changed Dart files passes.
- `flutter pub get` passes.
- `flutter analyze` passes with no issues.
- `flutter test` passes with 11 tests.
- `flutter build web` passes.
- `flutter run -d chrome --web-port=7357` launched and attached to the Chrome web device.
- Browser verification on the served production web build passed for Home, Portfolio, News, AI, and Settings.
- Portfolio verification passed for live price status, DCA entry save, allocation preview, totals update, holdings update, history row, edit, delete confirmation, delete recalculation, and reload persistence.

Remaining limitations:

- Automated browser control in this environment can inspect only the Codex in-app browser, not the spawned Chrome window. The Chrome device run was confirmed from Flutter logs; interaction verification was performed against the built web app served locally from the same final code.
- Current portfolio values are denominated in USDT while total deposited capital is also shown in INR.
- Historical edits keep the original verified price snapshot instead of replacing it with a new live market snapshot.

## Profit Booking + Exit Strategy Engine Result

Built on branch: `codex/profit-booking-exit-engine`

Built:

- Reused the existing Portfolio page and added Exit Strategy Summary, Current Exit Signal, Portfolio Risk Meter, Coin-wise Exit Recommendations, Suggested Sell Quantities, Profit Booking Calculator, Realized Profit Summary, Profit Booking History, Remaining Holdings, and Next Exit Target sections.
- Reused the existing `ProfitBookingService` instead of creating a duplicate exit service.
- Added manual profit-booking transactions with confirmation before save. The app never executes or stores an automatic sell from advisory suggestions.
- Added edit and delete support for profit-booking transactions. Delete uses confirmation and never modifies DCA entries silently.
- Added configurable profit-booking stage percentages in the existing Settings page.
- Reused existing live CoinGecko portfolio prices and existing AI decision inputs where available.
- Exit source rows clearly label Live, Cached, Estimated, and Unavailable inputs. Smart Money, Bitcoin Cycle, MVRV, and Reserve Risk are marked as model estimates when no reliable live source is connected.
- Preserved the existing Portfolio/DCA engine, bottom navigation, dark Project Alpha UI, and persistent shared-preferences JSON storage.

Storage method used:

- Reused `lib/services/storage_service.dart`.
- Profit booking transactions are stored as JSON under `ProfitBookingService.profitBookingStorageKey`: `portfolio_profit_booking_transactions_v1`.
- Profit booking settings are stored as JSON under `ProfitBookingService.exitSettingsStorageKey`: `portfolio_exit_settings_v1`.
- Existing DCA storage remains unchanged under `portfolio_dca_transactions_v1`.

Calculation formulas:

- Sell Value USDT = Quantity Sold * Sell Price.
- Sell Value INR = Sell Value USDT * USDT/INR Rate.
- Average Buy Cost = Quantity Sold * Average Buy Price Used.
- Realized Profit/Loss = Sell Value USDT - Average Buy Cost.
- Quantity Already Sold = sum of saved profit-booking quantities per coin.
- Remaining Quantity = Total DCA Quantity - Quantity Already Sold.
- Remaining Investment = Remaining Quantity * Average Buy Price.
- Remaining Current Value = Remaining Quantity * Current Price.
- Unrealized Profit/Loss = Remaining Current Value - Remaining Investment.
- Coin ROI % = Unrealized Profit/Loss / Remaining Investment * 100.
- Total Combined Profit = Realized Profit + Unrealized Profit.
- Portfolio ROI % = Total Combined Profit / Total USDT Purchased * 100.
- Current Allocation % = Remaining Coin Value / Remaining Portfolio Value * 100.

Signal logic:

- Base ROI stages use Settings values with defaults: below 20% HOLD, 20% to 40% WATCH, 40% to 75% sell 10%, 75% to 120% sell 15%, 120% to 200% sell 20%, above 200% sell 25%.
- Risk adjustment uses Portfolio ROI, max coin ROI, AI Score, Fear & Greed, BTC dominance, market trend score, Bitcoin Cycle estimate, Smart Money estimate, and allocation deviation.
- Supported signals are HOLD, WATCH, PARTIAL SELL, STRONG PROFIT BOOKING, REDUCE RISK, and EXIT.
- Severe risk pressure with available profit escalates to EXIT, but all outputs remain advisory and require manual confirmation.
- Every signal includes a short Hindi/Hinglish explanation.

Files changed for Profit Booking/Exit functionality:

- `lib/models/portfolio_model.dart`
- `lib/screens/portfolio_page.dart`
- `lib/screens/settings_page.dart`
- `lib/services/profit_booking_service.dart`
- `test/profit_booking_service_test.dart`
- `PROJECT_STATUS.md`

Tests added:

- Realized profit calculation.
- Remaining quantity calculation.
- Partial sell calculation.
- Multiple sell transaction aggregation.
- Edit transaction recalculation.
- Delete transaction recalculation.
- Oversell prevention.
- ROI-based stage calculation.
- Risk-adjusted signal calculation.
- Suggested sell percentage.
- Remaining portfolio value.
- Invalid input handling.
- Persistent JSON serialization/deserialization.
- No automatic sell execution.

Current status:

- `dart format` on mission-related Dart files passes.
- `flutter analyze` passes with no issues.
- `flutter test` passes with 25 tests.
- `flutter run -d chrome` launched and attached to Chrome at `http://localhost:53609`.
- Chrome smoke verification confirmed the Project Alpha app title through Chrome DevTools Protocol, sent bottom-navigation clicks for Home, Portfolio, News, AI, Settings, and back to Portfolio, and runtime logs showed no assertions or exceptions.
- Network-free tests verify profit-booking calculation, manual-save transaction models, edit/delete recalculation, oversell prevention, settings-driven stages, JSON persistence, and advisory-only behavior.

Remaining limitations:

- Automated screenshot capture from the Flutter Chrome canvas was unstable in this sandbox, so the Chrome pass used DevTools title/navigation smoke checks plus runtime log scans.
- Profit booking is advisory only; the user must manually sell externally and then save the transaction.
- MVRV, Reserve Risk, Smart Money, and Bitcoin Cycle remain Project Alpha model estimates unless a reliable live source is connected later.

## Reports + Analytics Dashboard Result

Built on branch: `codex/reports-analytics-dashboard`

Built:

- Added a new Reports tab to the existing bottom navigation between Portfolio and News.
- Reused the existing DCA transactions, profit-booking transactions, fixed allocation model, storage keys, formatter, theme colors, AI decision engine, CoinGecko market data, and profit-booking exit logic.
- Upgraded the existing `AnalyticsService` into the shared Reports calculation layer while preserving its existing event logging API.
- Added a complete Reports + Analytics screen with Executive Summary, Portfolio Growth Chart, Monthly DCA Performance, Coin Performance, Allocation Analytics, Profit Booking Analytics, DCA History Analytics, AI + Risk Summary, Best/Worst Performance, and Export-ready Summary.
- Added All Time, 1 Month, 3 Months, 6 Months, 1 Year, and Custom date range filters. The selected filter is applied consistently to DCA entries, sell entries, cards, tables, and charts.
- Added empty, insufficient-data, unavailable-price, live, cached, estimated, and planned states.
- Export is shown as planned only. No fake PDF or Excel buttons were added.
- No automatic trading, selling, or rebalancing action is performed.

Chart approach:

- No new chart dependency was added.
- Portfolio Growth uses a custom Flutter `CustomPainter`.
- Monthly DCA trend uses a lightweight custom bar painter.
- Historical chart points are based only on stored DCA price snapshots and are labeled Estimated.
- Latest current-value calculations use verified Live or Cached prices when available.
- If current prices are unavailable, Reports does not present fake current portfolio value, unrealized profit, ROI, or current allocation values.

Analytics formulas:

- Total INR invested = sum of filtered DCA INR deposits.
- Total USDT purchased = sum of filtered DCA total USDT.
- Current portfolio value = remaining filtered holdings quantity * verified current price.
- Realized profit = sum of filtered profit-booking realized profit/loss.
- Unrealized profit = remaining current value - remaining cost basis.
- Total combined profit = realized profit + unrealized profit.
- Portfolio ROI % = total combined profit / filtered total USDT purchased * 100.
- Coin total invested = sum of DCA allocated USDT for that coin.
- Coin average buy price = total invested / total quantity.
- Coin remaining quantity = total DCA quantity - manually recorded sold quantity.
- Coin ROI % = (realized profit + unrealized profit) / coin total invested * 100.
- Current allocation % = coin current value / total current value * 100.
- Allocation difference = current allocation % - fixed target allocation %.
- Monthly DCA value = month transactions valued using the latest stored DCA price snapshot for that month, labeled Estimated.
- Average DCA interval = average day gap between sorted DCA entry dates.

Storage and data sources:

- DCA data: `PortfolioService.dcaStorageKey`, `portfolio_dca_transactions_v1`.
- Profit-booking data: `ProfitBookingService.profitBookingStorageKey`, `portfolio_profit_booking_transactions_v1`.
- Price cache: `PortfolioService.priceCacheKey`, `portfolio_price_cache_v1`.
- Live/cached price source: CoinGecko Markets through the existing `CryptoService`.
- AI/risk source: existing `DecisionEngineService` and `ProfitBookingService`.

Files changed for Reports functionality:

- `lib/app/navigation_page.dart`
- `lib/screens/portfolio_page.dart`
- `lib/screens/reports_page.dart`
- `lib/services/analytics_service.dart`
- `lib/services/portfolio_service.dart`
- `test/reports_analytics_service_test.dart`
- `PROJECT_STATUS.md`

Tests added:

- Total investment aggregation.
- Current portfolio value.
- Realized profit aggregation.
- Unrealized profit aggregation.
- Total combined profit.
- ROI calculation.
- Monthly DCA grouping.
- Coin-wise performance.
- Allocation percentage.
- Target allocation difference.
- Best/worst coin calculation.
- Date range filtering.
- Average deposit calculation.
- Average DCA interval.
- Profit-booking analytics.
- Empty portfolio handling.
- Missing current price handling.
- JSON data compatibility.
- No fake-data fallback.
- No automatic trading action.
- Export summary marked planned with no fake export action.

Current status:

- `dart format` on mission-related Dart files was run through the Flutter SDK Dart binary with a project-local `APPDATA` workaround. The formatter reported success for the changed files, while also warning that it could not read the global `flutter_lints` cache file under `AppData\Local`.
- `flutter analyze` passes with no issues.
- `flutter test` passes with 46 tests.
- `flutter build web` passes.
- Chrome was launched once to the local Reports build URL as requested.
- The Flutter debug web-server path crashed inside Flutter DWDS startup before serving the app, so verification used a production web build served locally instead.
- The controlled in-app browser could not open localhost URLs in this sandbox (`ERR_BLOCKED_BY_CLIENT` for `localhost`/`127.0.0.1`), so automated click-through verification of the Chrome tab could not be completed here.
- The local production build server returned HTTP 200 after the static server path handling was corrected.

Remaining limitations:

- Browser interaction verification for Home, Portfolio/DCA, Profit Booking, Reports, News, AI, and Settings could not be completed through the automation surface because localhost navigation was blocked in the controlled browser and the launched Chrome window did not expose an inspectable title.
- Historical month-end values are not true external month-end market prices. They use stored DCA price snapshots and are labeled Estimated.
- Export is prepared as a clean summary view only; PDF/Excel generation remains planned.
- Scratch verification logs under `.codex_run` could not be cleaned automatically because the cleanup command was rejected by the approval layer.

## Recommended Next Steps

- Decide whether `ProjectAlphaService` should be moved from `lib/screens` to `lib/services` in a future cleanup.
- Choose one theme/color location: either `lib/core/theme` or `lib/utils`.
- Decide whether Watchlist, Profile, and Notifications should be added to navigation or kept as future screens.
- Add widget tests for bottom navigation tabs.
- Broaden tests for risk management, portfolio calculations, and DCA allocation.
- Add user-friendly empty/error states for Portfolio network failures.
