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

class PageListResponseDto<T> {
  final List<T> data;
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  PageListResponseDto({
    required this.data,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });
}

class PaginationQueryDto {
  final int page;
  final int limit;
  final String sortBy;
  final String direction;

  PaginationQueryDto({
    this.page = 1,
    this.limit = 10,
    this.sortBy = 'createdAt',
    this.direction = 'desc',
  });
}

class PairsPaginatedQueryDto {
  final String brokerMarket;
  final PaginationQueryDto paginationQueryDto;

  PairsPaginatedQueryDto({
    required this.brokerMarket,
    required this.paginationQueryDto,
  });
}

class PairSearchQueryDto extends PaginationQueryDto {
  final String? q;
  final String? brokerMarketType;

  PairSearchQueryDto({
    this.q,
    this.brokerMarketType,
    int page = 1,
    int limit = 10,
    String sortBy = 'createdAt',
    String direction = 'desc',
  }) : super(
          page: page,
          limit: limit,
          sortBy: sortBy,
          direction: direction,
        );
}
