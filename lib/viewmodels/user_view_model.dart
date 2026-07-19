import 'dart:math'; 
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/user.dart';
import '../repositories/in_memory_user_repository.dart';
import '../repositories/user_repository.dart';

part 'user_view_model.g.dart';

class UserState {
  final List<UserModel> items;
  final bool isLoading;

  const UserState({
    this.items = const <UserModel>[],
    this.isLoading = false,
  });

  UserState copyWith({
    List<UserModel>? items,
    bool? isLoading,
  }) {
    return UserState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}


@Riverpod(keepAlive: true)
UserRepository userRepository(UserRepositoryRef ref) {
  return InMemoryUserRepository();
} // Provider

@Riverpod(keepAlive: true)
class UserViewModel extends _$UserViewModel {
  // StateNotifierProvider

  @override
  UserState build() {
    Future.microtask(() => loadUsers());
    return const UserState(isLoading: true);
  }

  Future<void> loadUsers() async {
    state = state.copyWith(isLoading: true);
    final repository = ref.read(userRepositoryProvider);
    final users = await repository.getUsers();
    state = state.copyWith(items: users, isLoading: false);
  }

  Future<void> addUser({
    required String fullName,
    required String email,
    required String avatar,
  }) async {
    // 1. Tính id mới
    final newId = state.items.isEmpty
        ? 1
        : state.items.map((e) => e.id ?? 0).reduce(max) + 1;

    // 2. Tạo UserModel mới
    final newUser = UserModel(
      id: newId,
      fullName: fullName,
      email: email,
      avatar: avatar,
    );

    // 3. Gọi repository.addUser
    final repository = ref.read(userRepositoryProvider);
    await repository.addUser(newUser);

    // 4. Cập nhật state để UI render lại
    await loadUsers();
  }

  Future<void> updateUser(UserModel user) async {
    final repository = ref.read(userRepositoryProvider);
    await repository.updateUser(user);
    await loadUsers();
  }

  Future<void> deleteUser(int id) async {
    final repository = ref.read(userRepositoryProvider);
    await repository.deleteUser(id);
    await loadUsers();
  }
}