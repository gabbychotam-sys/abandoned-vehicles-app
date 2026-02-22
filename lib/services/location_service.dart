import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

class LocationService {
  Future<Position> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('שירות המיקום כבוי.');
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) throw Exception('אין הרשאת מיקום.');
    }
    if (permission == LocationPermission.deniedForever) throw Exception('הרשאת מיקום חסומה.');
    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  String buildWazeUrl(double lat, double lng) => 'https://waze.com/ul?ll=$lat,$lng&navigate=yes';

  Future<void> openInWaze(double lat, double lng) async {
    final url = Uri.parse(buildWazeUrl(lat, lng));
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng'), mode: LaunchMode.externalApplication);
    }
  }

  Future<void> shareVehicleInfo({required String plateNumber, required double lat, required double lng, required String address, required String stage, String? notes, String? recipient}) async {
    final wazeLink = buildWazeUrl(lat, lng);
    final text = '🚗 דיווח רכב נטוש – $plateNumber\n\n📍 כתובת: $address\n🗺 פתח בוויז: $wazeLink\n📋 שלב נוהל: $stage\n${notes != null && notes.isNotEmpty ? "📝 הערות: $notes" : ""}'.trim();
    if (recipient != null) {
      final waUrl = Uri.parse('https://wa.me/$recipient?text=${Uri.encodeComponent(text)}');
      if (await canLaunchUrl(waUrl)) { await launchUrl(waUrl, mode: LaunchMode.externalApplication); return; }
    }
    await Share.share(text, subject: 'דיווח רכב נטוש – $plateNumber');
  }
}
