import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vgreen_mobile/core/config/mock_flags.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/auth/data/datasources/auth_mock_datasource.dart';
import 'package:vgreen_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:vgreen_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:vgreen_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:vgreen_mobile/features/auth/domain/usecases/login_usecase.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_notifier.dart';

/// Provides either mock or remote [AuthRemoteDataSource] based on [MockFlags.auth].
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  if (MockFlags.auth) {
    return const AuthMockDataSourceImpl();
  }
  return AuthRemoteDataSourceImpl(ref.watch(apiClientProvider));
});

/// Concrete [AuthRepository] provider.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
});

/// [LoginUseCase] provider.
final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
});

/// Global authentication state provider.
final authProvider = AsyncNotifierProvider<AuthNotifier, AuthSession?>(
  AuthNotifier.new,
);
