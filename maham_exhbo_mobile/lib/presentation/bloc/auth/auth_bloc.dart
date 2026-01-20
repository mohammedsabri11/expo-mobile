import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';

// Events
abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  AuthLoginRequested({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class AuthRegisterRequested extends AuthEvent {
  final String email;
  final String password;
  final String? fullNameAr;
  final String? phone;
  final String role;
  AuthRegisterRequested({
    required this.email,
    required this.password,
    this.fullNameAr,
    this.phone,
    this.role = 'tenant',
  });
  @override
  List<Object?> get props => [email, password, fullNameAr, phone, role];
}

class AuthLogoutRequested extends AuthEvent {}

// States
abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final Map<String, dynamic> user;
  AuthAuthenticated({required this.user});
  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;
  AuthError({required this.message});
  @override
  List<Object?> get props => [message];
}

// Bloc
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ApiService apiService;

  AuthBloc({required this.apiService}) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onCheckRequested(AuthCheckRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final token = await StorageService.getToken();
      if (token != null) {
        final response = await apiService.getMe();
        if (response.statusCode == 200) {
          emit(AuthAuthenticated(user: response.data['data']));
          return;
        }
      }
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLoginRequested(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await apiService.login({
        'email': event.email,
        'password': event.password,
      });

      if (response.statusCode == 200) {
        final data = response.data['data'];
        await StorageService.saveToken(data['accessToken']);
        await StorageService.saveRefreshToken(data['refreshToken']);
        emit(AuthAuthenticated(user: data['user']));
      } else {
        emit(AuthError(message: response.data['message'] ?? 'فشل تسجيل الدخول'));
      }
    } catch (e) {
      emit(AuthError(message: 'حدث خطأ أثناء تسجيل الدخول'));
    }
  }

  Future<void> _onRegisterRequested(AuthRegisterRequested event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await apiService.register({
        'email': event.email,
        'password': event.password,
        'fullNameAr': event.fullNameAr,
        'phone': event.phone,
        'role': event.role,
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data['data'];
        await StorageService.saveToken(data['accessToken']);
        await StorageService.saveRefreshToken(data['refreshToken']);
        emit(AuthAuthenticated(user: data['user']));
      } else {
        emit(AuthError(message: response.data['message'] ?? 'فشل إنشاء الحساب'));
      }
    } catch (e) {
      emit(AuthError(message: 'حدث خطأ أثناء إنشاء الحساب'));
    }
  }

  Future<void> _onLogoutRequested(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    try {
      await apiService.logout();
    } catch (_) {
      // Ignore logout API errors
    }
    await StorageService.clearAuth();
    emit(AuthUnauthenticated());
  }
}
