import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'home/home_screen.dart';
import 'calculator/calculator_screen.dart';
import 'calculator/project_edit_controller.dart';
import 'calculator/widgets/qr_scanner_screen.dart';
import 'materials/material_list_screen.dart';
import '../theme/app_theme.dart';
import '../providers/language_provider.dart';
import '../providers/navigation_provider.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import 'settings/company_settings_screen.dart';
import 'website_manager/website_manager_screen.dart' as wm;
import 'clients/clients_screen.dart';
import 'clients/deleted_sites_screen.dart';
import 'finished_sites_screen.dart';
import 'labor/labor_management_screen.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/notification_channel_service.dart';
import '../services/payment_auto_matcher_service.dart';
import '../services/site_folder_focus_helper.dart';
import '../services/web_update_service.dart';
import '../widgets/site_arrival_banner_listener.dart';

class RoleNavigationShell extends StatefulWidget {
  static final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  const RoleNavigationShell({super.key});

  @override
  State<RoleNavigationShell> createState() => _RoleNavigationShellState();
}

class _RoleNavigationShellState extends State<RoleNavigationShell> with WidgetsBindingObserver {
  late NavigationProvider _navigationProvider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Explicitly force active online network sync to Cloud Firestore backend for mobile app
    if (!kIsWeb) {
      FirebaseFirestore.instance.enableNetwork().catchError((e) {
        debugPrint('PCM Shell: Firestore enableNetwork error: $e');
      });
    }

    _navigationProvider = Provider.of<NavigationProvider>(context, listen: false);
    
    ProjectEditController.instance.addListener(_handleProjectEditRequest);
    
    if (!kIsWeb) {
      _initDeepLinkingChannel();
    }

    if (kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        WebUpdateService.instance.init(context);
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!kIsWeb) {
        PaymentAutoMatcherService.instance.startListening(context);
      }
      NotificationChannelService.instance.initChannels(
        onSiteTap: (unitNumber) {
          if (!mounted) return;
          SiteFolderFocusHelper.focusUnit(unitNumber);
          _navigationProvider.setTab(1);
        },
      );
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !kIsWeb) {
      debugPrint('PCM Shell: App Resumed - Actively reconnecting Cloud Firestore network...');
      FirebaseFirestore.instance.enableNetwork().catchError((e) {
        debugPrint('PCM Shell: Firestore resume enableNetwork notice: $e');
      });
    }
  }

  List<Widget> _getScreens(UserRole role) {
    if (role == UserRole.worker) {
      return [
        const HomeScreen(),
        const LaborManagementScreen(), // Dynamic: Worker sees their hub here
        const MaterialListScreen(),
      ];
    }

    // Always display the complete 4 primary screens across both mobile and web:
    // 0: HOME, 1: SITE FOLDERS, 2: CALC, 3: MATERIALS
    return [
      const HomeScreen(),
      const ClientsScreen(),
      const CalculatorScreen(),
      const MaterialListScreen(),
    ];
  }

  void _handleProjectEditRequest() {
    final pendingDispatchId = ProjectEditController.instance.pendingDispatchId;
    if (pendingDispatchId != null && mounted) {
      _navigationProvider.setTab(3); // Switch to materials tab
    }
  }

  void _initDeepLinkingChannel() {
    const platform = MethodChannel('com.example.pcm_wayanad/deeplink');
    platform.setMethodCallHandler((call) async {
      if (call.method == 'onDeepLinkReceived') {
        final Map<dynamic, dynamic>? data = call.arguments as Map<dynamic, dynamic>?;
        if (data != null) {
          _handleDeepLinkAction(data);
        }
      } else if (call.method == 'onProjectIdReceived') {
        final String? projectId = call.arguments as String?;
        if (projectId != null && projectId.isNotEmpty) {
          _handleDeepLinkAction({'action': 'project', 'projectId': projectId});
        }
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      try {
        final Map<dynamic, dynamic>? initialData = await platform.invokeMethod('getPendingAction');
        if (initialData != null && mounted) {
          _handleDeepLinkAction(initialData);
        }
      } catch (e) {
        debugPrint('Failed to get initial pending action: $e');
      }
    });
  }

  void _handleDeepLinkAction(Map<dynamic, dynamic> data) {
    final String? action = data['action'] as String?;
    final String? projectId = data['projectId'] as String?;

    if (action == 'project' && projectId != null) {
      _navigateToProject(projectId);
    } else if (action == 'calculator') {
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CalculatorScreen()),
        );
      }
    }
  }

  void _navigateToProject(String projectId) {
    ProjectEditController.instance.requestEdit(projectId);
    if (mounted) {
      Provider.of<NavigationProvider>(context, listen: false).setTab(2);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ProjectEditController.instance.removeListener(_handleProjectEditRequest);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final nav = context.watch<NavigationProvider>();
    final auth = context.watch<AuthService>();
    
    final role = auth.userData?.role ?? UserRole.admin;
    final screens = _getScreens(role);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
      },
      child: Scaffold(
        key: RoleNavigationShell.scaffoldKey,
        backgroundColor: AppColors.background,
        drawer: _buildDrawer(lang, nav, auth),
        drawerEnableOpenDragGesture: false,
        drawerEdgeDragWidth: 0,
        body: SiteArrivalBannerListener(
          child: IndexedStack(
            index: nav.selectedIndex.clamp(0, screens.length - 1),
            children: screens,
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: const Border(top: BorderSide(color: Colors.amber, width: 2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: Colors.amber.shade800,
            unselectedItemColor: const Color(0xFF1E293B),
            currentIndex: nav.selectedIndex >= screens.length ? 0 : nav.selectedIndex,
            onTap: (index) => nav.setTab(index),
            items: _buildNavItems(role, lang),
          ),
        ),
      ),
    );
  }

  List<BottomNavigationBarItem> _buildNavItems(UserRole role, LanguageProvider lang) {
    if (role == UserRole.worker) {
      return [
        const BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'HOME'),
        const BottomNavigationBarItem(icon: Icon(Icons.punch_clock_outlined), activeIcon: Icon(Icons.punch_clock), label: 'PUNCH HUB'),
        BottomNavigationBarItem(icon: const Icon(Icons.inventory_2_outlined), activeIcon: const Icon(Icons.inventory_2), label: 'MATERIALS'),
      ];
    }

    // Always 4 tabs matching user code:
    return const [
      BottomNavigationBarItem(
        icon: Icon(Icons.home_outlined),
        activeIcon: Icon(Icons.home),
        label: 'HOME',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.folder_shared_outlined),
        activeIcon: Icon(Icons.folder_shared),
        label: 'SITE FOLDERS',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.calculate_outlined),
        activeIcon: Icon(Icons.calculate),
        label: 'CALC',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.inventory_2_outlined),
        activeIcon: Icon(Icons.inventory_2),
        label: 'MATERIALS',
      ),
    ];
  }

  Widget _buildDrawer(LanguageProvider lang, NavigationProvider nav, AuthService auth) {
    final user = auth.userData;
    final role = user?.role ?? UserRole.client;

    return Drawer(
      backgroundColor: AppColors.background,
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: AppColors.border),
            currentAccountPicture: CircleAvatar(
              backgroundColor: AppColors.background,
              child: Icon(Icons.person, color: AppColors.border, size: 40),
            ),
            accountName: Text(user?.name ?? 'PCM USER', style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
            accountEmail: Text(user?.email ?? 'No email', style: const TextStyle(color: Colors.white70)),
          ),

          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                if (role == UserRole.admin) ...[
                  _buildDrawerItem(Icons.dashboard_outlined, 'ADMIN DASHBOARD', () {
                    Navigator.pop(context);
                    nav.openAdminDashboard();
                  }),
                  _buildDrawerItem(Icons.calculate_outlined, lang.translate('CALCULATOR'), () { Navigator.pop(context); nav.setTab(2); }),
                  _buildDrawerItem(Icons.inventory_2_outlined, lang.isMalayalam ? 'മെറ്റീരിയൽസ്' : 'MATERIALS', () { Navigator.pop(context); nav.setTab(3); }),
                  _buildDrawerItem(Icons.history_outlined, lang.translate('FOLDERS'), () { Navigator.pop(context); nav.setTab(1); }),
                  _buildDrawerItem(Icons.check_circle_outline, 'FINISHED SITES', () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const FinishedSitesScreen()));
                  }),
                  _buildDrawerItem(Icons.people_alt_outlined, lang.isMalayalam ? 'ക്ലയന്റുകൾ' : 'CLIENTS', () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ClientsScreen()));
                  }),
                  _buildDrawerItem(Icons.engineering_outlined, lang.isMalayalam ? 'തൊഴിലാളികൾ' : 'WORKERS', () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const LaborManagementScreen()));
                  }),
                  _buildDrawerItem(Icons.delete_sweep_outlined, 'DELETED SITES / TRASH', () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const DeletedSitesScreen()));
                  }),
                ],

                if (role == UserRole.worker) ...[
                  _buildDrawerItem(Icons.punch_clock_outlined, 'PUNCHING HUB', () { Navigator.pop(context); nav.setTab(1); }),
                  _buildDrawerItem(Icons.history, 'ATTENDANCE LOG', () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const LaborManagementScreen()));
                  }),
                ],

                if (role == UserRole.admin)
                  _buildDrawerItem(Icons.qr_code_scanner, 'Scan QR Code', () async {
                    Navigator.pop(context);
                    final scanned = await Navigator.push<String>(
                      context,
                      MaterialPageRoute(builder: (_) => const QRScannerScreen()),
                    );
                    if (scanned != null && scanned.isNotEmpty && mounted) {
                      ProjectEditController.handleScannedQRCode(context, scanned);
                    }
                  }),

                const Divider(),
                if (role == UserRole.admin) ...[
                  _buildDrawerItem(Icons.web, 'Website Manager', () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const wm.WebsiteManagerScreen()));
                  }),
                  _buildDrawerItem(Icons.settings, 'Company & Bank Settings', () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const CompanySettingsScreen()));
                  }),
                ],
                _buildDrawerItem(Icons.language, lang.isMalayalam ? 'English-ലേക്ക് മാറുക' : 'Switch to Malayalam', () {
                  lang.setLanguage(lang.isMalayalam ? AppLanguage.english : AppLanguage.malayalam);
                  Navigator.pop(context);
                }),
                _buildDrawerItem(Icons.logout, 'Logout', () {
                  auth.logout();
                  Navigator.pop(context);
                }),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(role == UserRole.admin ? 'PCM ADMIN TOOLS v4.8' : 'PCM CLIENT PORTAL v4.8', style: const TextStyle(color: Colors.grey, fontSize: 10)),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.border),
      title: Text(title, style: TextStyle(color: AppColors.labelColor, fontWeight: FontWeight.bold)),
      onTap: onTap,
    );
  }
}
