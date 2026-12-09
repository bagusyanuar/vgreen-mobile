/// Per-feature mock data source switches.
///
/// Set a feature flag to `false` once its backend endpoint is ready.
abstract final class MockFlags {
  static const bool auth = true;
  static const bool dashboard = true;
}
