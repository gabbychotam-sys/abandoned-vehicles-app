import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeline_tile/timeline_tile.dart';
import 'package:intl/intl.dart';
import '../models/vehicle_case.dart';
import '../services/cases_service.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../services/ocr_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class CaseDetailScreen extends StatefulWidget {
  final String caseId;
  const CaseDetailScreen({super.key, required this.caseId});
  @override
  State<CaseDetailScreen> createState() => _CaseDetailScreenState();
}

class _CaseDetailScreenState extends State<CaseDetailScreen> {
  final _casesService = CasesService();
  final _authService = AuthService();
  final _locationService = LocationService();
  final _ocrService = OcrService();
  final _storageService = StorageService();
  final _dateFormat = DateFormat('dd/MM/yyyy');

  Future<void> _editDetails(VehicleCase vc) async {
    DateTime? newYellowDate = vc.yellowStickerDate;
    DateTime? newRedDate = vc.redStickerDate;
    DateTime? newMailDate = vc.registeredMailDate;
    final mailNumberController = TextEditingController(text: vc.registeredMailNumber);

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('עריכת פרטים'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: const Text('מדבקה צהובה'),
                  subtitle: Text(newYellowDate != null ? '${newYellowDate!.day}/${newYellowDate!.month}/${newYellowDate!.year}' : 'לא הוגדר'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final d = await showDatePicker(context: ctx, initialDate: newYellowDate ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2030));
                    if (d != null) setS(() => newYellowDate = d);
                  },
                ),
                ListTile(
                  title: const Text('מדבקה אדומה'),
                  subtitle: Text(newRedDate != null ? '${newRedDate!.day}/${newRedDate!.month}/${newRedDate!.year}' : 'לא הוגדר'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final d = await showDatePicker(context: ctx, initialDate: newRedDate ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2030));
                    if (d != null) setS(() => newRedDate = d);
                  },
                ),
                ListTile(
                  title: const Text('דואר רשום נשלח'),
                  subtitle: Text(newMailDate != null ? '${newMailDate!.day}/${newMailDate!.month}/${newMailDate!.year}' : 'לא הוגדר'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final d = await showDatePicker(context: ctx, initialDate: newMailDate ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2030));
                    if (d != null) setS(() => newMailDate = d);
                  },
                ),
                TextField(
                  controller: mailNumberController,
                  decoration: const InputDecoration(labelText: 'מספר דואר רשום'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ביטול')),
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance.collection('cases').doc(vc.id).update({
                  'yellowStickerDate': newYellowDate != null ? Timestamp.fromDate(newYellowDate!) : null,
                  'redStickerDate': newRedDate != null ? Timestamp.fromDate(newRedDate!) : null,
                  'registeredMailDate': newMailDate != null ? Timestamp.fromDate(newMailDate!) : null,
                  'registeredMailNumber': mailNumberController.text,
                });
                Navigator.pop(ctx);
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('פרטים עודכנו'), backgroundColor: Colors.green));
              },
              child: const Text('שמור'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _advanceStage(VehicleCase vc) async {
    final stages = {'new': 'warning1', 'warning1': 'warning2', 'warning2': 'towed', 'towed': 'closed'};
    final nextStage = stages[vc.stage];
    if (nextStage == null) return;
    final notesController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('מעבר שלב: ${AppTheme.stageLabel(nextStage)}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('האם לאשר מעבר ל${AppTheme.stageLabel(nextStage)}?'),
            const SizedBox(height: 12),
            TextField(controller: notesController, decoration: const InputDecoration(labelText: 'הערות (אופציונלי)'), maxLines: 2),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('ביטול')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('אשר')),
        ],
      ),
    );
    if (confirmed == true) {
      final name = await _authService.currentInspectorName;
      await _casesService.advanceStage(caseId: vc.id, newStage: nextStage, inspectorName: name, notes: notesController.text);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('שלב עודכן: ${AppTheme.stageLabel(nextStage)}'), backgroundColor: Colors.green));
    }
  }

  Future<void> _addPhoto(String caseId) async {
    final file = await _ocrService.pickImageFromCamera();
    if (file == null) return;
    final url = await _storageService.uploadPhoto(file, caseId);
    await _casesService.addPhoto(caseId, url);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('תמונה נוספה')));
  }

  String _nextStage(String stage) {
    const stages = {'new': 'warning1', 'warning1': 'warning2', 'warning2': 'towed', 'towed': 'closed'};
    return stages[stage] ?? 'closed';
  }

  void _showFullImage(String url) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
      body: Center(child: CachedNetworkImage(imageUrl: url)),
    )));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('cases').doc(widget.caseId).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final vc = VehicleCase.fromFirestore(snapshot.data!);
        final stageColor = AppTheme.stageColor(vc.stage);
        return Scaffold(
          appBar: AppBar(
            title: Text('רכב ${vc.plateNumber}'),
            actions: [

              if (vc.stage != 'closed') IconButton(icon: const Icon(Icons.edit), tooltip: 'עריכת פרטים', onPressed: () => _editDetails(vc)),
              if (vc.stage != 'closed') IconButton(icon: const Icon(Icons.arrow_forward), tooltip: 'קדם שלב', onPressed: () => _advanceStage(vc)),
              IconButton(icon: const Icon(Icons.share), tooltip: 'שתף', onPressed: () => _locationService.shareVehicleInfo(plateNumber: vc.plateNumber, lat: vc.latitude, lng: vc.longitude, address: vc.address, stage: AppTheme.stageLabel(vc.stage), notes: vc.notes)),

            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: stageColor,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(AppTheme.stageLabel(vc.stage), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      if (vc.deadline != null)
                        Text('${vc.daysRemaining} ימים נותרו', style: TextStyle(color: vc.isUrgent ? Colors.yellow : Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                if (vc.photoUrls.isNotEmpty)
                  SizedBox(
                    height: 160,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(8),
                      itemCount: vc.photoUrls.length + 1,
                      itemBuilder: (ctx, i) {
                        if (i == vc.photoUrls.length) {
                          return GestureDetector(
                            onTap: () => _addPhoto(vc.id),
                            child: Container(
                              width: 120, margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(border: Border.all(color: AppTheme.primary, width: 2), borderRadius: BorderRadius.circular(8)),
                              child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_a_photo, color: AppTheme.primary, size: 32), Text('הוסף תמונה', style: TextStyle(color: AppTheme.primary))]),
                            ),
                          );
                        }
                        return GestureDetector(
                          onTap: () => _showFullImage(vc.photoUrls[i]),
                          child: ClipRRect(borderRadius: BorderRadius.circular(8), child: CachedNetworkImage(imageUrl: vc.photoUrls[i], width: 140, height: 140, fit: BoxFit.cover)),
                        );
                      },
                    ),
                  ),
                Card(
                  margin: const EdgeInsets.all(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InfoRow(icon: Icons.credit_card, label: 'לוחית', value: vc.plateNumber),
                        _InfoRow(icon: Icons.category, label: 'סוג', value: vc.type == 'wreck' ? 'גרוטאת רכב' : 'רכב נטוש'),
                        _InfoRow(icon: Icons.person, label: 'פקח', value: vc.inspectorName),
                        _InfoRow(icon: Icons.calendar_today, label: 'נפתח', value: _dateFormat.format(vc.createdAt)),
                        if (vc.address.isNotEmpty) _InfoRow(icon: Icons.place, label: 'כתובת', value: vc.address),
                        if (vc.ownerName.isNotEmpty) _InfoRow(icon: Icons.person_outline, label: 'בעל הרכב', value: vc.ownerName),
                        if (vc.neighborhood.isNotEmpty) _InfoRow(icon: Icons.home_work, label: 'קיבוץ/ישוב', value: vc.neighborhood),
                        if (vc.notes.isNotEmpty) _InfoRow(icon: Icons.notes, label: 'הערות', value: vc.notes),
                        if (vc.yellowStickerDate != null) _InfoRow(icon: Icons.label, label: 'מדבקה צהובה', value: _dateFormat.format(vc.yellowStickerDate!)),
                        if (vc.redStickerDate != null) _InfoRow(icon: Icons.label, label: 'מדבקה אדומה', value: _dateFormat.format(vc.redStickerDate!)),
                        if (vc.registeredMailDate != null) _InfoRow(icon: Icons.mail, label: 'דואר רשום נשלח', value: _dateFormat.format(vc.registeredMailDate!)),
                        if (vc.registeredMailNumber.isNotEmpty) _InfoRow(icon: Icons.confirmation_number, label: 'מספר דואר רשום', value: vc.registeredMailNumber),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _locationService.openInWaze(vc.latitude, vc.longitude),
                          icon: const Icon(Icons.navigation),
                          label: const Text('פתח בוויז'),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF05C3FB)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _locationService.shareVehicleInfo(plateNumber: vc.plateNumber, lat: vc.latitude, lng: vc.longitude, address: vc.address, stage: AppTheme.stageLabel(vc.stage)),
                          icon: const Icon(Icons.share),
                          label: const Text('שתף בוואטסאפ'),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('ציר פעולות', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...vc.events.asMap().entries.map((entry) {
                        final i = entry.key;
                        final event = entry.value;
                        final isLast = i == vc.events.length - 1;
                        return TimelineTile(
                          alignment: TimelineAlign.start,
                          isLast: isLast,
                          indicatorStyle: IndicatorStyle(width: 20, color: AppTheme.primary, padding: const EdgeInsets.symmetric(vertical: 4)),
                          endChild: Container(
                            margin: const EdgeInsets.only(right: 8, bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey[200]!)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(event.action, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    Text(_dateFormat.format(event.timestamp), style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                  ],
                                ),
                                Text(event.inspectorName, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                if (event.notes.isNotEmpty) Text(event.notes, style: const TextStyle(fontSize: 13)),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(color: Colors.grey, fontSize: 13)),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
