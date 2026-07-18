/// Assert helper documenting the no-setState rule.
void assertNoSetState() {
  assert(() {
    // UI must use BlocBuilder / BlocSelector / BlocListener only.
    return true;
  }());
}
