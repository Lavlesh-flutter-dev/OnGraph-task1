import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:ongraph_test1/services/user_ervices.dart';
import '../models/user_model.dart';

class UserListController extends GetxController {
  final UserService _userService = UserService();
  final TextEditingController searchController = TextEditingController();
  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;
  RxString searchQuery = ''.obs;

  RxList<UserModel> users = <UserModel>[].obs;
  RxList<UserModel> filteredUsers = <UserModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    getUsers();
  }

  void searchUsers(String query) {
    searchQuery.value = query;
    if (query.isEmpty) {
      filteredUsers.assignAll(users);
    } else {
      filteredUsers.assignAll(
        users
            .where(
              (user) =>
                  user.name.toLowerCase().contains(query.toLowerCase()) 
            )
            .toList(),
      );
    }
  }

  Future<void> getUsers() async {
    try {
      isLoading(true);
      errorMessage('');
      final fetchedUsers = await _userService.fetchUsers();
      users.assignAll(fetchedUsers);
      filteredUsers.assignAll(fetchedUsers);
    } catch (e) {
      errorMessage(e.toString());
    } finally {
      isLoading(false);
    }
  }
}
