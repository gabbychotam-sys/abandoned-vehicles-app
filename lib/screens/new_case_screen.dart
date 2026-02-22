import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import '../models/vehicle_case.dart';
import '../services/location_service.dart';
import '../services/cases_service.dart';
import '../services/auth_service.dart';
import '../services/cloudinary_service.dart';
import '../theme/app_theme.dart';
class NewCaseScreen extends StatefulWidget {
  final String vehicleType;
  const NewCaseScreen({super.key, this.vehicleType = 'abandoned'});
  @override
  State<NewCaseScreen> createState() => _NewCaseScreenState();
}

class _NewCaseScreenState extends State<NewCaseScreen> {
  final _locationService = LocationService();
  final _casesService = CasesService();
  final _authService = AuthService();
  final _cloudinaryService = CloudinaryService();
  final _picker = ImagePicker();
  final _plateController = TextEditingController();
  final _notesController = TextEditingController();
  final _addressController = TextEditingController();
  final _kibbutzController = TextEditingController();
  final _ownerNameController = TextEditingController();
  Position? _position;

  late String _type;



  List<String> _photoUrls = [];
  List<dynamic> _photoBytes = [];
  bool _gettingLocation = false;
  bool _uploadingPhoto = false;
  bool _loading = false;

  void initState() { super.initState(); _type = widget.vehicleType; }





  Future<void> _getLocation() async {
    setState(() => _gettingLocation = true);
    try {
      final pos = await _locationService.getCurrentPosition();
      setState(() => _position = pos);
    } catch (e) {
      _showError(e.toString());
    } finally {
      setState(() => _gettingLocation = false);
    }
  }

  Future<void> _pickPhoto() async {
    final xFile = await _picker.pickImage(source: ImageSource.camera, imageQuality: 80);
    if (xFile == null) return;
    setState(() => _uploadingPhoto = true);
    try {
      final bytes = await xFile.readAsBytes();
      final url = await _cloudinaryService.uploadImage(bytes);
      if (url != null) {
        setState(() { _photoBytes.add(bytes); _photoUrls.add(url); });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('תמונה הועלתה!'), backgroundColor: Colors.green));
      } else {
        _showError('שגיאה בהעלאת תמונה');
      }
    } finally {
      setState(() => _uploadingPhoto = false);
    }
  }

  Future<void> _submit() async {
    if (_plateController.text.isEmpty) { _showError('חובה להזין מספר לוחית'); return; }
    if (_position == null) { _showError('ממתין לקבלת מיקום...'); return; }
    setState(() => _loading = true);
    try {
      final inspectorName = await _authService.currentInspectorName;
      final now = DateTime.now();
      final vc = VehicleCase(
        id: '', plateNumber: _plateController.text.trim(),
        type: _type, stage: 'new',
        latitude: _position!.latitude, longitude: _position!.longitude,
        address: _addressController.text.trim(),
        neighborhood: _kibbutzController.text.trim(),
        ownerName: _ownerNameController.text.trim(),
        photoUrls: _photoUrls,
        inspectorId: _authService.currentUser!.uid, inspectorName: inspectorName,
        createdAt: now,
        events: [CaseEvent(action: 'תיק נפתח', inspectorName: inspectorName, timestamp: now, notes: _notesController.text.trim())],
        notes: _notesController.text.trim(), ownerContacted: 'unknown',
      );
      await _casesService.createCase(vc);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('תיק נפתח: ${_plateController.text}'), backgroundColor: Colors.green));
      }
    } catch (e) {
      _showError('שגיאה: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _showError(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('פתיחת תיק חדש')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('סוג תיק', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: _TypeButton(label: 'רכב נטוש', selected: _type == 'abandoned', onTap: () => setState(() => _type = 'abandoned'))),
              const SizedBox(width: 8),
              Expanded(child: _TypeButton(label: 'גרוטאת רכב', selected: _type == 'wreck', onTap: () => setState(() => _type = 'wreck'))),
            ]),
          ]))),
          const SizedBox(height: 12),
          Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('תמונות', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                ..._photoBytes.map((b) => Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.memory(b, width: 80, height: 80, fit: BoxFit.cover)),
                )),
                GestureDetector(
                  onTap: _uploadingPhoto ? null : _pickPhoto,
                  child: Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(border: Border.all(color: AppTheme.primary, width: 2), borderRadius: BorderRadius.circular(8), color: Colors.blue[50]),
                    child: _uploadingPhoto ? const Center(child: CircularProgressIndicator()) : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.camera_alt, color: AppTheme.primary), Text('צלם', style: TextStyle(color: AppTheme.primary, fontSize: 12))]),
                  ),
                ),
              ]),
            ),
          ]))),
          const SizedBox(height: 12),
          Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('מספר לוחית רישוי', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _plateController,
              decoration: const InputDecoration(hintText: 'לדוגמה: 123-45-678', prefixIcon: Icon(Icons.credit_card)),
              textDirection: TextDirection.ltr, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
          ]))),
          const SizedBox(height: 12),
          Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('פרטי בעל הרכב', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(controller: _ownerNameController, decoration: const InputDecoration(hintText: 'שם בעל הרכב (אופציונלי)', prefixIcon: Icon(Icons.person))),
            const SizedBox(height: 8),
            TextField(controller: _kibbutzController, decoration: const InputDecoration(hintText: 'קיבוץ / ישוב (אופציונלי)', prefixIcon: Icon(Icons.home_work))),
          ]))),
          const SizedBox(height: 12),
          Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('מיקום', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (_gettingLocation) const Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(), SizedBox(width: 12), Text('מקבל מיקום...')])),
            if (_position != null) ...[
              Row(children: [
                const Icon(Icons.location_on, color: Colors.green),
                const SizedBox(width: 8),
                Text('${_position!.latitude.toStringAsFixed(5)}, ${_position!.longitude.toStringAsFixed(5)}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold), textDirection: TextDirection.ltr),
              ]),
              const SizedBox(height: 8),
              TextField(controller: _addressController, decoration: const InputDecoration(hintText: 'כתובת (אופציונלי)', prefixIcon: Icon(Icons.place))),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: OutlinedButton.icon(onPressed: () => _locationService.openInWaze(_position!.latitude, _position!.longitude), icon: const Icon(Icons.navigation), label: const Text('פתח בוויז'))),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton.icon(onPressed: () => _locationService.shareVehicleInfo(plateNumber: _plateController.text.isEmpty ? 'לא הוזן' : _plateController.text, lat: _position!.latitude, lng: _position!.longitude, address: _addressController.text, stage: 'תיק חדש'), icon: const Icon(Icons.share), label: const Text('שתף מיקום'))),
              ]),
            ],
            if (!_gettingLocation && _position == null) ElevatedButton.icon(onPressed: _getLocation, icon: const Icon(Icons.my_location), label: const Text('נסה שוב')),
          ]))),
          const SizedBox(height: 12),
          Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('הערות', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(controller: _notesController, maxLines: 3, decoration: const InputDecoration(hintText: 'תיאור המצב, פרטים נוספים...')),
          ]))),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loading ? null : _submit,
            icon: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.folder_open),
            label: Text(_loading ? 'שודר...' : 'שדר'),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          ),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TypeButton({required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? AppTheme.primary : Colors.grey[300]!),
        ),
        child: Center(child: Text(label, style: TextStyle(color: selected ? Colors.white : Colors.grey[700], fontWeight: FontWeight.bold))),
      ),
    );
  }
}
