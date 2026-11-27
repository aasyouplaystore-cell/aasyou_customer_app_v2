import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aasyou/screens/address_list_page/repo/check_delivery_zone_repo.dart';
import 'package:aasyou/config/app_locales.dart';

part 'check_delivery_zone_event.dart';
part 'check_delivery_zone_state.dart';

class CheckDeliveryZoneBloc extends Bloc<CheckDeliveryZoneEvent, CheckDeliveryZoneState> {
  CheckDeliveryZoneBloc() : super(CheckDeliveryZoneInitial()) {
    on<CheckDeliveryZoneRequest>(_onCheckDeliveryZoneRequest);
  }

  Future<void> _onCheckDeliveryZoneRequest(CheckDeliveryZoneRequest event, Emitter<CheckDeliveryZoneState> emit) async {
    emit(CheckDeliveryZoneProgress());
    try{
      final response = await CheckDeliveryZoneRepository().checkDeliveryZone(
        latitude: event.latitude,
        longitude: event.longitude
      );

      if(response.first.success!){
        if(response.first.data!.isDeliverable!) {
          emit(CheckDeliveryZoneSuccess(message: response.first.message ?? AppLocales.current.deliveryNotAvailableAtThisLocation));
        } else {
          emit(CheckDeliveryZoneFailure(error: response.first.message ?? AppLocales.current.deliveryNotAvailableAtThisLocation));
        }
      }
    }catch(e){
      emit(CheckDeliveryZoneFailure(error: e.toString()));
    }
  }
}
