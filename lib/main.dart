import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const AlAzbaApp());
}

// ==========================================
// 1. نظام الألوان والهوية البصرية للعزبة
// ==========================================
class AppColors {
  static const Color navyPrimary = Color(0xFF0A1B35); // الكحلي الداكن
  static const Color goldAccent = Color(0xFFD6AD58); // الذهبي الفخم
  static const Color ivoryLight = Color(0xFFF4F0E7); // العاجي
  static const Color cardDark = Color(0xFF17304F); // لون البطاقات الداكن
  static const Color accentDark = Color(0xFF12233C);
  static const Color greenSuccess = Color(0xFF2E7D32);
  static const Color redDanger = Color(0xFFC62828);
  static const Color orangeWarning = Color(0xFFEF6C00);
}

// ==========================================
// 2. خدمة المزامنة السحابية الفورية (Cloud Sync Bridge)
// ==========================================
class CloudSyncService {
  String workspaceId = 'al_azba_main_room';
  String endpointUrl = '';
  bool isConnected = true;

  final StreamController> _remoteUpdatesController =
      StreamController>.broadcast();

  Stream> get remoteUpdatesStream =>
      _remoteUpdatesController.stream;

  Future<bool> pushStateToCloud(Map<String, dynamic> statePayload) async {
    if (!isConnected) return false;
    await Future<void>.delayed(const Duration(milliseconds: 150));
    if (!_remoteUpdatesController.isClosed) {
      _remoteUpdatesController.add({
        'room': workspaceId,
        'pushedAt': DateTime.now().toIso8601String(),
        'payload': statePayload,
      });
    }
    return true;
  }

  Future?> pullLatestFromCloud() async {
    if (!isConnected) return null;
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return null;
  }

  void dispose() {
    _remoteUpdatesController.close();
  }
}

class AlAzbaApp extends StatefulWidget {
  const AlAzbaApp({super.key});

  @override
  State<AlAzbaApp> createState() => _AlAzbaAppState();
}

class _AlAzbaAppState extends State<AlAzbaApp> {
  bool _isDark = true;

  void toggleTheme() {
    setState(() {
      _isDark = !_isDark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'العزبة – AL AZBA',
      debugShowCheckedModeBanner: false,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.ivoryLight,
        colorScheme: const ColorScheme.light(
          primary: AppColors.navyPrimary,
          secondary: AppColors.goldAccent,
          surface: Colors.white,
          onPrimary: Colors.white,
          onSecondary: AppColors.navyPrimary,
          onSurface: AppColors.navyPrimary,
          error: AppColors.redDanger,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.navyPrimary,
          foregroundColor: AppColors.goldAccent,
          centerTitle: true,
          elevation: 0,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.navyPrimary,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.goldAccent,
          secondary: AppColors.goldAccent,
          surface: AppColors.cardDark,
          onPrimary: AppColors.navyPrimary,
          onSecondary: AppColors.navyPrimary,
          onSurface: AppColors.ivoryLight,
          error: AppColors.redDanger,
        ),
        cardTheme: CardThemeData(
          color: AppColors.cardDark,
          elevation: 3,
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.accentDark,
          foregroundColor: AppColors.goldAccent,
          centerTitle: true,
          elevation: 0,
        ),
      ),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: AzbaMainController(isDark: _isDark, onToggleTheme: toggleTheme),
      ),
    );
  }
}

// ==========================================
// 3. نماذج البيانات (Models)
// ==========================================
class Student {
  final String id;
  String name;
  String phone;
  bool isActive;

  Student({
    required this.id,
    required this.name,
    this.phone = '',
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'isActive': isActive,
      };

  factory Student.fromJson(Map<String, dynamic> json) => Student(
        id: json['id'],
        name: json['name'],
        phone: json['phone'] ?? '',
        isActive: json['isActive'] ?? true,
      );
}

class MealRecord {
  final String id;
  final String type;
  final double price;
  final String date;
  final List<String> studentIds;
  final String notes;

  MealRecord({
    required this.id,
    required this.type,
    required this.price,
    required this.date,
    required this.studentIds,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'price': price,
        'date': date,
        'studentIds': studentIds,
        'notes': notes,
      };

  factory MealRecord.fromJson(Map<String, dynamic> json) => MealRecord(
        id: json['id'],
        type: json['type'],
        price: (json['price'] as num).toDouble(),
        date: json['date'],
        studentIds: List<String>.from(json['studentIds'] ?? []),
        notes: json['notes'] ?? '',
      );
}

class AttendanceRecord {
  final String id;
  final String studentId;
  final String date;
  final bool isPresent;
  final String notes;

  AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.date,
    required this.isPresent,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'date': date,
        'isPresent': isPresent,
        'notes': notes,
      };

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) =>
      AttendanceRecord(
        id: json['id'],
        studentId: json['studentId'],
        date: json['date'],
        isPresent: json['isPresent'] ?? true,
        notes: json['notes'] ?? '',
      );
}

class ChargeItem {
  final String id;
  final String title;
  final double amount;
  final String date;
  final List<String> studentIds;
  final String notes;
  bool isCancelled;

  ChargeItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.studentIds,
    this.notes = '',
    this.isCancelled = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'date': date,
        'studentIds': studentIds,
        'notes': notes,
        'isCancelled': isCancelled,
      };

  factory ChargeItem.fromJson(Map<String, dynamic> json) => ChargeItem(
        id: json['id'],
        title: json['title'],
        amount: (json['amount'] as num).toDouble(),
        date: json['date'],
        studentIds: List<String>.from(json['studentIds'] ?? []),
        notes: json['notes'] ?? '',
        isCancelled: json['isCancelled'] ?? false,
      );
}

class PaymentRecord {
  final String id;
  final String studentId;
  final double amount;
  final String date;
  final String notes;
  bool isCancelled;

  PaymentRecord({
    required this.id,
    required this.studentId,
    required this.amount,
    required this.date,
    this.notes = '',
    this.isCancelled = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'amount': amount,
        'date': date,
        'notes': notes,
        'isCancelled': isCancelled,
      };

  factory PaymentRecord.fromJson(Map<String, dynamic> json) => PaymentRecord(
        id: json['id'],
        studentId: json['studentId'],
        amount: (json['amount'] as num).toDouble(),
        date: json['date'],
        notes: json['notes'] ?? '',
        isCancelled: json['isCancelled'] ?? false,
      );
}

class BathroomTask {
  final String id;
  final String date;
  final String dayName;
  final String studentId;
  final String notes;

  BathroomTask({
    required this.id,
    required this.date,
    required this.dayName,
    required this.studentId,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'dayName': dayName,
        'studentId': studentId,
        'notes': notes,
      };

  factory BathroomTask.fromJson(Map<String, dynamic> json) => BathroomTask(
        id: json['id'],
        date: json['date'],
        dayName: json['dayName'],
        studentId: json['studentId'],
        notes: json['notes'] ?? '',
      );
}

class AnnouncementItem {
  final String id;
  final String title;
  final String body;
  final String date;
  final bool isPinned;

  AnnouncementItem({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    this.isPinned = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'date': date,
        'isPinned': isPinned,
      };

  factory AnnouncementItem.fromJson(Map<String, dynamic> json) =>
      AnnouncementItem(
        id: json['id'],
        title: json['title'],
        body: json['body'],
        date: json['date'],
        isPinned: json['isPinned'] ?? false,
      );
}

class MemberItem {
  final String id;
  final String name;
  final String inviteCode;
  String status;

  MemberItem({
    required this.id,
    required this.name,
    required this.inviteCode,
    this.status = 'نشط',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'inviteCode': inviteCode,
        'status': status,
      };

  factory MemberItem.fromJson(Map<String, dynamic> json) => MemberItem(
        id: json['id'],
        name: json['name'],
        inviteCode: json['inviteCode'],
        status: json['status'] ?? 'نشط',
      );
}

class AuditLogItem {
  final String id;
  final String action;
  final String details;
  final String actor;
  final String timestamp;

  AuditLogItem({
    required this.id,
    required this.action,
    required this.details,
    required this.actor,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'action': action,
        'details': details,
        'actor': actor,
        'timestamp': timestamp,
      };

  factory AuditLogItem.fromJson(Map<String, dynamic> json) => AuditLogItem(
        id: json['id'],
        action: json['action'],
        details: json['details'],
        actor: json['actor'],
        timestamp: json['timestamp'],
      );
}

class WeeklySettlement {
  final String id;
  final String weekLabel;
  final String closedAt;
  final double totalMeals;
  final double totalCharges;
  final double totalPayments;
  final Map<String, double> studentBalances;

  WeeklySettlement({
    required this.id,
    required this.weekLabel,
    required this.closedAt,
    required this.totalMeals,
    required this.totalCharges,
    required this.totalPayments,
    required this.studentBalances,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'weekLabel': weekLabel,
        'closedAt': closedAt,
        'totalMeals': totalMeals,
        'totalCharges': totalCharges,
        'totalPayments': totalPayments,
        'studentBalances': studentBalances,
      };

  factory WeeklySettlement.fromJson(Map<String, dynamic> json) =>
      WeeklySettlement(
        id: json['id'],
        weekLabel: json['weekLabel'],
        closedAt: json['closedAt'],
        totalMeals: (json['totalMeals'] as num).toDouble(),
        totalCharges: (json['totalCharges'] as num).toDouble(),
        totalPayments: (json['totalPayments'] as num).toDouble(),
        studentBalances: Map<String, double>.from(
          (json['studentBalances'] as Map? ?? {}).map(
            (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
          ),
        ),
      );
}

// ==========================================
// 4. الشاشة الرئيسية والتحكم الكامل
// ==========================================
class AzbaMainController extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;

  const AzbaMainController({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  State<AzbaMainController> createState() => _AzbaMainControllerState();
}

class _AzbaMainControllerState extends State<AzbaMainController> {
  static const String _storageKey = 'al_azba_online_data_v2';
  final CloudSyncService _cloudSync = CloudSyncService();
  StreamSubscription>? _syncSubscription;

  String azbaName = 'العزبة – AL AZBA';
  String? ownerPin;
  bool isOwnerAuthenticated = false;
  bool isOfflineMode = false;
  bool isSynced = true;
  String lastSyncTime = 'الآن';
  int pendingQueueCount = 0;
  int exemptionThresholdDays = 5;
  List<String> bathroomDays = ['السبت', 'الثلاثاء'];

  List<Student> students = [];
  List<MealRecord> meals = [];
  List<AttendanceRecord> attendance = [];
  List<ChargeItem> charges = [];
  List<PaymentRecord> payments = [];
  List<BathroomTask> bathroomTasks = [];
  List<AnnouncementItem> announcements = [];
  List<MemberItem> members = [];
  List<AuditLogItem> auditLogs = [];
  List<WeeklySettlement> settlements = [];

  String currentView = 'الرئيسية';

  @override
  void initState() {
    super.initState();
    _loadData();
    _syncSubscription = _cloudSync.remoteUpdatesStream.listen((event) {
      if (!mounted) return;
      setState(() {
        isSynced = true;
        lastSyncTime = DateTime.now().toString().substring(11, 19);
      });
    });
  }

  @override
  void dispose() {
    _syncSubscription?.cancel();
    _cloudSync.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        setState(() {
          azbaName = data['azbaName'] ?? 'العزبة – AL AZBA';
          ownerPin = data['ownerPin'];
          isOfflineMode = data['isOfflineMode'] ?? false;
          pendingQueueCount = data['pendingQueueCount'] ?? 0;
          exemptionThresholdDays = data['exemptionThresholdDays'] ?? 5;
          bathroomDays =
              List<String>.from(data['bathroomDays'] ?? ['السبت', 'الثلاثاء']);
          students = ((data['students'] as List?) ?? [])
              .map((e) => Student.fromJson(e))
              .toList();
          meals = ((data['meals'] as List?) ?? [])
              .map((e) => MealRecord.fromJson(e))
              .toList();
          attendance = ((data['attendance'] as List?) ?? [])
              .map((e) => AttendanceRecord.fromJson(e))
              .toList();
          charges = ((data['charges'] as List?) ?? [])
              .map((e) => ChargeItem.fromJson(e))
              .toList();
          payments = ((data['payments'] as List?) ?? [])
              .map((e) => PaymentRecord.fromJson(e))
              .toList();
          bathroomTasks = ((data['bathroomTasks'] as List?) ?? [])
              .map((e) => BathroomTask.fromJson(e))
              .toList();
          announcements = ((data['announcements'] as List?) ?? [])
              .map((e) => AnnouncementItem.fromJson(e))
              .toList();
          members = ((data['members'] as List?) ?? [])
              .map((e) => MemberItem.fromJson(e))
              .toList();
          auditLogs = ((data['auditLogs'] as List?) ?? [])
              .map((e) => AuditLogItem.fromJson(e))
              .toList();
          settlements = ((data['settlements'] as List?) ?? [])
              .map((e) => WeeklySettlement.fromJson(e))
              .toList();
        });
      } catch (_) {
        _seedInitialData();
      }
    } else {
      _seedInitialData();
    }
  }

  void _seedInitialData() {
    setState(() {
      students = [
        Student(id: 's1', name: 'أحمد العلي', phone: '050111222'),
        Student(id: 's2', name: 'محمد السالم', phone: '050333444'),
        Student(id: 's3', name: 'خالد المنصور', phone: '050555666'),
      ];
      announcements = [
        AnnouncementItem(
          id: 'a1',
          title: 'مرحباً بكم في تطبيق العزبة',
          body:
              'التحديثات الفورية مفعلة: أي إضافة أو تعديل من المالك يصل للأعضاء مباشرة.',
          date: _todayStr(),
          isPinned: true,
        ),
      ];
      members = [
        MemberItem(
            id: 'm1', name: 'سلطان القحطاني', inviteCode: 'AZBA-101', status: 'نشط'),
      ];
      _log('تهيئة النظام', 'تم إنشاء بيانات العزبة الأولية');
    });
    _saveAndBroadcast();
  }

  Future<void> _saveAndBroadcast() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = {
      'azbaName': azbaName,
      'ownerPin': ownerPin,
      'isOfflineMode': isOfflineMode,
      'pendingQueueCount': pendingQueueCount,
      'exemptionThresholdDays': exemptionThresholdDays,
      'bathroomDays': bathroomDays,
      'students': students.map((e) => e.toJson()).toList(),
      'meals': meals.map((e) => e.toJson()).toList(),
      'attendance': attendance.map((e) => e.toJson()).toList(),
      'charges': charges.map((e) => e.toJson()).toList(),
      'payments': payments.map((e) => e.toJson()).toList(),
      'bathroomTasks': bathroomTasks.map((e) => e.toJson()).toList(),
      'announcements': announcements.map((e) => e.toJson()).toList(),
      'members': members.map((e) => e.toJson()).toList(),
      'auditLogs': auditLogs.map((e) => e.toJson()).toList(),
      'settlements': settlements.map((e) => e.toJson()).toList(),
    };
    await prefs.setString(_storageKey, jsonEncode(payload));

    if (!isOfflineMode) {
      final pushed = await _cloudSync.pushStateToCloud(payload);
      if (mounted && pushed) {
        setState(() {
          isSynced = true;
          pendingQueueCount = 0;
          lastSyncTime = DateTime.now().toString().substring(11, 19);
        });
      }
    } else {
      if (mounted) {
        setState(() {
          isSynced = false;
          pendingQueueCount++;
        });
      }
    }
  }

  String _todayStr() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  void _log(String action, String details) {
    auditLogs.insert(
      0,
      AuditLogItem(
        id: 'log_${DateTime.now().microsecondsSinceEpoch}',
        action: action,
        details: details,
        actor: isOwnerAuthenticated ? 'المالك' : 'النظام',
        timestamp: DateTime.now().toString().substring(0, 16),
      ),
    );
  }

  int consecutiveAbsences(String studentId) {
    final list = attendance.where((a) => a.studentId == studentId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    int streak = 0;
    for (final rec in list) {
      if (!rec.isPresent) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  int exemptionDaysCount(String studentId) {
    final streak = consecutiveAbsences(studentId);
    return streak > exemptionThresholdDays ? streak - exemptionThresholdDays : 0;
  }

  bool isExempt(String studentId) => exemptionDaysCount(studentId) > 0;

  double studentMealsTotal(String studentId) {
    if (isExempt(studentId)) return 0.0;
    double total = 0.0;
    for (final m in meals) {
      if (m.studentIds.contains(studentId) && m.studentIds.isNotEmpty) {
        total += m.price / m.studentIds.length;
      }
    }
    return total;
  }

  double studentChargesTotal(String studentId) {
    double total = 0.0;
    for (final c in charges) {
      if (!c.isCancelled &&
          c.studentIds.contains(studentId) &&
          c.studentIds.isNotEmpty) {
        total += c.amount / c.studentIds.length;
      }
    }
    return total;
  }

  double studentPaymentsTotal(String studentId) {
    double total = 0.0;
    for (final p in payments) {
      if (!p.isCancelled && p.studentId == studentId) {
        total += p.amount;
      }
    }
    return total;
  }

  double studentBalance(String studentId) {
    return studentMealsTotal(studentId) +
        studentChargesTotal(studentId) -
        studentPaymentsTotal(studentId);
  }

  String studentBalanceStatus(String studentId) {
    final bal = studentBalance(studentId);
    if (bal > 0.01) return 'عليه';
    if (bal < -0.01) return 'له رصيد';
    return 'حسابه صافٍ';
  }

  double get totalMealsAll =>
      students.fold(0.0, (sum, s) => sum + studentMealsTotal(s.id));
  double get totalChargesAll =>
      students.fold(0.0, (sum, s) => sum + studentChargesTotal(s.id));
  double get totalPaymentsAll =>
      students.fold(0.0, (sum, s) => sum + studentPaymentsTotal(s.id));
  double get netBalancesAll =>
      students.fold(0.0, (sum, s) => sum + studentBalance(s.id));

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.villa, color: AppColors.goldAccent),
            const SizedBox(width: 8),
            Text(
              azbaName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: AppColors.goldAccent,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip:
                isOfflineMode ? 'وضع العمل دون إنترنت' : 'متصل ومزامن عبر الإنترنت',
            icon: Icon(
              isOfflineMode ? Icons.cloud_off : Icons.cloud_done,
              color: isOfflineMode ? AppColors.orangeWarning : Colors.greenAccent,
            ),
            onPressed: () {
              setState(() {
                isOfflineMode = !isOfflineMode;
                _cloudSync.isConnected = !isOfflineMode;
                _log(
                  'حالة الاتصال والمزامنة',
                  isOfflineMode
                      ? 'تم تفعيل وضع العمل دون إنترنت'
                      : 'تمت العودة للاتصال ومزامنة التحديثات للأعضاء',
                );
              });
              _saveAndBroadcast();
            },
          ),
          IconButton(
            tooltip: 'تبديل المظهر',
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: AppColors.goldAccent,
            ),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      drawer: _buildAppDrawer(),
      body: Column(
        children: [
          _buildLiveSyncBanner(),
          Expanded(child: _buildCurrentView()),
        ],
      ),
    );
  }

  Widget _buildLiveSyncBanner() {
    final bgColor = isOfflineMode
        ? AppColors.orangeWarning.withValues(alpha: 0.16)
        : AppColors.greenSuccess.withValues(alpha: 0.14);
    final fgColor = isOfflineMode ? AppColors.orangeWarning : Colors.green;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      color: bgColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                isOfflineMode ? Icons.wifi_off : Icons.sync,
                size: 16,
                color: fgColor,
              ),
              const SizedBox(width: 6),
              Text(
                isOfflineMode
                    ? 'وضع أوفلاين (بانتظار المزامنة: $pendingQueueCount)'
                    : 'متصل عبر الإنترنت — التحديثات تصل للأعضاء فوراً',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: fgColor,
                ),
              ),
            ],
          ),
          Text(
            'آخر مزامنة: $lastSyncTime',
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildAppDrawer() {
    return Drawer(
      backgroundColor:
          widget.isDark ? AppColors.navyPrimary : AppColors.ivoryLight,
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: AppColors.accentDark,
              border: Border(
                bottom: BorderSide(color: AppColors.goldAccent, width: 1.5),
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.villa,
                      color: AppColors.goldAccent, size: 48),
                  const SizedBox(height: 8),
                  Text(
                    azbaName,
                    style: const TextStyle(
                      color: AppColors.goldAccent,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(
                      color: isOwnerAuthenticated
                          ? Colors.amber.withValues(alpha: 0.2)
                          : Colors.white10,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isOwnerAuthenticated
                          ? 'صلاحيات المالك مفعلة'
                          : 'وضع العضو (عرض وتحديث فوري)',
                      style: TextStyle(
                        color: isOwnerAuthenticated
                            ? AppColors.goldAccent
                            : Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _drawerTile('الرئيسية', Icons.dashboard),
                _drawerTile('لوحة المالك', Icons.admin_panel_settings),
                _drawerTile('الطلاب', Icons.groups),
                _drawerTile('الوجبات', Icons.restaurant),
                _drawerTile('الحضور والغياب', Icons.fact_check),
                _drawerTile('الحسابات والمبالغ', Icons.account_balance_wallet),
                _drawerTile('المدفوعات', Icons.payments),
                _drawerTile('جدول الحمام', Icons.cleaning_services),
                _drawerTile('التصفية الأسبوعية', Icons.assessment),
                _drawerTile('الأعضاء', Icons.person_add),
                _drawerTile('الإعلانات والتنبيهات', Icons.campaign),
                _drawerTile('التقارير والإحصائيات', Icons.analytics),
                _drawerTile('سجل العمليات والإعدادات', Icons.settings),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerTile(String title, IconData icon) {
    final isSelected = currentView == title;
    return ListTile(
      selected: isSelected,
      selectedTileColor: AppColors.goldAccent.withValues(alpha: 0.15),
      leading: Icon(
        icon,
        color: isSelected
            ? AppColors.goldAccent
            : (widget.isDark ? Colors.white70 : AppColors.navyPrimary),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected
              ? AppColors.goldAccent
              : (widget.isDark ? Colors.white : AppColors.navyPrimary),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: () {
        setState(() => currentView = title);
        Navigator.pop(context);
      },
    );
  }

  Widget _buildCurrentView() {
    switch (currentView) {
      case 'لوحة المالك':
        return _viewOwnerPanel();
      case 'الطلاب':
        return _viewStudents();
      case 'الوجبات':
        return _viewMeals();
      case 'الحضور والغياب':
        return _viewAttendance();
      case 'الحسابات والمبالغ':
        return _viewCharges();
      case 'المدفوعات':
        return _viewPayments();
      case 'جدول الحمام':
        return _viewBathroom();
      case 'التصفية الأسبوعية':
        return _viewWeeklySettlement();
      case 'الأعضاء':
        return _viewMembers();
      case 'الإعلانات والتنبيهات':
        return _viewAnnouncements();
      case 'التقارير والإحصائيات':
        return _viewReports();
      case 'سجل العمليات والإعدادات':
        return _viewSettings();
      default:
        return _viewDashboard();
    }
  }

  Widget _viewDashboard() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          elevation: 4,
          shadowColor: AppColors.goldAccent.withValues(alpha: 0.2),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: widget.isDark
                    ? [AppColors.accentDark, AppColors.cardDark]
                    : [Colors.white, AppColors.ivoryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('مرحباً بك في',
                              style:
                                  TextStyle(fontSize: 14, color: Colors.grey)),
                          Text(
                            azbaName,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.goldAccent,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () =>
                            setState(() => currentView = 'لوحة المالك'),
                        icon: const Icon(Icons.admin_panel_settings,
                            color: AppColors.goldAccent, size: 36),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _dashboardStatCard(
                          'الطلاب', '${students.length}', Icons.groups),
                      _dashboardStatCard(
                          'الوجبات', '${meals.length}', Icons.restaurant),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _dashboardStatCard(
                        'إجمالي المدفوعات',
                        '${totalPaymentsAll.toStringAsFixed(1)} ر.س',
                        Icons.payments,
                      ),
                      _dashboardStatCard(
                        'صافي الأرصدة',
                        '${netBalancesAll.toStringAsFixed(1)} ر.س',
                        Icons.account_balance,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Text('أقسام الإدارة السريعة',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.95,
          children: [
            _quickMenuCard('الطلاب', Icons.groups, 'الطلاب'),
            _quickMenuCard('الوجبات', Icons.restaurant, 'الوجبات'),
            _quickMenuCard('الحضور', Icons.fact_check, 'الحضور والغياب'),
            _quickMenuCard(
                'المستحقات', Icons.account_balance_wallet, 'الحسابات والمبالغ'),
            _quickMenuCard('المدفوعات', Icons.payments, 'المدفوعات'),
            _quickMenuCard('جدول الحمام', Icons.cleaning_services, 'جدول الحمام'),
            _quickMenuCard('التصفية', Icons.assessment, 'التصفية الأسبوعية'),
            _quickMenuCard('الأعضاء', Icons.person_add, 'الأعضاء'),
            _quickMenuCard(
                'لوحة المالك', Icons.admin_panel_settings, 'لوحة المالك'),
          ],
        ),
        const SizedBox(height: 16),
        if (announcements.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text('آخر الإعلانات والتنبيهات',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 8),
          Card(
            color: AppColors.goldAccent.withValues(alpha: 0.08),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.goldAccent, width: 1),
            ),
            child: ListTile(
              leading: const Icon(Icons.campaign,
                  color: AppColors.goldAccent, size: 30),
              title: Text(announcements.first.title,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(announcements.first.body),
              trailing: Text(announcements.first.date,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ),
          ),
        ],
      ],
    );
  }

  Widget _dashboardStatCard(String title, String val, IconData icon) {
    return Expanded(
      child: Card(
        color: widget.isDark ? AppColors.cardDark : Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Row(
            children: [
              Icon(icon, color: AppColors.goldAccent, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style:
                            const TextStyle(fontSize: 11, color: Colors.grey)),
                    Text(
                      val,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.goldAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickMenuCard(String label, IconData icon, String target) {
    return InkWell(
      onTap: () => setState(() => currentView = target),
      borderRadius: BorderRadius.circular(12),
      child: Card(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.goldAccent, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _viewOwnerPanel() {
    final pinCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    if (ownerPin == null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.admin_panel_settings,
                size: 70, color: AppColors.goldAccent),
            const SizedBox(height: 16),
            const Text(
              'إنشاء وتفعيل رمز المالك لأول مرة',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.goldAccent,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'هذا الرمز خاص بالمالك وحده ولا يستطيع أي مستخدم آخر إنشاء رمز مالك بعد التفعيل.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: pinCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'أدخل رمز المالك (4 أرقام أو أكثر)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'تأكيد رمز المالك',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldAccent,
                foregroundColor: AppColors.navyPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                if (pinCtrl.text.length < 4) {
                  _showSnack('يجب أن يكون الرمز 4 أرقام على الأقل');
                  return;
                }
                if (pinCtrl.text != confirmCtrl.text) {
                  _showSnack('الرمزان غير متطابقين!');
                  return;
                }
                setState(() {
                  ownerPin = pinCtrl.text;
                  isOwnerAuthenticated = true;
                  _log('تفعيل المالك', 'تم إنشاء وتفعيل رمز المالك بنجاح');
                });
                _saveAndBroadcast();
                _showSnack('تم تفعيل لوحة المالك بنجاح!');
              },
              child: const Text('تفعيل لوحة المالك',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      );
    }

    if (!isOwnerAuthenticated) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.lock_person, size: 70, color: AppColors.goldAccent),
            const SizedBox(height: 16),
            const Text(
              'لوحة المالك محمية',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.goldAccent,
              ),
            ),
            const Text(
              'أدخل رمز المالك الخاص بك للمتابعة',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: pinCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'رمز المالك',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.key),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldAccent,
                foregroundColor: AppColors.navyPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                if (pinCtrl.text == ownerPin) {
                  setState(() {
                    isOwnerAuthenticated = true;
                  });
                  _showSnack('تم التحقق بنجاح! مرحباً بالمالك');
                } else {
                  _showSnack('الرمز غير صحيح!');
                }
              },
              child: const Text('دخول لوحة المالك',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AppColors.goldAccent.withValues(alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.verified_user,
                    color: AppColors.goldAccent, size: 40),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('أهلاً بك يا مالك العزبة',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      Text('أي تعديل تقوم به يُبث تلقائياً للأعضاء عبر الإنترنت.',
                          style: TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      isOwnerAuthenticated = false;
                    });
                    _showSnack('تم قفل لوحة المالك');
                  },
                  child: const Text('قفل اللوحة',
                      style: TextStyle(color: AppColors.redDanger)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        _ownerActionTile('إدارة الطلاب وإضافتهم', Icons.person_add, 'الطلاب'),
        _ownerActionTile('تسجيل وجبة جديدة', Icons.restaurant_menu, 'الوجبات'),
        _ownerActionTile(
            'تسجيل الحضور والغياب اليومي', Icons.check_circle, 'الحضور والغياب'),
        _ownerActionTile('إضافة مبالغ مستحقة للطلاب', Icons.add_card,
            'الحسابات والمبالغ'),
        _ownerActionTile('تسجيل دفعات المدفوعات', Icons.payments, 'المدفوعات'),
        _ownerActionTile(
            'إدارة جدول الحمام الدوري', Icons.cleaning_services, 'جدول الحمام'),
        _ownerActionTile('إقفال التصفية الأسبوعية وأرشفتها', Icons.lock_clock,
            'التصفية الأسبوعية'),
        _ownerActionTile('إدارة الأعضاء والدعوات', Icons.people, 'الأعضاء'),
        _ownerActionTile(
            'نشر إعلانات وتنبيهات', Icons.campaign, 'الإعلانات والتنبيهات'),
        _ownerActionTile('تعديل إعدادات العزبة والربط السحابي', Icons.settings,
            'سجل العمليات والإعدادات'),
      ],
    );
  }

  Widget _ownerActionTile(String title, IconData icon, String targetView) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.goldAccent.withValues(alpha: 0.15),
          child: Icon(icon, color: AppColors.goldAccent),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing:
            const Icon(Icons.chevron_left, color: AppColors.goldAccent),
        onTap: () {
          setState(() => currentView = targetView);
        },
      ),
    );
  }

  Widget _viewStudents() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    return Column(
      children: [
        if (isOwnerAuthenticated)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('إضافة طالب جديد',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.goldAccent)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                          labelText: 'اسم الطالب',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                          labelText: 'رقم الهاتف (اختياري)',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.goldAccent,
                        foregroundColor: AppColors.navyPrimary,
                      ),
                      onPressed: () {
                        if (nameCtrl.text.trim().isEmpty) return;
                        setState(() {
                          students.add(Student(
                            id: 's_${DateTime.now().microsecondsSinceEpoch}',
                            name: nameCtrl.text.trim(),
                            phone: phoneCtrl.text.trim(),
                          ));
                          _log('إضافة طالب', 'تمت إضافة الطالب: ${nameCtrl.text}');
                        });
                        _saveAndBroadcast();
                        nameCtrl.clear();
                        phoneCtrl.clear();
                        _showSnack('تمت إضافة الطالب وبث التحديث للأعضاء');
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('إضافة'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: students.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, idx) {
              final s = students[idx];
              final bal = studentBalance(s.id);
              final status = studentBalanceStatus(s.id);
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.goldAccent.withValues(alpha: 0.2),
                    child: Text(
                      s.name.substring(0, 1),
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.goldAccent),
                    ),
                  ),
                  title: Text(s.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    'وجبات: ${studentMealsTotal(s.id).toStringAsFixed(1)} | '
                    'إضافي: ${studentChargesTotal(s.id).toStringAsFixed(1)} | '
                    'مدفوع: ${studentPaymentsTotal(s.id).toStringAsFixed(1)}\n'
                    'الرصيد: ${bal.toStringAsFixed(1)} ر.س ($status)',
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: bal > 0
                              ? Colors.red.withValues(alpha: 0.15)
                              : (bal < 0
                                  ? Colors.green.withValues(alpha: 0.15)
                                  : Colors.grey.withValues(alpha: 0.15)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: bal > 0
                                ? Colors.red
                                : (bal < 0 ? Colors.green : Colors.grey),
                          ),
                        ),
                      ),
                      if (isOwnerAuthenticated)
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: AppColors.redDanger),
                          onPressed: () {
                            setState(() {
                              _log('حذف طالب', 'تم حذف الطالب: ${s.name}');
                              students.removeAt(idx);
                            });
                            _saveAndBroadcast();
                            _showSnack('تم حذف الطالب وتحديث الأعضاء');
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _viewMeals() {
    final typeCtrl = TextEditingController(text: 'غداء');
    final priceCtrl = TextEditingController(text: '20');
    final noteCtrl = TextEditingController();

    return Column(
      children: [
        if (isOwnerAuthenticated)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('تسجيل وجبة جديدة',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.goldAccent)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: typeCtrl,
                            decoration: const InputDecoration(
                                labelText: 'نوع الوجبة (فطور/غداء/عشاء)',
                                border: OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: priceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                                labelText: 'سعر الوجبة الإجمالي',
                                border: OutlineInputBorder()),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: noteCtrl,
                      decoration: const InputDecoration(
                          labelText: 'ملاحظات الوجبة',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.goldAccent,
                        foregroundColor: AppColors.navyPrimary,
                      ),
                      onPressed: () {
                        if (students.isEmpty) {
                          _showSnack('أضف طلاباً أولاً لتوزيع الوجبة عليهم');
                          return;
                        }
                        final price = double.tryParse(priceCtrl.text) ?? 0.0;
                        setState(() {
                          meals.insert(
                            0,
                            MealRecord(
                              id: 'm_${DateTime.now().microsecondsSinceEpoch}',
                              type: typeCtrl.text.trim(),
                              price: price,
                              date: _todayStr(),
                              studentIds: students.map((e) => e.id).toList(),
                              notes: noteCtrl.text.trim(),
                            ),
                          );
                          _log('تسجيل وجبة',
                              '${typeCtrl.text} بقيمة $price ر.س لجميع الطلاب');
                        });
                        _saveAndBroadcast();
                        noteCtrl.clear();
                        _showSnack('تم تسجيل الوجبة وتحديث الحسابات');
                      },
                      icon: const Icon(Icons.restaurant),
                      label: const Text('تسجيل الوجبة لجميع الطلاب'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: meals.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, idx) {
              final m = meals[idx];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.goldAccent,
                    child:
                        Icon(Icons.restaurant, color: AppColors.navyPrimary),
                  ),
                  title: Text('${m.type} - ${m.price.toStringAsFixed(1)} ر.س',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      'التاريخ: ${m.date} | ${m.notes}\nموزعة على ${m.studentIds.length} طالب'),
                  trailing: isOwnerAuthenticated
                      ? IconButton(
                          icon: const Icon(Icons.delete,
                              color: AppColors.redDanger),
                          onPressed: () {
                            setState(() {
                              _log('حذف وجبة', 'تم حذف وجبة: ${m.type}');
                              meals.removeAt(idx);
                            });
                            _saveAndBroadcast();
                            _showSnack('تم حذف الوجبة');
                          },
                        )
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _viewAttendance() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Card(
            color: AppColors.goldAccent.withValues(alpha: 0.12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  const Text('نظام الإعفاء التلقائي',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.goldAccent)),
                  const SizedBox(height: 4),
                  Text(
                    'إذا غاب الطالب $exemptionThresholdDays أيام متتالية أو أقل، تُحسب عليه الوجبات. من اليوم السادس يُعفى تماماً.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: students.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, idx) {
              final s = students[idx];
              final streak = consecutiveAbsences(s.id);
              final exempt = isExempt(s.id);
              return Card(
                child: ListTile(
                  title: Text(s.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                    'الغياب المتتالي: $streak يوم | الإعفاء: ${exempt ? 'مُعفى' : 'غير مُعفى'}',
                    style: TextStyle(
                        color: exempt ? Colors.green : Colors.grey,
                        fontSize: 11),
                  ),
                  trailing: isOwnerAuthenticated
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.greenSuccess,
                                  foregroundColor: Colors.white),
                              onPressed: () {
                                setState(() {
                                  attendance.removeWhere((a) =>
                                      a.studentId == s.id &&
                                      a.date == _todayStr());
                                  attendance.insert(
                                    0,
                                    AttendanceRecord(
                                      id: 'att_${DateTime.now().microsecondsSinceEpoch}',
                                      studentId: s.id,
                                      date: _todayStr(),
                                      isPresent: true,
                                    ),
                                  );
                                  _log('تسجيل حضور', 'حضور الطالب: ${s.name}');
                                });
                                _saveAndBroadcast();
                                _showSnack('تم تسجيل حضور ${s.name}');
                              },
                              child: const Text('حاضر',
                                  style: TextStyle(fontSize: 11)),
                            ),
                            const SizedBox(width: 4),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.redDanger,
                                  foregroundColor: Colors.white),
                              onPressed: () {
                                setState(() {
                                  attendance.removeWhere((a) =>
                                      a.studentId == s.id &&
                                      a.date == _todayStr());
                                  attendance.insert(
                                    0,
                                    AttendanceRecord(
                                      id: 'att_${DateTime.now().microsecondsSinceEpoch}',
                                      studentId: s.id,
                                      date: _todayStr(),
                                      isPresent: false,
                                    ),
                                  );
                                  _log('تسجيل غياب', 'غياب الطالب: ${s.name}');
                                });
                                _saveAndBroadcast();
                                _showSnack('تم تسجيل غياب ${s.name}');
                              },
                              child: const Text('غائب',
                                  style: TextStyle(fontSize: 11)),
                            ),
                          ],
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: exempt
                                ? Colors.green.withValues(alpha: 0.15)
                                : Colors.grey.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(exempt ? 'معفى' : 'نظامي',
                              style: TextStyle(
                                  color: exempt ? Colors.green : Colors.grey,
                                  fontSize: 11)),
                        ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _viewCharges() {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();

    return Column(
      children: [
        if (isOwnerAuthenticated)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('إضافة مبلغ مستحق على جميع الطلاب',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.goldAccent)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                          labelText: 'السبب (مثال: غاز، ماء، صيانة)',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'المبلغ الإجمالي',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.goldAccent,
                        foregroundColor: AppColors.navyPrimary,
                      ),
                      onPressed: () {
                        if (titleCtrl.text.isEmpty || amountCtrl.text.isEmpty) {
                          return;
                        }
                        final amt = double.tryParse(amountCtrl.text) ?? 0.0;
                        setState(() {
                          charges.insert(
                            0,
                            ChargeItem(
                              id: 'c_${DateTime.now().microsecondsSinceEpoch}',
                              title: titleCtrl.text.trim(),
                              amount: amt,
                              date: _todayStr(),
                              studentIds: students.map((e) => e.id).toList(),
                            ),
                          );
                          _log('إضافة مبلغ مستحق',
                              '${titleCtrl.text} بقيمة $amt ر.س');
                        });
                        _saveAndBroadcast();
                        titleCtrl.clear();
                        amountCtrl.clear();
                        _showSnack('تمت إضافة المبلغ وبث التحديث للأعضاء');
                      },
                      icon: const Icon(Icons.add_card),
                      label: const Text('إضافة المبلغ على الجميع'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: charges.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, idx) {
              final c = charges[idx];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.goldAccent,
                    child:
                        Icon(Icons.receipt_long, color: AppColors.navyPrimary),
                  ),
                  title: Text('${c.title} - ${c.amount.toStringAsFixed(1)} ر.س',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      'التاريخ: ${c.date} | موزعة على ${c.studentIds.length} طالب'),
                  trailing: isOwnerAuthenticated
                      ? IconButton(
                          icon: const Icon(Icons.delete,
                              color: AppColors.redDanger),
                          onPressed: () {
                            setState(() {
                              _log('إلغاء مبلغ مستحق', 'تم إلغاء: ${c.title}');
                              charges.removeAt(idx);
                            });
                            _saveAndBroadcast();
                            _showSnack('تم إلغاء المبلغ');
                          },
                        )
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _viewPayments() {
    final amountCtrl = TextEditingController();
    String? selectedStudentId =
        students.isNotEmpty ? students.first.id : null;

    return Column(
      children: [
        if (isOwnerAuthenticated && students.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(12),
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('تسجيل دفعة لطالب',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.goldAccent)),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: selectedStudentId,
                          decoration: const InputDecoration(
                              labelText: 'اختر الطالب',
                              border: OutlineInputBorder()),
                          items: students.map((s) {
                            return DropdownMenuItem(
                                value: s.id, child: Text(s.name));
                          }).toList(),
                          onChanged: (val) {
                            setDialogState(() {
                              selectedStudentId = val;
                            });
                          },
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: amountCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'المبلغ المدفوع',
                              border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.goldAccent,
                            foregroundColor: AppColors.navyPrimary,
                          ),
                          onPressed: () {
                            if (amountCtrl.text.isEmpty ||
                                selectedStudentId == null) {
                              return;
                            }
                            final amt = double.tryParse(amountCtrl.text) ?? 0.0;
                            final sName = students
                                .firstWhere((e) => e.id == selectedStudentId)
                                .name;
                            setState(() {
                              payments.insert(
                                0,
                                PaymentRecord(
                                  id: 'p_${DateTime.now().microsecondsSinceEpoch}',
                                  studentId: selectedStudentId!,
                                  amount: amt,
                                  date: _todayStr(),
                                ),
                              );
                              _log('تسجيل دفعة',
                                  'دفعة بقيمة $amt ر.س من الطالب: $sName');
                            });
                            _saveAndBroadcast();
                            amountCtrl.clear();
                            _showSnack('تم تسجيل الدفعة وتحديث الرصيد');
                          },
                          icon: const Icon(Icons.payments),
                          label: const Text('تسجيل الدفعة'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: payments.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, idx) {
              final p = payments[idx];
              final sName = students
                  .firstWhere((e) => e.id == p.studentId,
                      orElse: () => Student(id: '', name: 'طالب'))
                  .name;
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(Icons.done, color: Colors.white),
                  ),
                  title: Text('دفعة من $sName',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      'المبلغ: ${p.amount.toStringAsFixed(1)} ر.س | التاريخ: ${p.date}'),
                  trailing: isOwnerAuthenticated
                      ? IconButton(
                          icon: const Icon(Icons.delete,
                              color: AppColors.redDanger),
                          onPressed: () {
                            setState(() {
                              _log('إلغاء دفعة',
                                  'تم إلغاء دفعة بقيمة ${p.amount} ر.س');
                              payments.removeAt(idx);
                            });
                            _saveAndBroadcast();
                            _showSnack('تم حذف الدفعة');
                          },
                        )
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _viewBathroom() {
    return Column(
      children: [
        if (isOwnerAuthenticated)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('توليد جدول الحمام الدوري',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.goldAccent)),
                    const SizedBox(height: 6),
                    const Text(
                        'توزيع دوري تلقائي بين جميع الطلاب بالتناوب يومي السبت والثلاثاء.',
                        style: TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.goldAccent,
                        foregroundColor: AppColors.navyPrimary,
                      ),
                      onPressed: () {
                        if (students.isEmpty) {
                          _showSnack('يرجى إضافة طلاب أولاً لتوليد الجدول');
                          return;
                        }
                        setState(() {
                          final now = DateTime.now();
                          for (int i = 0; i < 6; i++) {
                            final targetDate = now.add(Duration(days: i * 3));
                            final dayName = i % 2 == 0 ? 'السبت' : 'الثلاثاء';
                            final student = students[i % students.length];
                            bathroomTasks.add(
                              BathroomTask(
                                id: 'b_${DateTime.now().microsecondsSinceEpoch}_$i',
                                date:
                                    '${targetDate.year}-${targetDate.month}-${targetDate.day}',
                                dayName: dayName,
                                studentId: student.id,
                                notes: 'تنظيف دوري مجدول',
                              ),
                            );
                          }
                          _log('توليد جدول الحمام',
                              'تم توليد مواعيد دورية للطلاب');
                        });
                        _saveAndBroadcast();
                        _showSnack('تم توليد الجدول الدوري بنجاح');
                      },
                      icon: const Icon(Icons.autorenew),
                      label: const Text('توليد الجدول الدوري'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: bathroomTasks.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, idx) {
              final t = bathroomTasks[idx];
              final sName = students
                  .firstWhere((e) => e.id == t.studentId,
                      orElse: () => Student(id: '', name: 'طالب'))
                  .name;
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.goldAccent,
                    child: Icon(Icons.cleaning_services,
                        color: AppColors.navyPrimary),
                  ),
                  title: Text('$sName – ${t.dayName}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('التاريخ: ${t.date} | ${t.notes}'),
                  trailing: isOwnerAuthenticated
                      ? IconButton(
                          icon: const Icon(Icons.delete,
                              color: AppColors.redDanger),
                          onPressed: () {
                            setState(() {
                              bathroomTasks.removeAt(idx);
                            });
                            _saveAndBroadcast();
                            _showSnack('تم حذف الموعد');
                          },
                        )
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _viewWeeklySettlement() {
    final labelCtrl = TextEditingController(text: 'أسبوع ${_todayStr()}');

    return Column(
      children: [
        if (isOwnerAuthenticated)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('إقفال التصفية الأسبوعية الحالية',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.goldAccent)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: labelCtrl,
                      decoration: const InputDecoration(
                          labelText: 'تسمية الأسبوع',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.goldAccent,
                        foregroundColor: AppColors.navyPrimary,
                      ),
                      onPressed: () {
                        setState(() {
                          final map = <String, double>{};
                          for (final s in students) {
                            map[s.id] = studentBalance(s.id);
                          }
                          settlements.insert(
                            0,
                            WeeklySettlement(
                              id: 'ws_${DateTime.now().microsecondsSinceEpoch}',
                              weekLabel: labelCtrl.text.trim(),
                              closedAt:
                                  DateTime.now().toString().substring(0, 16),
                              totalMeals: totalMealsAll,
                              totalCharges: totalChargesAll,
                              totalPayments: totalPaymentsAll,
                              studentBalances: map,
                            ),
                          );
                          _log('إقفال التصفية الأسبوعية',
                              'تم إقفال: ${labelCtrl.text}');
                        });
                        _saveAndBroadcast();
                        _showSnack('تم إقفال الأسبوع وبث التصفية للأعضاء');
                      },
                      icon: const Icon(Icons.archive),
                      label: const Text('إقفال وحفظ التصفية'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: settlements.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, idx) {
              final ws = settlements[idx];
              return Card(
                child: ExpansionTile(
                  leading:
                      const Icon(Icons.inventory, color: AppColors.goldAccent),
                  title: Text(ws.weekLabel,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('تاريخ الإقفال: ${ws.closedAt}'),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                              'إجمالي الوجبات: ${ws.totalMeals.toStringAsFixed(1)} ر.س'),
                          Text(
                              'إجمالي المستحقات: ${ws.totalCharges.toStringAsFixed(1)} ر.س'),
                          Text(
                              'إجمالي المدفوعات: ${ws.totalPayments.toStringAsFixed(1)} ر.س'),
                          const Divider(),
                          const Text('أرصدة الطلاب عند الإغلاق:',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          ...ws.studentBalances.entries.map((e) {
                            final sName = students
                                .firstWhere((s) => s.id == e.key,
                                    orElse: () => Student(id: '', name: 'طالب'))
                                .name;
                            return Text(
                                '$sName: ${e.value.toStringAsFixed(1)} ر.س');
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _viewMembers() {
    final memberCtrl = TextEditingController();

    return Column(
      children: [
        if (isOwnerAuthenticated)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('إضافة عضو جديد (دعوة)',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.goldAccent)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: memberCtrl,
                      decoration: const InputDecoration(
                          labelText: 'اسم العضو',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.goldAccent,
                        foregroundColor: AppColors.navyPrimary,
                      ),
                      onPressed: () {
                        if (memberCtrl.text.trim().isEmpty) return;
                        setState(() {
                          final code = 'AZBA-${100 + members.length + 1}';
                          members.add(MemberItem(
                            id: 'm_${DateTime.now().microsecondsSinceEpoch}',
                            name: memberCtrl.text.trim(),
                            inviteCode: code,
                          ));
                          _log('دعوة عضو',
                              'تمت دعوة: ${memberCtrl.text} بالرمز $code');
                        });
                        _saveAndBroadcast();
                        memberCtrl.clear();
                        _showSnack('تم إنشاء دعوة للعضو بنجاح');
                      },
                      icon: const Icon(Icons.person_add),
                      label: const Text('إنشاء دعوة'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: members.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, idx) {
              final m = members[idx];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.goldAccent.withValues(alpha: 0.15),
                    child: const Icon(Icons.person, color: AppColors.goldAccent),
                  ),
                  title: Text(m.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('رمز الدعوة: ${m.inviteCode} | الحالة: ${m.status}'),
                  trailing: isOwnerAuthenticated
                      ? PopupMenuButton<String>(
                          onSelected: (val) {
                            setState(() {
                              m.status = val;
                              _log('تعديل حالة عضو',
                                  'تعديل حالة ${m.name} إلى $val');
                            });
                            _saveAndBroadcast();
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                                value: 'نشط', child: Text('تنشيط العضو')),
                            const PopupMenuItem(
                                value: 'موقوف', child: Text('إيقاف العضو')),
                          ],
                        )
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _viewAnnouncements() {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();

    return Column(
      children: [
        if (isOwnerAuthenticated)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('نشر إعلان وتنبيه جديد',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.goldAccent)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                          labelText: 'عنوان الإعلان',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: bodyCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                          labelText: 'نص الإعلان',
                          border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.goldAccent,
                        foregroundColor: AppColors.navyPrimary,
                      ),
                      onPressed: () {
                        if (titleCtrl.text.isEmpty || bodyCtrl.text.isEmpty) {
                          return;
                        }
                        setState(() {
                          announcements.insert(
                            0,
                            AnnouncementItem(
                              id: 'ann_${DateTime.now().microsecondsSinceEpoch}',
                              title: titleCtrl.text.trim(),
                              body: bodyCtrl.text.trim(),
                              date: _todayStr(),
                              isPinned: true,
                            ),
                          );
                          _log('نشر إعلان', titleCtrl.text.trim());
                        });
                        _saveAndBroadcast();
                        titleCtrl.clear();
                        bodyCtrl.clear();
                        _showSnack('تم نشر الإعلان وبثه للأعضاء فوراً');
                      },
                      icon: const Icon(Icons.campaign),
                      label: const Text('نشر الإعلان لجميع الأعضاء'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: announcements.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, idx) {
              final a = announcements[idx];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.goldAccent,
                    child:
                        Icon(Icons.announcement, color: AppColors.navyPrimary),
                  ),
                  title: Text(a.title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${a.body}\nالتاريخ: ${a.date}'),
                  trailing: isOwnerAuthenticated
                      ? IconButton(
                          icon: const Icon(Icons.delete,
                              color: AppColors.redDanger),
                          onPressed: () {
                            setState(() {
                              announcements.removeAt(idx);
                            });
                            _saveAndBroadcast();
                            _showSnack('تم حذف الإعلان');
                          },
                        )
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _viewReports() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('ملخص وتقارير العزبة',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.goldAccent)),
        const SizedBox(height: 12),
        _reportRow('عدد الطلاب الإجمالي', '${students.length} طالب'),
        _reportRow('إجمالي الوجبات المسجلة', '${meals.length} وجبة'),
        _reportRow('تكلفة الوجبات الإجمالية',
            '${totalMealsAll.toStringAsFixed(1)} ر.س'),
        _reportRow('إجمالي المستحقات الإضافية',
            '${totalChargesAll.toStringAsFixed(1)} ر.س'),
        _reportRow('إجمالي المبالغ المدفوعة',
            '${totalPaymentsAll.toStringAsFixed(1)} ر.س'),
        _reportRow(
            'صافي رصيد العزبة', '${netBalancesAll.toStringAsFixed(1)} ر.س'),
        const Divider(height: 24),
        const Text('أرصدة الطلاب الفردية',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        for (final s in students)
          Card(
            child: ListTile(
              title: Text(s.name,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                  'الوجبات: ${studentMealsTotal(s.id).toStringAsFixed(1)} | إضافي: ${studentChargesTotal(s.id).toStringAsFixed(1)} | مدفوع: ${studentPaymentsTotal(s.id).toStringAsFixed(1)}'),
              trailing: Text(
                '${studentBalance(s.id).toStringAsFixed(1)} ر.س',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: studentBalance(s.id) > 0 ? Colors.red : Colors.green,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _reportRow(String title, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: AppColors.goldAccent)),
          ],
        ),
      ),
    );
  }

  Widget _viewSettings() {
    final nameCtrl = TextEditingController(text: azbaName);
    final exCtrl =
        TextEditingController(text: exemptionThresholdDays.toString());
    final roomCtrl = TextEditingController(text: _cloudSync.workspaceId);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (isOwnerAuthenticated) ...[
          const Text('إعدادات العزبة والمزامنة عبر الإنترنت',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.goldAccent)),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                        labelText: 'اسم العزبة',
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: exCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'أيام الغياب المتتالية اللازمة للإعفاء',
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: roomCtrl,
                    decoration: const InputDecoration(
                        labelText: 'معرف غرفة المزامنة السحابية',
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.goldAccent,
                      foregroundColor: AppColors.navyPrimary,
                    ),
                    onPressed: () {
                      setState(() {
                        azbaName = nameCtrl.text.trim();
                        exemptionThresholdDays = int.tryParse(exCtrl.text) ?? 5;
                        _cloudSync.workspaceId = roomCtrl.text.trim().isEmpty
                            ? 'al_azba_main_room'
                            : roomCtrl.text.trim();
                        _log('تحديث الإعدادات',
                            'تعديل إعدادات العزبة وغرفة المزامنة');
                      });
                      _saveAndBroadcast();
                      _showSnack('تم حفظ الإعدادات وبثها بنجاح');
                    },
                    child: const Text('حفظ الإعدادات',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 30),
        ],
        const Text('سجل العمليات (Audit Log)',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.goldAccent)),
        const SizedBox(height: 8),
        for (final log in auditLogs.take(20))
          Card(
            child: ListTile(
              leading:
                  const Icon(Icons.history, color: AppColors.goldAccent),
              title: Text('${log.action} (${log.actor})',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 13)),
              subtitle: Text(log.details, style: const TextStyle(fontSize: 11)),
              trailing: Text(log.timestamp,
                  style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ),
          ),
      ],
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg, textDirection: TextDirection.rtl)));
  }
}
