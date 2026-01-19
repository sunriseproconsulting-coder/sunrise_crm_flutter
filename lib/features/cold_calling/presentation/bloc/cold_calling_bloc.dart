import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/cold_calling_usecases.dart';
import 'cold_calling_event.dart';
import 'cold_calling_state.dart';

class ColdCallingBloc extends Bloc<ColdCallingEvent, ColdCallingState> {
  final GetColdCallingData getColdCallingData;
  final GetColdCallingDataById getColdCallingDataById;
  final CreateColdCallingData createColdCallingData;
  final UpdateColdCallingData updateColdCallingData;
  final DeleteColdCallingData deleteColdCallingData;
  final AssignColdCallingData assignColdCallingData;
  final BulkAssignColdCallingData bulkAssignColdCallingData;
  final LogColdCall logColdCall;
  final ConvertToLead convertToLead;
  final GetColdCallingStats getColdCallingStats;
  final GetSocieties getSocieties;
  final GetSocietyById getSocietyById;
  final CreateSociety createSociety;
  final DeleteSociety deleteSociety;
  final GetFlatOwners getFlatOwners;
  final CreateFlatOwner createFlatOwner;
  final DeleteFlatOwner deleteFlatOwner;
  final ImportFromSociety importFromSociety;

  ColdCallingBloc({
    required this.getColdCallingData,
    required this.getColdCallingDataById,
    required this.createColdCallingData,
    required this.updateColdCallingData,
    required this.deleteColdCallingData,
    required this.assignColdCallingData,
    required this.bulkAssignColdCallingData,
    required this.logColdCall,
    required this.convertToLead,
    required this.getColdCallingStats,
    required this.getSocieties,
    required this.getSocietyById,
    required this.createSociety,
    required this.deleteSociety,
    required this.getFlatOwners,
    required this.createFlatOwner,
    required this.deleteFlatOwner,
    required this.importFromSociety,
  }) : super(ColdCallingInitial()) {
    on<LoadColdCallingData>(_onLoadData);
    on<LoadColdCallingDataById>(_onLoadDataById);
    on<CreateColdCallingDataEvent>(_onCreateData);
    on<UpdateColdCallingDataEvent>(_onUpdateData);
    on<DeleteColdCallingDataEvent>(_onDeleteData);
    on<AssignColdCallingDataEvent>(_onAssign);
    on<BulkAssignEvent>(_onBulkAssign);
    on<LogCallEvent>(_onLogCall);
    on<ConvertToLeadEvent>(_onConvertToLead);
    on<LoadColdCallingStats>(_onLoadStats);
    on<LoadSocieties>(_onLoadSocieties);
    on<LoadSocietyById>(_onLoadSocietyById);
    on<CreateSocietyEvent>(_onCreateSociety);
    on<DeleteSocietyEvent>(_onDeleteSociety);
    on<LoadFlatOwners>(_onLoadFlatOwners);
    on<CreateFlatOwnerEvent>(_onCreateFlatOwner);
    on<DeleteFlatOwnerEvent>(_onDeleteFlatOwner);
    on<ImportFromSocietyEvent>(_onImportFromSociety);
  }

  Future<void> _onLoadData(
    LoadColdCallingData event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(ColdCallingDataLoading());
    final result = await getColdCallingData(event.filter);
    result.fold(
      (failure) => emit(ColdCallingDataError(failure.message)),
      (data) => emit(ColdCallingDataLoaded(data, event.filter)),
    );
  }

  Future<void> _onLoadDataById(
    LoadColdCallingDataById event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(ColdCallingDataDetailLoading());
    final result = await getColdCallingDataById(event.id);
    result.fold(
      (failure) => emit(ColdCallingDataDetailError(failure.message)),
      (data) => emit(ColdCallingDataDetailLoaded(data)),
    );
  }

  Future<void> _onCreateData(
    CreateColdCallingDataEvent event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(ColdCallingDataCreating());
    final result = await createColdCallingData(
      name: event.name,
      phone: event.phone,
      email: event.email,
      address: event.address,
      societyId: event.societyId,
      flatNumber: event.flatNumber,
    );
    result.fold(
      (failure) => emit(ColdCallingDataCreateError(failure.message)),
      (data) => emit(ColdCallingDataCreated(data)),
    );
  }

  Future<void> _onUpdateData(
    UpdateColdCallingDataEvent event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(ColdCallingDataUpdating());
    final result = await updateColdCallingData(
      id: event.id,
      name: event.name,
      phone: event.phone,
      email: event.email,
      address: event.address,
      societyId: event.societyId,
      flatNumber: event.flatNumber,
      status: event.status,
      remarks: event.remarks,
    );
    result.fold(
      (failure) => emit(ColdCallingDataUpdateError(failure.message)),
      (data) => emit(ColdCallingDataUpdated(data)),
    );
  }

  Future<void> _onDeleteData(
    DeleteColdCallingDataEvent event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(ColdCallingDataDeleting());
    final result = await deleteColdCallingData(event.id);
    result.fold(
      (failure) => emit(ColdCallingDataDeleteError(failure.message)),
      (_) => emit(ColdCallingDataDeleted(event.id)),
    );
  }

  Future<void> _onAssign(
    AssignColdCallingDataEvent event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(AssignmentLoading());
    final result = await assignColdCallingData(
      dataIds: event.dataIds,
      userId: event.userId,
    );
    result.fold(
      (failure) => emit(AssignmentError(failure.message)),
      (data) => emit(AssignmentComplete(data)),
    );
  }

  Future<void> _onBulkAssign(
    BulkAssignEvent event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(AssignmentLoading());
    final result = await bulkAssignColdCallingData(
      userId: event.userId,
      count: event.count,
      societyId: event.societyId,
      status: event.status,
    );
    result.fold(
      (failure) => emit(AssignmentError(failure.message)),
      (data) => emit(AssignmentComplete(data)),
    );
  }

  Future<void> _onLogCall(
    LogCallEvent event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(CallLogging());
    final result = await logColdCall(
      id: event.id,
      callOutcome: event.callOutcome,
      remarks: event.remarks,
    );
    result.fold(
      (failure) => emit(CallLogError(failure.message)),
      (data) => emit(CallLogged(data)),
    );
  }

  Future<void> _onConvertToLead(
    ConvertToLeadEvent event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(ConvertingToLead());
    final result = await convertToLead(event.id);
    result.fold(
      (failure) => emit(ConvertToLeadError(failure.message)),
      (data) => emit(ConvertedToLead(data)),
    );
  }

  Future<void> _onLoadStats(
    LoadColdCallingStats event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(ColdCallingStatsLoading());
    final result = await getColdCallingStats();
    result.fold(
      (failure) => emit(ColdCallingStatsError(failure.message)),
      (stats) => emit(ColdCallingStatsLoaded(stats)),
    );
  }

  Future<void> _onLoadSocieties(
    LoadSocieties event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(SocietiesLoading());
    final result = await getSocieties();
    result.fold(
      (failure) => emit(SocietiesError(failure.message)),
      (societies) => emit(SocietiesLoaded(societies)),
    );
  }

  Future<void> _onLoadSocietyById(
    LoadSocietyById event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(SocietyDetailLoading());
    final result = await getSocietyById(event.id);
    result.fold(
      (failure) => emit(SocietyDetailError(failure.message)),
      (society) => emit(SocietyDetailLoaded(society)),
    );
  }

  Future<void> _onCreateSociety(
    CreateSocietyEvent event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(SocietyCreating());
    final result = await createSociety(
      name: event.name,
      address: event.address,
      city: event.city,
      area: event.area,
      totalFlats: event.totalFlats,
      builderName: event.builderName,
      yearBuilt: event.yearBuilt,
      amenities: event.amenities,
    );
    result.fold(
      (failure) => emit(SocietyCreateError(failure.message)),
      (society) => emit(SocietyCreated(society)),
    );
  }

  Future<void> _onDeleteSociety(
    DeleteSocietyEvent event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(SocietyDeleting());
    final result = await deleteSociety(event.id);
    result.fold(
      (failure) => emit(SocietyDeleteError(failure.message)),
      (_) => emit(SocietyDeleted(event.id)),
    );
  }

  Future<void> _onLoadFlatOwners(
    LoadFlatOwners event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(FlatOwnersLoading());
    final result = await getFlatOwners(event.societyId);
    result.fold(
      (failure) => emit(FlatOwnersError(failure.message)),
      (owners) => emit(FlatOwnersLoaded(owners, event.societyId)),
    );
  }

  Future<void> _onCreateFlatOwner(
    CreateFlatOwnerEvent event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(FlatOwnerCreating());
    final result = await createFlatOwner(
      societyId: event.societyId,
      flatNumber: event.flatNumber,
      ownerName: event.ownerName,
      phone: event.phone,
      email: event.email,
      occupancyStatus: event.occupancyStatus,
    );
    result.fold(
      (failure) => emit(FlatOwnerCreateError(failure.message)),
      (owner) => emit(FlatOwnerCreated(owner)),
    );
  }

  Future<void> _onDeleteFlatOwner(
    DeleteFlatOwnerEvent event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(FlatOwnerDeleting());
    final result = await deleteFlatOwner(event.id);
    result.fold(
      (failure) => emit(FlatOwnerDeleteError(failure.message)),
      (_) => emit(FlatOwnerDeleted(event.id)),
    );
  }

  Future<void> _onImportFromSociety(
    ImportFromSocietyEvent event,
    Emitter<ColdCallingState> emit,
  ) async {
    emit(ImportingFromSociety());
    final result = await importFromSociety(event.societyId);
    result.fold(
      (failure) => emit(ImportFromSocietyError(failure.message)),
      (count) => emit(ImportedFromSociety(count)),
    );
  }
}
