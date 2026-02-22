import 'package:flutter/material.dart';
import '../models/vehicle_case.dart';
import '../services/cases_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/case_card.dart';
import 'new_case_screen.dart';
import 'case_detail_screen.dart';
import 'procedure_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final _casesService = CasesService();
  final _authService = AuthService();
  late TabController _tabController;
  String _search = '';
  String? _selectedInspector;

  final _inspectors = ['שם הפקח', 'אייל ארצי', 'שימי רוזנברג', 'פרנסיס ברוטמן', 'גבי חותם'];

  final _tabs = [
    {'label': 'הכל', 'stage': null},
    {'label': 'מדבקה צהובה', 'stage': 'warning1'},
    {'label': 'מדבקה אדומה', 'stage': 'warning2'},
    {'label': 'נגרר', 'stage': 'towed'},
    {'label': 'טיפול הסתיים', 'stage': 'closed'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('רכבים נטושים'),
        actions: [
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedInspector ?? 'שם הפקח',
              dropdownColor: AppTheme.primary,
              iconEnabledColor: Colors.white,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              items: _inspectors.map((name) => DropdownMenuItem(
                value: name,
                child: Text(name),
              )).toList(),
              onChanged: (val) => setState(() => _selectedInspector = val == 'שם הפקח' ? null : val),
            ),
          ),
          TextButton.icon(
            icon: const Icon(Icons.add_a_photo, color: Colors.white),
            label: const Text('פתיחת תיק חדש', style: TextStyle(color: Colors.white)),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewCaseScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.menu_book),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProcedureScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'יציאה',
            onPressed: () => _authService.signOut(),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'יציאה',
            onPressed: () => _authService.signOut(),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(96),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'חיפוש: לוחית, שם, קיבוץ, כתובת...',
                    hintStyle: const TextStyle(color: Colors.white70),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    filled: true, fillColor: Colors.white24,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              TabBar(
                controller: _tabController,
                isScrollable: true,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                indicatorColor: Colors.white,
                tabs: _tabs.map((t) => Tab(text: t['label'] as String)).toList(),
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((tab) => _buildList(tab['stage'] as String?)).toList(),
      ),
    );
  }

  Widget _buildList(String? stage) {
    return StreamBuilder<List<VehicleCase>>(
      stream: _casesService.getCasesStream(stage: stage),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('שגיאה: ${snapshot.error}'));
        }
        var cases = snapshot.data ?? [];

        if (_search.isNotEmpty) {
          final q = _search.toLowerCase();
          cases = cases.where((c) =>
            c.plateNumber.contains(q) ||
            c.ownerName.toLowerCase().contains(q) ||
            c.neighborhood.toLowerCase().contains(q) ||
            c.address.toLowerCase().contains(q) ||
            c.inspectorName.toLowerCase().contains(q)
          ).toList();
        }

        if (_selectedInspector != null) {
          cases = cases.where((c) => c.inspectorName == _selectedInspector).toList();
        }

        if (cases.isEmpty) {
          return const Center(child: Text('אין תיקים'));
        }
        return ListView.builder(
          itemCount: cases.length,
          itemBuilder: (context, i) => CaseCard(
            vehicleCase: cases[i],
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CaseDetailScreen(caseId: cases[i].id))),
          ),
        );
      },
    );
  }
}
