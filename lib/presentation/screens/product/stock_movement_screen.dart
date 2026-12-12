import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/inventory_types.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/product.dart';
import '../../../data/models/stock_movement.dart';
import '../../../data/repositories/stock_movement_repository.dart';
import '../../bloc/stock_movement/stock_movement_cubit.dart';
import '../../bloc/stock_movement/stock_movement_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_indicator.dart';

class StockMovementScreen extends StatelessWidget {
  final Product product;

  const StockMovementScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          StockMovementCubit(context.read<StockMovementRepository>())
            ..loadForProduct(product.id),
      child: Scaffold(
        appBar: AppBar(title: Text('Stock History · ${product.name}')),
        body: BlocBuilder<StockMovementCubit, StockMovementState>(
          builder: (context, state) {
            if (state is StockMovementLoading) {
              return const LoadingIndicator();
            }
            if (state is StockMovementError) {
              return Center(child: Text(state.message));
            }
            if (state is StockMovementLoaded) {
              if (state.movements.isEmpty) {
                return const EmptyState(
                  icon: Icons.swap_vert,
                  message: 'No stock movements yet',
                );
              }
              return ListView.builder(
                itemCount: state.movements.length,
                itemBuilder: (context, index) {
                  return _MovementTile(movement: state.movements[index]);
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _MovementTile extends StatelessWidget {
  final StockMovement movement;

  const _MovementTile({required this.movement});

  @override
  Widget build(BuildContext context) {
    final isIncoming = movement.isIncoming;
    final color = isIncoming ? Colors.green.shade700 : Colors.red.shade700;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(
          isIncoming ? Icons.arrow_downward : Icons.arrow_upward,
          color: color,
        ),
      ),
      title: Text(StockMovementType.label(movement.type)),
      subtitle: Text(
        [
          formatDateTime(movement.date),
          if (movement.note.isNotEmpty) movement.note,
        ].join(' · '),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${isIncoming ? '+' : ''}${movement.delta}',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
          Text('Balance: ${movement.stockAfter}'),
        ],
      ),
    );
  }
}
