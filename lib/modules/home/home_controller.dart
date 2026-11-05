import 'package:get/get.dart';
import 'package:finlog_fe/data/models/user_model.dart';
import 'package:finlog_fe/data/repositories/user_repository.dart';
import 'package:finlog_fe/core/network/api_exceptions.dart';

class HomeController extends GetxController {
  final UserRepository _userRepository;

  HomeController(this._userRepository);

  final RxList<UserModel> users = <UserModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final result = await _userRepository.fetchUsers();
      users.assignAll(result);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } catch (e) {
      errorMessage.value = 'Failed to load users';
    } finally {
      isLoading.value = false;
    }
  }
}

