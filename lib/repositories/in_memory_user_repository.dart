import '../models/user.dart';
import 'user_repository.dart';

class InMemoryUserRepository implements UserRepository {
  final List<UserModel> _users = <UserModel>[
    // TODO: có thể thêm dữ liệu mẫu để test giao diện ban đầu.
    const UserModel(id: 1, fullName: 'Nguyễn Văn An', email: 'an.nguyen@gmail.com', avatar: ''),
    const UserModel(id: 2, fullName: 'Trần Thị Bình', email: 'binh.tran@gmail.com', avatar: ''),
    const UserModel(id: 3, fullName: 'Lê Minh Cường', email: 'cuong.le@gmail.com', avatar: ''),
  ];

  // Biến đếm để tự động tăng ID khi thêm mới
  int _nextId = 4;

  @override
  Future<List<UserModel>> getUsers() async {
    // TODO: Trả về bản sao danh sách user trong bộ nhớ.
    return List<UserModel>.from(_users);
  }

  @override
  Future<void> addUser(UserModel user) async {
    // TODO: Thêm user vào _users.
    final newUser = user.copyWith(id: _nextId++);
    _users.add(newUser);
  }

  @override
  Future<void> updateUser(UserModel user) async {
    // TODO: Tìm user cùng id và cập nhật thông tin.
    final index = _users.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      _users[index] = user;
    }
  }

  @override
  Future<void> deleteUser(int id) async {
    // TODO: Xóa user theo id.
    _users.removeWhere((u) => u.id == id);
  }
}