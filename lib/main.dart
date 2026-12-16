import 'package:flutter/material.dart';
import 'package:sam_energy/controllers/app_workspace_controller.dart';
import 'package:sam_energy/models/admin_user_model.dart';
import 'package:sam_energy/repositories/api_workspace_repository.dart';
import 'package:sam_energy/repositories/sqlite_workspace_repository.dart';
import 'package:sam_energy/repositories/workspace_repository.dart';
import 'package:sam_energy/screens/admin/admin_dashboard_screen.dart';
import 'package:sam_energy/theme/sam_energy_theme.dart';
import 'package:sam_energy/widgets/login_session_dialog.dart';

const String kSamApiBaseUrl = String.fromEnvironment(
  'SAM_API_BASE_URL',
  defaultValue: '',
);
const String kSamApiAuthToken = String.fromEnvironment(
  'SAM_API_AUTH_TOKEN',
  defaultValue: '',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final WorkspaceRepository repository;
  if (kSamApiBaseUrl.trim().isNotEmpty) {
    repository = ApiWorkspaceRepository(
      baseUrl: kSamApiBaseUrl.trim(),
      authToken: kSamApiAuthToken.trim().isEmpty ? null : kSamApiAuthToken.trim(),
    );
  } else {
    repository = SqliteWorkspaceRepository();
  }

  final controller = AppWorkspaceController(
    repository: repository,
    currentAdmin: null,
  );

  await controller.loadFromDatabase();

  runApp(SamEnergyAdminApp(controller: controller));
}

class SamEnergyAdminApp extends StatefulWidget {
  final AppWorkspaceController controller;

  const SamEnergyAdminApp({
    super.key,
    required this.controller,
  });

  @override
  State<SamEnergyAdminApp> createState() => _SamEnergyAdminAppState();
}

class _SamEnergyAdminAppState extends State<SamEnergyAdminApp> {
  bool _promptedOnLaunch = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سام إنرجي - Sam Energy',
      debugShowCheckedModeBanner: false,
      theme: SamEnergyTheme.lightTheme,
      home: Builder(
        builder: (innerContext) {
          if (!_promptedOnLaunch && widget.controller.currentAdmin == null) {
            _promptedOnLaunch = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              showDialog<AdminUserModel>(
                context: innerContext,
                barrierDismissible: false,
                builder: (_) => LoginSessionDialog(controller: widget.controller),
              );
            });
          }
          return AdminDashboardScreen(controller: widget.controller);
        },
      ),
    );
  }
}
