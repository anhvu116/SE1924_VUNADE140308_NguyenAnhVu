import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import '../viewmodels/user_view_model.dart';
import '../widgets/avatar_image.dart';
import 'user_detail_screen.dart';

class UserListScreen extends ConsumerStatefulWidget {
  const UserListScreen({super.key});

  @override
  ConsumerState<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends ConsumerState<UserListScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _avatarController = TextEditingController(text: defaultAvatarPath);

  UserModel? _editingUser;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _avatarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(userViewModelProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        title: const Text(
          'User Manager',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1565C0),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isLandscape = constraints.maxWidth >= constraints.maxHeight;

            // TODO: Landscape hiển thị form bên trái, danh sách 2 cột bên phải.
            // Portrait hiển thị form phía trên, danh sách 1 cột phía dưới.
            if (isLandscape) {
              return Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      flex: 1,
                      child: SingleChildScrollView(child: _buildForm()),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _buildUserList(
                        users: state.items,
                        isLandscape: isLandscape,
                      ),
                    ),
                  ],
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: <Widget>[
                  _buildForm(),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _buildUserList(
                      users: state.items,
                      isLandscape: isLandscape,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: <Widget>[
          TextFormField(
            key: const Key('input_fullname'),
            controller: _fullNameController,
            decoration: InputDecoration(
              labelText: 'Họ và tên',
              hintText: 'Nhập họ và tên', // Thêm chữ gợi ý mờ
              floatingLabelBehavior: FloatingLabelBehavior.always, // Ép label nổi lên viền
              fillColor: Colors.white,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            validator: _validateFullName,
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('input_email'),
            controller: _emailController,
            decoration: InputDecoration(
              labelText: 'Email',
              hintText: 'example@gmail.com', // Thêm chữ gợi ý mờ
              floatingLabelBehavior: FloatingLabelBehavior.always,
              fillColor: Colors.white,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            validator: _validateEmail,
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('input_avatar'),
            controller: _avatarController,
            decoration: InputDecoration(
              labelText: 'Avatar',
              hintText: 'Chọn ảnh', // Thêm chữ gợi ý mờ
              floatingLabelBehavior: FloatingLabelBehavior.always,
              suffixIcon: const Icon(Icons.image_outlined, color: Colors.black54), // Thêm icon bức ảnh bên phải
              fillColor: Colors.white,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            validator: _validateAvatar,
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: ElevatedButton(
                  key: const Key('btn_add_user'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  onPressed: _handleSubmit,
                  child: Text(
                    _editingUser == null ? 'ADD USER' : 'UPDATE USER',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
              if (_editingUser != null) ...<Widget>[
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    key: const Key('btn_cancel_edit'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    onPressed: _cancelEdit,
                    child: const Text(
                      'CANCEL',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserList({
    required List<UserModel> users,
    required bool isLandscape,
  }) {
    // TODO: Portrait dùng 1 cột, landscape dùng 2 cột.
    // Lưu ý: kể cả users rỗng vẫn phải render widget Key('user_list').
    // Không thay bằng Center/Text riêng, vì testcase kiểm tra list rỗng không crash.
    return GridView.builder(
      key: const Key('user_list'),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isLandscape ? 2 : 1,
        mainAxisExtent: 90,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return Card(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('user_item_${user.id}'),
            onTap: () => _openDetail(user),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: <Widget>[
                  AvatarImage(
                    key: Key('user_item_avatar_${user.id}'),
                    avatar: user.avatar,
                    radius: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          user.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: Key('user_item_edit_${user.id}'),
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _startEdit(user),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Sửa',
                  ),
                  IconButton(
                    key: Key('user_item_delete_${user.id}'),
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () => _confirmDelete(user),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Xoá',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String? _validateFullName(String? value) {
    // TODO: Bắt buộc nhập, tối thiểu 2 ký tự.
    // Message yêu cầu:
    // - Họ và tên không được để trống
    // - Họ và tên tối thiểu 2 ký tự
    if (value == null || value.trim().isEmpty) {
      return 'Họ và tên không được để trống';
    }
    if (value.trim().length < 2) {
      return 'Họ và tên tối thiểu 2 ký tự';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    // TODO: Bắt buộc nhập đúng định dạng email.
    // Message yêu cầu: Email không đúng định dạng
    if (value == null || value.trim().isEmpty) {
      return 'Email không đúng định dạng';
    }
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Email không đúng định dạng';
    }
    return null;
  }

  String? _validateAvatar(String? value) {
    // TODO: Bắt buộc có avatar khi submit.
    // Có thể dùng defaultAvatarPath làm ảnh hiển thị mặc định khi avatar rỗng.
    // Message yêu cầu: Vui lòng chọn ảnh đại diện
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng chọn ảnh đại diện';
    }
    return null;
  }

  Future<void> _handleSubmit() async {
    // TODO:
    // 1. Validate form bằng _formKey.currentState!.validate().
    //    Nếu validate fail trong lúc đang sửa (_editingUser != null), hãy clear
    //    _fullNameController và _avatarController rồi setState().
    //    Lý do: testcase kiểm tra tên cũ chỉ xuất hiện 1 lần trong danh sách,
    //    không bị trùng với text đang prefill trong form edit.
    // 2. Nếu đang thêm mới, gọi ref.read(userViewModelProvider.notifier).addUser.
    // 3. Nếu đang sửa, gọi updateUser với dữ liệu mới.
    // 4. Sau khi lưu thành công: đặt _editingUser = null, reset form, clear cả 3 controller.
    if (!_formKey.currentState!.validate()) {
      if (_editingUser != null) {
        setState(() {
          _fullNameController.clear();
          _avatarController.clear();
        });
      }
      return;
    }

    // Lấy dữ liệu từ các ô text
    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final avatar = _avatarController.text.trim();

    final viewModel = ref.read(userViewModelProvider.notifier);

    if (_editingUser == null) {
      // 2. Nếu đang thêm mới
      viewModel.addUser(
        fullName: fullName,
        email: email,
        avatar: avatar,
      );
    } else {
      // 3. Nếu đang sửa
      viewModel.updateUser(
        _editingUser!.copyWith(
          fullName: fullName,
          email: email,
          avatar: avatar,
        ),
      );
    }

    // 4. Sau khi lưu thành công: reset form
    setState(() {
      _editingUser = null;
      _fullNameController.clear();
      _emailController.clear();
      // Reset ô avatar về giá trị mặc định để tiện thêm người tiếp theo
      _avatarController.text = defaultAvatarPath; 
    });
  }

  void _startEdit(UserModel user) {
    // TODO: Gán _editingUser và điền dữ liệu user vào 3 TextEditingController.
    setState(() {
      _editingUser = user;
      _fullNameController.text = user.fullName;
      _emailController.text = user.email;
      _avatarController.text = user.avatar;
    });
  }

  void _cancelEdit() {
    // TODO: Huỷ sửa, đặt _editingUser = null, reset form, clear cả 3 controller.
    // Sau khi huỷ, bản nháp đang gõ không được còn xuất hiện trên UI.
    setState(() {
      _editingUser = null;
      _formKey.currentState?.reset();
      _fullNameController.clear();
      _emailController.clear();
      _avatarController.clear();
    });
  }

  Future<void> _confirmDelete(UserModel user) async {
    // TODO: Hiển thị AlertDialog key delete_confirm_dialog.
    // Nút huỷ: Key('btn_cancel_delete'), text 'Huỷ'.
    // Nút xác nhận: Key('btn_confirm_delete'), text 'Xoá'.
    // Chỉ gọi deleteUser khi người dùng xác nhận.
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('delete_confirm_dialog'),
        title: const Text('Xác nhận'),
        content: const Text('Bạn có chắc chắn muốn xoá người dùng này không?'),
        actions: [
          TextButton(
            key: const Key('btn_cancel_delete'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Huỷ'),
          ),
          TextButton(
            key: const Key('btn_confirm_delete'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Xoá'),
          ),
        ],
      ),
    );

    if (shouldDelete == true && user.id != null) {
      ref.read(userViewModelProvider.notifier).deleteUser(user.id!);
    }
  }

  void _openDetail(UserModel user) {
    // TODO: Navigator.push sang UserDetailScreen(user: user).
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UserDetailScreen(user: user),
      ),
    );
  }
}