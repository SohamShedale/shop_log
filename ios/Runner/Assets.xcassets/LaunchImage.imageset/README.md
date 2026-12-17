# ShopLog

ShopLog is a Flutter app for field agents who visit small shops throughout the day. It is intended to make visit logging dependable when the agent has little or no network coverage.

Agents should be able to record a shop name, an outcome, and a note; review today's visits; and see whether each visit has synced. Visits are stored on the phone so they remain available after restarting the app. A fake endpoint or local stub handles sync, with retries for failed attempts.

The product is planned around two screens: today's visits and a form for logging a visit. Shop-front photos and automated sync/retry tests are stretch goals. This asset folder's name is from the Flutter template; this README documents the ShopLog project and does not change the launch image assets.
