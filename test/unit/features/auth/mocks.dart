import 'package:mocktail/mocktail.dart';
import 'package:quoridor/core/network/network_info.dart';
import 'package:quoridor/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:quoridor/features/auth/domain/repositories/auth_repository.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}
