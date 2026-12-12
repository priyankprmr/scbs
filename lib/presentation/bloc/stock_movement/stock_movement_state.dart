import 'package:equatable/equatable.dart';

import '../../../data/models/stock_movement.dart';

sealed class StockMovementState extends Equatable {
  const StockMovementState();

  @override
  List<Object?> get props => [];
}

final class StockMovementInitial extends StockMovementState {
  const StockMovementInitial();
}

final class StockMovementLoading extends StockMovementState {
  const StockMovementLoading();
}

final class StockMovementLoaded extends StockMovementState {
  final List<StockMovement> movements;

  const StockMovementLoaded(this.movements);

  @override
  List<Object?> get props => [movements];
}

final class StockMovementError extends StockMovementState {
  final String message;

  const StockMovementError(this.message);

  @override
  List<Object?> get props => [message];
}
