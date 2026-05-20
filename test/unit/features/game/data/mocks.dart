import 'package:mocktail/mocktail.dart';
import 'package:quoridor/core/network/network_info.dart';
import 'package:quoridor/features/game/data/datasources/game_local_datasource.dart';
import 'package:quoridor/features/game/data/datasources/game_remote_datasource.dart';

class MockGameRemoteDataSource extends Mock
    implements GameRemoteDataSource {}

class MockGameLocalDataSource extends Mock
    implements GameLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}
