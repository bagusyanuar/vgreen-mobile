/// Per-feature mock data source switches.
///
/// Set a feature flag to `false` once its backend endpoint is ready.
abstract final class MockFlags {
  static const bool auth = false;
  static const bool stations = false;
  static const bool dashboard = false;
  static const bool monitoring = false;
}
