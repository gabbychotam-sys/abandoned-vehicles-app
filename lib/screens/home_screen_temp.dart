import 'package:flutter/material.dart';
import '../models/vehicle_case.dart';
import '../services/cases_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/case_card.dart';
import 'new_case_screen.dart';
import 'new_case_desktop_screen.dart';
import 'case_detail_screen.dart';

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

  final _tabs = [
    {'label': 'כל התיקים', 'stage': null},
    {'label': '🟡 התראה א', 'stage': 'warning1'},
    {'label': '🔴 התראה ב', 'stage': 'warning2'},
    {'label': '⚫ נגרר', 'stage': 'towed'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('פיקוח רכבים נטושים'),
        actions: [IconButton(icon: const Icon(Icons.add_a_photo), onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (_) => const NewCaseScreen())); }), IconButton(icon: const Icon(Icons.add_box), onPressed: () { Navigator.push(context, MaterialPageRoute(builder: (_) => const NewCaseDesktopScreen())); }), IconButton(icon: const Icon(Icons.logout), onPressed: () { _authService.signOut(); }),],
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
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              TabBar(
                controller: _tabController, isScrollable: true,
                indicatorColor: Colors.white, labelColor: Colors.white, unselectedLabelColor: Colors.white70,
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
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewCaseScreen())),
      ),
    );
  }

  Widget _buildList(String? stage) {
    return StreamBuilder<List<VehicleCase>>(
      stream: _casesService.getCasesStream(stage: stage),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return Center(child: Text('שגיאה: ${snapshot.error}'));
        var cases = snapshot.data ?? [];
        if (_search.isNotEmpty) { final q = _search.toLowerCase(); cases = cases.where((c) => c.plateNumber.contains(q) || c.ownerName.toLowerCase().contains(q) || c.neighborhood.toLowerCase().contains(q) || c.address.toLowerCase().contains(q)).toList(); }
        if (cases.isEmpty) return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.check_circle_outline, size: 64, color: Colors.green), SizedBox(height: 12), Text('אין תיקים פתוחים', style: TextStyle(fontSize: 18))]));
        final urgent = cases.where((c) => c.isUrgent).length;
        return Column(
          children: [
            if (urgent > 0) Container(color: Colors.red[50], padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: Row(children: [const Icon(Icons.warning, color: Colors.red, size: 20), const SizedBox(width: 8), Text('$urgent תיקים דחופים – מועד בעוד 3 ימים או פחות', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold))])),
            Expanded(child: ListView.builder(itemCount: cases.length, itemBuilder: (ctx, i) => CaseCard(vehicleCase: cases[i], onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CaseDetailScreen(caseId: cases[i].id)))))),
          ],
        );
      },
    );
  }
}


