import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../child/domain/entities/child.dart';
import '../../../child/domain/usecases/child_usecases.dart';
import '../../../pregnancy/domain/usecases/pregnancy_usecases.dart';
import '../../domain/usecases/get_dashboard_summary_usecase.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final GetDashboardSummaryUsecase getDashboardSummaryUsecase;
  final GetChildrenUsecase getChildrenUsecase;
  final GetActivePregnancyUsecase getActivePregnancyUsecase;

  HomeCubit({
    required this.getDashboardSummaryUsecase,
    required this.getChildrenUsecase,
    required this.getActivePregnancyUsecase,
  }) : super(HomeInitial());

  Future<void> loadDashboard() async {
    if (!isClosed) emit(HomeLoading());
    final summaryFuture = getDashboardSummaryUsecase();
    final childrenFuture = getChildrenUsecase();
    final pregnancyFuture = getActivePregnancyUsecase();

    final summaryResult = await summaryFuture;
    final childrenResult = await childrenFuture;
    final pregnancyResult = await pregnancyFuture;

    if (isClosed) return;

    summaryResult.fold(
      (failure) => emit(HomeFailure(failure.message)),
      (summary) {
        final children = childrenResult.fold((_) => <Child>[], (list) => list);
        final pregnancy = pregnancyResult.fold((_) => null, (value) => value);
        emit(HomeLoaded(summary, children, pregnancy));
      },
    );
  }
}
