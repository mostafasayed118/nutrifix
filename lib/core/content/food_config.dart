/// The single app-side configuration point for the USDA proxy Worker
/// (Phase 4, Part A).
///
/// The owner supplies the deployed Worker URL at build time:
///
/// ```text
/// flutter build apk --release \
///   --dart-define=USDA_PROXY_BASE_URL=https://nutrifix-usda-proxy.<account>.workers.dev
/// ```
///
/// The value is empty until then, which disables the USDA source gracefully:
/// food search keeps working over Open Food Facts only and no USDA request
/// is attempted. The USDA API key itself never appears in the app; it lives
/// only as the `USDA_API_KEY` secret on the Worker (see
/// `tools/usda-proxy/README.md`).
const String kUsdaProxyBaseUrl = String.fromEnvironment('USDA_PROXY_BASE_URL');
