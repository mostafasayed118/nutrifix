/// Legacy no-op kept for the hosts that still call it.
///
/// Every screen reads its dependencies from the Riverpod container (see
/// `registerAccountDataScopes`); the GetX container no longer exists and
/// nothing needs registering here. The call sites stay until a separate
/// cleanup removes them.
void registerAppDependencies() {}
