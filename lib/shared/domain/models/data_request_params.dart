class DataRequestParams<T> {
  final int page;
  final int limit;
  final String? sortBy;
  final String? sortDirection;
  final T? filter;

  DataRequestParams({
    this.page = 0,
    this.limit = 10,
    this.sortBy = 'createdAt',
    this.sortDirection = 'desc',
    this.filter,
  });
}
