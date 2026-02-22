import 'package:flutter/material.dart';
import 'new_case_screen.dart';

class MobileHomeScreen extends StatelessWidget {
  const MobileHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('פיקוח רכבים נטושים')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewCaseScreen(vehicleType: 'abandoned'))),
              child: const Column(children: [Icon(Icons.directions_car, size: 64), SizedBox(height: 12), Text('רכב נטוש', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))]),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFB71C1C), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewCaseScreen(vehicleType: 'wreck'))),
              child: const Column(children: [Icon(Icons.car_crash, size: 64), SizedBox(height: 12), Text('גרוטאת רכב', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))]),
            ),
          ],
        ),
      ),
    );
  }
}
