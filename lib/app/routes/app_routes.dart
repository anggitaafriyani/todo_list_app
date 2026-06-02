import 'package:get/get.dart';
import '../views/splash/splash_screen.dart';
import '../views/auth/login_page.dart';
import '../views/auth/register_page.dart';
import '../views/auth/forgot_password_page.dart';
import '../views/main_wrapper.dart';
import '../views/task/add_task_page.dart';
import '../views/task/edit_task_page.dart';
import '../views/task/detail_task_page.dart';

class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';
  static const addTask = '/add-task';
  static const editTask = '/edit-task';
  static const detailTask = '/detail-task';

  static final pages = [
    GetPage(name: splash, page: () => const SplashScreen()),
    GetPage(name: login, page: () => LoginPage()),
    GetPage(name: register, page: () => RegisterPage()),
    GetPage(name: forgotPassword, page: () => ForgotPasswordPage()),
    GetPage(name: home, page: () => MainWrapper()),
    GetPage(name: addTask, page: () => const AddTaskPage()),
    GetPage(name: editTask, page: () => const EditTaskPage()),
    GetPage(name: detailTask, page: () => const DetailTaskPage()),
  ];
}