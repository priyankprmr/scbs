import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/stock_movement_repository.dart';
import 'stock_movement_state.dart';

class StockMovementCubit extends Cubit<StockMovementState> {
  final StockMovementRepository _repository;

  StockMovementCubit(this._repository) : super(const StockMovementInitial());

  void loadForProduct(String productId) {
    emit(const StockMovementLoading());
    try {
      emit(StockMovementLoaded(_repository.getByProduct(productId)));
    } catch (e) {
      emit(StockMovementError(e.toString()));
    }
  }
}
