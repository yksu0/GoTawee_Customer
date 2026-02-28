import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  SupabaseClient get client => Supabase.instance.client;

  bool get isAuthenticated => client.auth.currentUser != null;

  User? get currentUser => client.auth.currentUser;

  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    return await client.auth.signUp(
      email: email,
      password: password,
      data: data,
    );
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await client.auth.signOut();
  }

  Future<void> resetPasswordForEmail(String email) async {
    await client.auth.resetPasswordForEmail(email);
  }

  Future<UserResponse> updateUser({
    String? email,
    String? password,
    Map<String, dynamic>? data,
  }) async {
    return await client.auth.updateUser(
      UserAttributes(
        email: email,
        password: password,
        data: data,
      ),
    );
  }

  SupabaseQueryBuilder from(String table) {
    return client.from(table);
  }

  Future<List<Map<String, dynamic>>> select(
    String table, {
    String columns = '*',
  }) async {
    return await client.from(table).select(columns);
  }

  Future<List<Map<String, dynamic>>> insert(
    String table,
    Map<String, dynamic> data,
  ) async {
    return await client.from(table).insert(data).select();
  }

  Future<List<Map<String, dynamic>>> update(
    String table,
    Map<String, dynamic> data, {
    required String column,
    required dynamic value,
  }) async {
    return await client.from(table).update(data).eq(column, value).select();
  }

  Future<void> delete(
    String table, {
    required String column,
    required dynamic value,
  }) async {
    await client.from(table).delete().eq(column, value);
  }

  RealtimeChannel subscribe(
    String table,
    void Function(PostgresChangePayload payload) callback,
  ) {
    return client
        .channel('public:$table')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: table,
          callback: callback,
        )
        .subscribe();
  }
}
