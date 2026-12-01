import '../../../stock/domain/entities/stock.dart';
import '../../../stock/domain/repositories/stock_repository.dart';
import '../../domain/entities/dashboard_summary.dart';

class HomeRemoteDatasource {
  final StockRepository stockRepository;

  HomeRemoteDatasource(this.stockRepository);

  Future<DashboardSummary> getDashboardSummary() async {
    final allStocksResult = await stockRepository.getStocks();

    return allStocksResult.fold(
      (failure) => throw Exception(failure.message),
      (allStocks) {
        final expiringStocks = allStocks
            .where((s) => s.status == StockStatus.expiring)
            .toList();
        final expiredStocks = allStocks
            .where((s) => s.status == StockStatus.expired)
            .toList();
        final criticalItems = [...expiringStocks, ...expiredStocks];
        final sorted = [...allStocks]..sort((a, b) => b.id.compareTo(a.id));
        final recentStocks = sorted.take(4).toList();
        return DashboardSummary(
          totalStocks: allStocks.length,
          expiringCount: expiringStocks.length,
          expiredCount: expiredStocks.length,
          criticalItems: criticalItems,
          recentStocks: recentStocks,
        );
      },
    );
  }
}
