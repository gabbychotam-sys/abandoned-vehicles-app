import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/vehicle_case.dart';
import '../services/cases_service.dart';
import '../theme/app_theme.dart';

class CaseCard extends StatelessWidget {
  final VehicleCase vehicleCase;
  final VoidCallback onTap;
  const CaseCard({super.key, required this.vehicleCase, required this.onTap});

  Future<void> _confirmDelete(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('מחיקת תיק'),
        content: Text('האם למחוק את תיק ${vehicleCase.plateNumber}?\nפעולה זו אינה ניתנת לביטול.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('ביטול')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('מחק'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await CasesService().deleteCase(vehicleCase.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('תיק ${vehicleCase.plateNumber} נמחק'), backgroundColor: Colors.red));
      }
    }
  }

  int? _totalDays() {
    switch (vehicleCase.stage) {
      case 'warning1': return 30;
      case 'warning2': return 14;
      case 'towed': return 45;
      default: return null;
    }
  }

  int? _daysElapsed() {
    if (vehicleCase.stageChangedAt == null) return null;
    return DateTime.now().difference(vehicleCase.stageChangedAt!).inDays;
  }

  Widget _buildCountdown() {
    final total = _totalDays();
    if (total == null) return const SizedBox.shrink();
    final elapsed = _daysElapsed() ?? 0;
    final remaining = total - elapsed;
    final progress = (elapsed / total).clamp(0.0, 1.0);

    Color barColor;
    if (remaining <= 0) {
      barColor = Colors.red[900]!;
    } else if (remaining <= 3) {
      barColor = Colors.red;
    } else if (remaining <= total * 0.3) {
      barColor = Colors.orange;
    } else {
      barColor = Colors.green;
    }

    String stageLabel;
    switch (vehicleCase.stage) {
      case 'warning1': stageLabel = 'מדבקה צהובה'; break;
      case 'warning2': stageLabel = 'מדבקה אדומה'; break;
      case 'towed': stageLabel = 'אחרי גרירה'; break;
      default: stageLabel = '';
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(stageLabel, style: TextStyle(fontSize: 11, color: barColor)),
              Text(
                remaining <= 0 ? 'פג תוקף!' : 'נותרו $remaining מתוך $total ימים',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: barColor),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vc = vehicleCase;
    final color = AppTheme.stageColor(vc.stage);
    final dateFormat = DateFormat('dd/MM/yyyy');
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(width: 6, height: 70, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 12),
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(6)),
                child: vc.photoUrls.isNotEmpty
                    ? ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.network(vc.photoUrls.first, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.directions_car, color: Colors.grey)))
                    : const Icon(Icons.directions_car, color: Colors.grey, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(vc.plateNumber, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: color)),
                          child: Text(AppTheme.stageLabel(vc.stage), style: TextStyle(color: color, fontSize: 11)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(children: [
                      Text(vc.type == 'wreck' ? 'גרוטאת רכב' : 'רכב נטוש', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      if (vc.ownerName.isNotEmpty) ...[
                        const Text(' | ', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        Text(vc.ownerName, style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
                      ],
                    ]),
                    if (vc.neighborhood.isNotEmpty) Text(vc.neighborhood, style: const TextStyle(fontSize: 12, color: Colors.indigo)),
                    if (vc.address.isNotEmpty) Text(vc.address, style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text('נפתח: ${dateFormat.format(vc.createdAt)}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    _buildCountdown(),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                tooltip: 'מחק תיק',
                onPressed: () => _confirmDelete(context),
              ),
              const Icon(Icons.chevron_left, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
