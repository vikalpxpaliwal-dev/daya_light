import 'package:daya_light/core/errors/app_exception.dart';
import 'package:daya_light/features/inventory/domain/entities/inventory_entities.dart';
import 'package:daya_light/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class InventorySearchState extends Equatable {
  const InventorySearchState();

  @override
  List<Object?> get props => [];
}

class InventorySearchInitial extends InventorySearchState {
  const InventorySearchInitial();
}

class InventorySearchLoading extends InventorySearchState {
  const InventorySearchLoading();
}

class InventorySearchLoaded extends InventorySearchState {
  const InventorySearchLoaded(this.items);

  final List<InventoryItemEntity> items;

  @override
  List<Object?> get props => [items];
}

class InventorySearchEmpty extends InventorySearchState {
  const InventorySearchEmpty();
}

class InventorySearchError extends InventorySearchState {
  const InventorySearchError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class InventorySearchCubit extends Cubit<InventorySearchState> {
  InventorySearchCubit(this._repository)
      : super(const InventorySearchInitial());

  final InventoryRepository _repository;

  Future<void> search({
    String? query,
    String? status,
    String? location,
    String? rackId,
    String? modelNo,
    String? category,
  }) async {
    emit(const InventorySearchLoading());
    try {
      final items = await _repository.searchInventory(
        query: query,
        status: status,
        location: location,
        rackId: rackId,
        modelNo: modelNo,
        category: category,
      );
      if (items.isEmpty) {
        emit(const InventorySearchEmpty());
      } else {
        emit(InventorySearchLoaded(items));
      }
    } on AppException catch (e) {
      emit(InventorySearchError(e.message));
    } catch (_) {
      emit(const InventorySearchError('Unable to load inventory items.'));
    }
  }
}
