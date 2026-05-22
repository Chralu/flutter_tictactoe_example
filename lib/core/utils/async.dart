extension FutureX<I> on Future<Iterable<I>> {
  Future<Iterable<V>> map<V>(V Function(I) map) async => (await this).map(map);
}

extension StreamX<T> on Stream<T?> {
  Stream<T> get whereNotNull => where((o) => o != null).cast<T>();
}
