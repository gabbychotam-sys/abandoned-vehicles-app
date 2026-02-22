import 'package:flutter/material.dart';
import '../models/vehicle_case.dart';
import '../services/cases_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class NewCaseDesktopScreen extends StatefulWidget {
  const NewCaseDesktopScreen({super.key});
  @override
  State<NewCaseDesktopScreen> createState() => _NewCaseDesktopScreenState();
}

class _NewCaseDesktopScreenState extends State<NewCaseDesktopScreen> {
  final _casesService = CasesService();
  final _authService = AuthService();
  final _plateController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  String _type = 'abandoned';
  bool _loading = false;

  Future<void> _submit() async {
    if (_plateController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('חובה להזין מספר לוחית'), backgroundColor: Colors.red));
      return;
    }
    if (_addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('חובה להזין כתובת'), backgroundColor: Colors.red));
      return;
    }
    setState(() => _loading = true);
    try {
      final inspectorName = await _authService.currentInspectorName;
      final now = DateTime.now();
      final lat = double.tryParse(_latController.text) ?? 0.0;
      final lng = double.tryParse(_lngController.text) ?? 0.0;
      final vc = VehicleCase(
        id: '', plateNumber: _plateController.text.trim().toUpperCase(),
        type: _type, stage: 'new', latitude: lat, longitude: lng,
        address: _addressController.text.trim(), photoUrls: [],
        inspectorId: _authService.currentUser!.uid, inspectorName: inspectorName,
        createdAt: now, events: [CaseEvent(action: 'תיק נפתח', inspectorName: inspectorName, timestamp: now, notes: _notesController.text.trim())],
        notes: _notesController.text.trim(), ownerContacted: 'unknown',
      );
      await _casesService.createCase(vc);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('✅ תיק נפתח: ${_plateController.text}'), backgroundColor: Colors.green));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('שגיאה: $e'), backgroundColor: Colors.red));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('פתיחת תיק ידנית – ממשרד')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // סוג תיק
                Card(child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('סוג תיק', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: _TypeBtn(label: '🚗 רכב נטוש', selected: _type == 'abandoned', onTap: () => setState(() => _type = 'abandoned'))),
                      const SizedBox(width: 12),
                      Expanded(child: _TypeBtn(label: '🔧 גרוטאת רכב', selected: _type == 'wreck', onTap: () => setState(() => _type = 'wreck'))),
                    ]),
                  ]),
                )),
                const SizedBox(height: 16),

                // פרטי רכב
                Card(child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('פרטי הרכב', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _plateController,
                      decoration: const InputDecoration(labelText: 'מספר לוחית רישוי *', prefixIcon: Icon(Icons.credit_card), hintText: 'לדוגמה: 123-45-678'),
                      textDirection: TextDirection.ltr, textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 3),
                    ),
                  ]),
                )),
                const SizedBox(height: 16),

                // מיקום
                Card(child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('מיקום', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    TextField(controller: _addressController, decoration: const InputDecoration(labelText: 'כתובת מלאה *', prefixIcon: Icon(Icons.place), hintText: 'רחוב, מספר, עיר')),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: TextField(controller: _latController, decoration: const InputDecoration(labelText: 'קו רוחב (אופציונלי)', hintText: '32.12345'), textDirection: TextDirection.ltr, keyboardType: TextInputType.number)),
                      const SizedBox(width: 12),
                      Expanded(child: TextField(controller: _lngController, decoration: const InputDecoration(labelText: 'קו אורך (אופציונלי)', hintText: '34.98765'), textDirection: TextDirection.ltr, keyboardType: TextInputType.number)),
                    ]),
                  ]),
                )),
                const SizedBox(height: 16),

                // הערות
                Card(child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('הערות', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    TextField(controller: _notesController, maxLines: 4, decoration: const InputDecoration(hintText: 'תיאור המצב, פרטים נוספים...')),
                  ]),
                )),
                const SizedBox(height: 24),

                ElevatedButton.icon(
                  onPressed: _loading ? null : _submit,
                  icon: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.folder_open),
                  label: Text(_loading ? 'פותח תיק...' : 'פתח תיק'),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 18)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TypeBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TypeBtn({required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? AppTheme.primary : Colors.grey[300]!),
        ),
        child: Center(child: Text(label, style: TextStyle(color: selected ? Colors.white : Colors.grey[700], fontWeight: FontWeight.bold, fontSize: 15))),
      ),
    );
  }
}
