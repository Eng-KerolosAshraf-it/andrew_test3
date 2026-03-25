import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:engineering_platform/core/themes/app_theme.dart';
import 'package:engineering_platform/core/state/language_state.dart';
import 'package:engineering_platform/presentation/web/public/screens/home_page/home_page.dart';
import 'package:engineering_platform/presentation/web/public/screens/civil_services_page/civil_services_page.dart';
import 'package:engineering_platform/presentation/web/public/screens/service_selection_page/service_selection_page.dart';
import 'package:engineering_platform/presentation/web/auth/login_page.dart';
import 'package:engineering_platform/presentation/web/auth/signup_page.dart';
import 'package:engineering_platform/presentation/web/client/screens/dashboard/client_dashboard.dart';
import 'package:engineering_platform/presentation/web/client/screens/projects/projects_page.dart';
import 'package:engineering_platform/presentation/web/client/screens/project_details/project_details.dart';
import 'package:engineering_platform/presentation/web/client/screens/daily_reports/daily_reports.dart';
import 'package:engineering_platform/presentation/web/client/screens/account_settings/client_account_settings.dart';
import 'package:engineering_platform/presentation/web/admin/screens/dashboard/dashboard_overview.dart';
import 'package:engineering_platform/presentation/web/admin/screens/projects/admin_projects.dart';
import 'package:engineering_platform/presentation/web/admin/screens/requests/requests.dart';
import 'package:engineering_platform/presentation/web/admin/screens/settings/account_settings.dart';
import 'package:engineering_platform/presentation/web/admin/screens/staff/admin_staff.dart';
import 'package:engineering_platform/presentation/web/admin/screens/clients/admin_clients.dart';
import 'package:engineering_platform/presentation/web/engineer/screens/assigned_projects/assigned_projects.dart';
import 'package:engineering_platform/presentation/web/engineer/screens/daily_tasks/daily_tasks.dart';
import 'package:engineering_platform/presentation/web/engineer/screens/daily_progress_report/daily_progress_report.dart';
import 'package:engineering_platform/presentation/web/engineer/screens/issues_obstacles_log/issues_obstacles_log.dart';
import 'package:engineering_platform/presentation/web/engineer/screens/eng_profile_setting/eng_profile_setting.dart';
import 'package:engineering_platform/presentation/web/technician/screens/technician_task/technician_task.dart';
import 'package:engineering_platform/presentation/web/technician/screens/task_details/task_details.dart';
import 'package:engineering_platform/presentation/web/technician/screens/execution/execution.dart';
import 'package:engineering_platform/presentation/web/technician/screens/account_settings/technician_account_settings.dart';
import 'package:engineering_platform/shared/widgets/main_layout.dart';
import 'package:engineering_platform/core/state/user_state.dart';
import 'package:engineering_platform/core/services/supabase_service.dart';
import 'package:engineering_platform/core/constants/app_constants.dart';
import 'package:engineering_platform/presentation/web/auth/forget_password_page.dart';
import 'package:engineering_platform/shared/widgets/role_guard.dart';
import 'package:engineering_platform/presentation/web/client/widgets/client_layout.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import 'package:engineering_platform/presentation/web/engineer/screens/dashboard/engineer_dashboard.dart';
import 'package:engineering_platform/presentation/web/technician/screens/dashboard/technician_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load();

    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );

    final completer = Completer<void>();
    final subscription = supabaseService.client.auth.onAuthStateChange.listen((data) {
      if (!completer.isCompleted) completer.complete();
    });
    await completer.future.timeout(const Duration(seconds: 3), onTimeout: () {});
    await subscription.cancel();

    await userState.loadUser();

    runApp(const ProviderScope(child: MyApp()));
  } catch (error) {
    print('Connection Error: $error');
    runApp(MaterialApp(home: Scaffold(body: Center(child: Text('Connection Error: $error')))));
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, lang, child) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          navigatorKey: navigatorKey,
          locale: Locale(lang),
          initialRoute: '/',
          routes: {
            // ================= PUBLIC =================
            '/': (context) => MainLayout(child: const HomePage()),
            '/login': (context) => const LoginPage(),
            '/signup': (context) => const SignupPage(),
            '/forget-password': (context) => const ForgetPasswordPage(),
            '/civil-services': (context) => MainLayout(child: const CivilServicesPage()),
            '/services': (context) => MainLayout(child: ServiceSelectionPage()),

            // ================= CLIENT =================
            '/client/home': (context) => RoleGuard(
                  allowedRoles: ['client'],
                  child: ClientLayout(child: const HomePage()),
                ),
            '/dashboard': (context) => RoleGuard(
                  allowedRoles: ['client'],
                  child: const ClientDashboardPage(),
                ),
            '/projects': (context) => RoleGuard(
                  allowedRoles: ['client'],
                  child: const DashboardPage(),
                ),
            '/project-details': (context) => RoleGuard(
                  allowedRoles: ['client'],
                  child: ProjectDetailsPage(
                    projectId: ModalRoute.of(context)!.settings.arguments as int,
                  ),
                ),
            '/daily-reports': (context) => RoleGuard(
                  allowedRoles: ['client'],
                  child: const DailyReportsPage(),
                ),
            '/profile': (context) => RoleGuard(
                  allowedRoles: ['client'],
                  child: const AccountSettingsPage(),
                ),

            // ================= ADMIN =================
            '/admin': (context) => RoleGuard(
                  allowedRoles: ['admin'],
                  child: const DashboardOverview(),
                ),
            '/admin/projects': (context) => RoleGuard(
                  allowedRoles: ['admin'],
                  child: const AdminProjectsPage(),
                ),
            '/admin/requests': (context) => RoleGuard(
                  allowedRoles: ['admin'],
                  child: const AdminRequestsPage(),
                ),
            '/admin/settings': (context) => RoleGuard(
                  allowedRoles: ['admin'],
                  child: const AdminSettingsPage(),
                ),
            '/admin/staff': (context) => RoleGuard(
                  allowedRoles: ['admin'],
                  child: const AdminStaffPage(),
                ),
            '/admin/clients': (context) => RoleGuard(
                  allowedRoles: ['admin'],
                  child: const AdminClientsPage(),
                ),

            // ================= ENGINEER =================
            '/engineer/projects': (context) => RoleGuard(
                  allowedRoles: ['engineer'],
                  child: const AssignedProjectsPage(),
                ),
            '/engineer/tasks': (context) => RoleGuard(
                  allowedRoles: ['engineer'],
                  child: const DailyTasksPage(),
                ),
            '/engineer/daily-report': (context) => RoleGuard(
                  allowedRoles: ['engineer'],
                  child: const DailyProgressReportPage(),
                ),
            '/engineer/issues': (context) => RoleGuard(
                  allowedRoles: ['engineer'],
                  child: const IssuesObstaclesLogPage(),
                ),
            '/engineer/settings': (context) => RoleGuard(
                  allowedRoles: ['engineer'],
                  child: const EngProfileSettingsPage(),
                ),
                '/engineer/dashboard': (context) => RoleGuard(
  allowedRoles: ['engineer'],
  child: const EngineerDashboardPage(),
),

            // ================= TECHNICIAN =================
            '/technician/tasks': (context) => RoleGuard(
                  allowedRoles: ['technician'],
                  child: const TechnicianTaskPage(),
                ),
            '/technician/execution': (context) => RoleGuard(
                  allowedRoles: ['technician'],
                  child: const ExecutionPage(),
                ),
            '/technician/task-details': (context) => RoleGuard(
                  allowedRoles: ['technician'],
                  child: const TaskDetailsPage(),
                ),
            '/technician/settings': (context) => RoleGuard(
                  allowedRoles: ['technician'],
                  child: const TechnicianAccountSettingsPage(),
                ),
                '/technician/dashboard': (context) => RoleGuard(
  allowedRoles: ['technician'],
  child: const TechnicianDashboardPage(),
),
          },
        );
      },
    );
  }
}
