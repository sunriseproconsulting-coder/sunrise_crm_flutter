import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sunrise_crm/core/error/failures.dart';
import 'package:sunrise_crm/features/cold_calling/domain/entities/cold_calling.dart';
import 'package:sunrise_crm/features/cold_calling/domain/usecases/cold_calling_usecases.dart';
import 'package:sunrise_crm/features/cold_calling/presentation/bloc/cold_calling_bloc.dart';
import 'package:sunrise_crm/features/cold_calling/presentation/bloc/cold_calling_event.dart';
import 'package:sunrise_crm/features/cold_calling/presentation/bloc/cold_calling_state.dart';

class MockGetColdCallingData extends Mock implements GetColdCallingData {}
class MockGetColdCallingDataById extends Mock implements GetColdCallingDataById {}
class MockCreateColdCallingData extends Mock implements CreateColdCallingData {}
class MockUpdateColdCallingData extends Mock implements UpdateColdCallingData {}
class MockDeleteColdCallingData extends Mock implements DeleteColdCallingData {}
class MockAssignColdCallingData extends Mock implements AssignColdCallingData {}
class MockBulkAssignColdCallingData extends Mock implements BulkAssignColdCallingData {}
class MockLogColdCall extends Mock implements LogColdCall {}
class MockConvertToLead extends Mock implements ConvertToLead {}
class MockGetColdCallingStats extends Mock implements GetColdCallingStats {}
class MockGetSocieties extends Mock implements GetSocieties {}
class MockGetSocietyById extends Mock implements GetSocietyById {}
class MockCreateSociety extends Mock implements CreateSociety {}
class MockDeleteSociety extends Mock implements DeleteSociety {}
class MockGetFlatOwners extends Mock implements GetFlatOwners {}
class MockCreateFlatOwner extends Mock implements CreateFlatOwner {}
class MockDeleteFlatOwner extends Mock implements DeleteFlatOwner {}
class MockImportFromSociety extends Mock implements ImportFromSociety {}

void main() {
  late ColdCallingBloc bloc;
  late MockGetColdCallingData mockGetColdCallingData;
  late MockGetColdCallingDataById mockGetColdCallingDataById;
  late MockCreateColdCallingData mockCreateColdCallingData;
  late MockUpdateColdCallingData mockUpdateColdCallingData;
  late MockDeleteColdCallingData mockDeleteColdCallingData;
  late MockAssignColdCallingData mockAssignColdCallingData;
  late MockBulkAssignColdCallingData mockBulkAssignColdCallingData;
  late MockLogColdCall mockLogColdCall;
  late MockConvertToLead mockConvertToLead;
  late MockGetColdCallingStats mockGetColdCallingStats;
  late MockGetSocieties mockGetSocieties;
  late MockGetSocietyById mockGetSocietyById;
  late MockCreateSociety mockCreateSociety;
  late MockDeleteSociety mockDeleteSociety;
  late MockGetFlatOwners mockGetFlatOwners;
  late MockCreateFlatOwner mockCreateFlatOwner;
  late MockDeleteFlatOwner mockDeleteFlatOwner;
  late MockImportFromSociety mockImportFromSociety;

  setUp(() {
    mockGetColdCallingData = MockGetColdCallingData();
    mockGetColdCallingDataById = MockGetColdCallingDataById();
    mockCreateColdCallingData = MockCreateColdCallingData();
    mockUpdateColdCallingData = MockUpdateColdCallingData();
    mockDeleteColdCallingData = MockDeleteColdCallingData();
    mockAssignColdCallingData = MockAssignColdCallingData();
    mockBulkAssignColdCallingData = MockBulkAssignColdCallingData();
    mockLogColdCall = MockLogColdCall();
    mockConvertToLead = MockConvertToLead();
    mockGetColdCallingStats = MockGetColdCallingStats();
    mockGetSocieties = MockGetSocieties();
    mockGetSocietyById = MockGetSocietyById();
    mockCreateSociety = MockCreateSociety();
    mockDeleteSociety = MockDeleteSociety();
    mockGetFlatOwners = MockGetFlatOwners();
    mockCreateFlatOwner = MockCreateFlatOwner();
    mockDeleteFlatOwner = MockDeleteFlatOwner();
    mockImportFromSociety = MockImportFromSociety();

    bloc = ColdCallingBloc(
      getColdCallingData: mockGetColdCallingData,
      getColdCallingDataById: mockGetColdCallingDataById,
      createColdCallingData: mockCreateColdCallingData,
      updateColdCallingData: mockUpdateColdCallingData,
      deleteColdCallingData: mockDeleteColdCallingData,
      assignColdCallingData: mockAssignColdCallingData,
      bulkAssignColdCallingData: mockBulkAssignColdCallingData,
      logColdCall: mockLogColdCall,
      convertToLead: mockConvertToLead,
      getColdCallingStats: mockGetColdCallingStats,
      getSocieties: mockGetSocieties,
      getSocietyById: mockGetSocietyById,
      createSociety: mockCreateSociety,
      deleteSociety: mockDeleteSociety,
      getFlatOwners: mockGetFlatOwners,
      createFlatOwner: mockCreateFlatOwner,
      deleteFlatOwner: mockDeleteFlatOwner,
      importFromSociety: mockImportFromSociety,
    );
  });

  tearDown(() {
    bloc.close();
  });

  // Test Data
  final tColdCallingData = ColdCallingData(
    id: 1,
    name: 'John Doe',
    phone: '9876543210',
    status: 'pending',
    createdAt: DateTime(2024, 1, 1),
  );

  final tSociety = Society(
    id: 1,
    name: 'Test Society',
    totalFlats: 100,
    occupiedFlats: 80,
    isActive: true,
    createdAt: DateTime(2024, 1, 1),
  );

  final tFlatOwner = FlatOwner(
    id: 1,
    societyId: 1,
    societyName: 'Test Society',
    flatNumber: 'A-101',
    ownerName: 'John Doe',
    phone: '9876543210',
    createdAt: DateTime(2024, 1, 1),
  );

  const tStats = ColdCallingStats(
    totalRecords: 100,
    pendingCalls: 50,
    completedCalls: 30,
    interestedLeads: 15,
    notInterestedLeads: 10,
    assignedToday: 20,
    calledToday: 10,
  );

  const tFilter = ColdCallingFilter();

  group('LoadColdCallingData', () {
    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [ColdCallingDataLoading, ColdCallingDataLoaded] when successful',
      build: () {
        when(() => mockGetColdCallingData(any()))
            .thenAnswer((_) async => Right([tColdCallingData]));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadColdCallingData()),
      expect: () => [
        ColdCallingDataLoading(),
        ColdCallingDataLoaded([tColdCallingData], tFilter),
      ],
    );

    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [ColdCallingDataLoading, ColdCallingDataError] when fails',
      build: () {
        when(() => mockGetColdCallingData(any()))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadColdCallingData()),
      expect: () => [
        ColdCallingDataLoading(),
        const ColdCallingDataError('Error'),
      ],
    );
  });

  group('CreateColdCallingDataEvent', () {
    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [ColdCallingDataCreating, ColdCallingDataCreated] when successful',
      build: () {
        when(() => mockCreateColdCallingData(
              name: any(named: 'name'),
              phone: any(named: 'phone'),
              email: any(named: 'email'),
              address: any(named: 'address'),
              societyId: any(named: 'societyId'),
              flatNumber: any(named: 'flatNumber'),
            )).thenAnswer((_) async => Right(tColdCallingData));
        return bloc;
      },
      act: (bloc) => bloc.add(const CreateColdCallingDataEvent(
        name: 'John Doe',
        phone: '9876543210',
      )),
      expect: () => [
        ColdCallingDataCreating(),
        ColdCallingDataCreated(tColdCallingData),
      ],
    );

    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [ColdCallingDataCreating, ColdCallingDataCreateError] when fails',
      build: () {
        when(() => mockCreateColdCallingData(
              name: any(named: 'name'),
              phone: any(named: 'phone'),
              email: any(named: 'email'),
              address: any(named: 'address'),
              societyId: any(named: 'societyId'),
              flatNumber: any(named: 'flatNumber'),
            )).thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const CreateColdCallingDataEvent(
        name: 'John Doe',
        phone: '9876543210',
      )),
      expect: () => [
        ColdCallingDataCreating(),
        const ColdCallingDataCreateError('Error'),
      ],
    );
  });

  group('BulkAssignEvent', () {
    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [AssignmentLoading, AssignmentComplete] when successful',
      build: () {
        when(() => mockBulkAssignColdCallingData(
              userId: any(named: 'userId'),
              count: any(named: 'count'),
              societyId: any(named: 'societyId'),
              status: any(named: 'status'),
            )).thenAnswer((_) async => Right([tColdCallingData]));
        return bloc;
      },
      act: (bloc) => bloc.add(const BulkAssignEvent(userId: 1, count: 10)),
      expect: () => [
        AssignmentLoading(),
        AssignmentComplete([tColdCallingData]),
      ],
    );

    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [AssignmentLoading, AssignmentError] when fails',
      build: () {
        when(() => mockBulkAssignColdCallingData(
              userId: any(named: 'userId'),
              count: any(named: 'count'),
              societyId: any(named: 'societyId'),
              status: any(named: 'status'),
            )).thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const BulkAssignEvent(userId: 1, count: 10)),
      expect: () => [
        AssignmentLoading(),
        const AssignmentError('Error'),
      ],
    );
  });

  group('LogCallEvent', () {
    final tLoggedData = ColdCallingData(
      id: 1,
      name: 'John Doe',
      phone: '9876543210',
      status: 'called',
      callOutcome: 'interested',
      calledAt: DateTime(2024, 1, 15),
      createdAt: DateTime(2024, 1, 1),
    );

    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [CallLogging, CallLogged] when successful',
      build: () {
        when(() => mockLogColdCall(
              id: any(named: 'id'),
              callOutcome: any(named: 'callOutcome'),
              remarks: any(named: 'remarks'),
            )).thenAnswer((_) async => Right(tLoggedData));
        return bloc;
      },
      act: (bloc) => bloc.add(const LogCallEvent(
        id: 1,
        callOutcome: 'interested',
      )),
      expect: () => [
        CallLogging(),
        CallLogged(tLoggedData),
      ],
    );

    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [CallLogging, CallLogError] when fails',
      build: () {
        when(() => mockLogColdCall(
              id: any(named: 'id'),
              callOutcome: any(named: 'callOutcome'),
              remarks: any(named: 'remarks'),
            )).thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LogCallEvent(
        id: 1,
        callOutcome: 'interested',
      )),
      expect: () => [
        CallLogging(),
        const CallLogError('Error'),
      ],
    );
  });

  group('LoadColdCallingStats', () {
    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [ColdCallingStatsLoading, ColdCallingStatsLoaded] when successful',
      build: () {
        when(() => mockGetColdCallingStats())
            .thenAnswer((_) async => const Right(tStats));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadColdCallingStats()),
      expect: () => [
        ColdCallingStatsLoading(),
        const ColdCallingStatsLoaded(tStats),
      ],
    );

    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [ColdCallingStatsLoading, ColdCallingStatsError] when fails',
      build: () {
        when(() => mockGetColdCallingStats())
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadColdCallingStats()),
      expect: () => [
        ColdCallingStatsLoading(),
        const ColdCallingStatsError('Error'),
      ],
    );
  });

  group('LoadSocieties', () {
    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [SocietiesLoading, SocietiesLoaded] when successful',
      build: () {
        when(() => mockGetSocieties())
            .thenAnswer((_) async => Right([tSociety]));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadSocieties()),
      expect: () => [
        SocietiesLoading(),
        SocietiesLoaded([tSociety]),
      ],
    );

    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [SocietiesLoading, SocietiesError] when fails',
      build: () {
        when(() => mockGetSocieties())
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadSocieties()),
      expect: () => [
        SocietiesLoading(),
        const SocietiesError('Error'),
      ],
    );
  });

  group('CreateSocietyEvent', () {
    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [SocietyCreating, SocietyCreated] when successful',
      build: () {
        when(() => mockCreateSociety(
              name: any(named: 'name'),
              address: any(named: 'address'),
              city: any(named: 'city'),
              area: any(named: 'area'),
              totalFlats: any(named: 'totalFlats'),
              builderName: any(named: 'builderName'),
              yearBuilt: any(named: 'yearBuilt'),
              amenities: any(named: 'amenities'),
            )).thenAnswer((_) async => Right(tSociety));
        return bloc;
      },
      act: (bloc) => bloc.add(const CreateSocietyEvent(name: 'Test Society')),
      expect: () => [
        SocietyCreating(),
        SocietyCreated(tSociety),
      ],
    );

    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [SocietyCreating, SocietyCreateError] when fails',
      build: () {
        when(() => mockCreateSociety(
              name: any(named: 'name'),
              address: any(named: 'address'),
              city: any(named: 'city'),
              area: any(named: 'area'),
              totalFlats: any(named: 'totalFlats'),
              builderName: any(named: 'builderName'),
              yearBuilt: any(named: 'yearBuilt'),
              amenities: any(named: 'amenities'),
            )).thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const CreateSocietyEvent(name: 'Test Society')),
      expect: () => [
        SocietyCreating(),
        const SocietyCreateError('Error'),
      ],
    );
  });

  group('LoadFlatOwners', () {
    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [FlatOwnersLoading, FlatOwnersLoaded] when successful',
      build: () {
        when(() => mockGetFlatOwners(any()))
            .thenAnswer((_) async => Right([tFlatOwner]));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadFlatOwners(1)),
      expect: () => [
        FlatOwnersLoading(),
        FlatOwnersLoaded([tFlatOwner], 1),
      ],
    );

    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [FlatOwnersLoading, FlatOwnersError] when fails',
      build: () {
        when(() => mockGetFlatOwners(any()))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadFlatOwners(1)),
      expect: () => [
        FlatOwnersLoading(),
        const FlatOwnersError('Error'),
      ],
    );
  });

  group('ImportFromSocietyEvent', () {
    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [ImportingFromSociety, ImportedFromSociety] when successful',
      build: () {
        when(() => mockImportFromSociety(any()))
            .thenAnswer((_) async => const Right(50));
        return bloc;
      },
      act: (bloc) => bloc.add(const ImportFromSocietyEvent(1)),
      expect: () => [
        ImportingFromSociety(),
        const ImportedFromSociety(50),
      ],
    );

    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [ImportingFromSociety, ImportFromSocietyError] when fails',
      build: () {
        when(() => mockImportFromSociety(any()))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const ImportFromSocietyEvent(1)),
      expect: () => [
        ImportingFromSociety(),
        const ImportFromSocietyError('Error'),
      ],
    );
  });

  group('ConvertToLeadEvent', () {
    final tConvertedData = ColdCallingData(
      id: 1,
      name: 'John Doe',
      phone: '9876543210',
      status: 'converted',
      createdAt: DateTime(2024, 1, 1),
    );

    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [ConvertingToLead, ConvertedToLead] when successful',
      build: () {
        when(() => mockConvertToLead(any()))
            .thenAnswer((_) async => Right(tConvertedData));
        return bloc;
      },
      act: (bloc) => bloc.add(const ConvertToLeadEvent(1)),
      expect: () => [
        ConvertingToLead(),
        ConvertedToLead(tConvertedData),
      ],
    );

    blocTest<ColdCallingBloc, ColdCallingState>(
      'emits [ConvertingToLead, ConvertToLeadError] when fails',
      build: () {
        when(() => mockConvertToLead(any()))
            .thenAnswer((_) async => const Left(ServerFailure(message: 'Error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const ConvertToLeadEvent(1)),
      expect: () => [
        ConvertingToLead(),
        const ConvertToLeadError('Error'),
      ],
    );
  });
}
