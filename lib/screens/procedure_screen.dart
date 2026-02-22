import 'package:flutter/material.dart';

class ProcedureScreen extends StatelessWidget {
  const ProcedureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('נוהל עבודה')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('תרשים זרימה – נוהל רכבים נטושים וגרוטאות',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1a73e8)),
              textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildVehicleColumn()),
                const SizedBox(width: 16),
                Expanded(child: _buildWreckColumn()),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.grey[300]!)),
              child: const Text('בסיס משפטי: חוק שמירת הניקיון, תשמ"ד–1984 (סעיפים 8, 8א–8ד, 13). המועצה רשאית לגבות את הוצאותיה.\nכל פעולה מבוצעת בהתאם לחוק; יש לתעד ולהצליב נתונים טרם סילוק/גרירה.',
                style: TextStyle(fontSize: 12, color: Colors.grey), textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleColumn() {
    return Column(
      children: [
        _header('רכב נטוש', Colors.blue),
        _step('1. זיהוי ואיסוף ראיות', [
          'צילום הרכב והמיקום',
          'צילום לוחית רישוי / היעדרה',
          'בדיקת תוקף רישיון מול משרד התחבורה',
          'אינדיקציות שהרכב לא הוזז זמן רב',
        ], Colors.blue),
        _arrow(),
        _step('2. התראה ראשונה', ['מכתב לבעלים + מדבקה צהובה (30 יום)'], Colors.amber),
        _arrow(),
        _stepBranch('3. בעלים פנה?', [
          'אם כן ← בחינת טענות אצל מנהל הפיקוח\n(קבלה = סגירת תיק; דחייה = התראה שנייה)',
          'אם לא ← ממשיכים להתראה שנייה',
        ], Colors.orange),
        _arrow(),
        _step('4. התראה שנייה', ['מכתב נוסף + מדבקה אדומה (14 יום)'], Colors.red),
        _arrow(),
        _step('5. גרירה ואחסנה', ['באישור מנהל הפיקוח בלבד'], Colors.red[800]!),
        _arrow(),
        _step('6. לאחר הגרירה', [
          'בעלים דורש את הרכב? כן ← השבה לאחר תשלום הוצאות/קנסות וחתימה על אישור מסירה',
          'לא נדרש תוך 45 יום ← מכירה/גריטה וניכוי הוצאות כדין',
        ], Colors.grey[700]!),
      ],
    );
  }

  Widget _buildWreckColumn() {
    return Column(
      children: [
        _header('גרוטאת רכב', Colors.red),
        _step('1. זיהוי כגרוטאת רכב', [
          'רכב שהתיישן/פורק/הוכרז "אובדן גמור"',
          'שלדה/חלקים המהווים גרוטאה',
        ], Colors.red),
        _arrow(),
        _step('2. התראה בכתב', ['14 יום (או מועד אחר שקבעה המועצה)'], Colors.orange),
        _arrow(),
        _step('3. 48 שעות לפני הסילוק', ['הדבקת מדבקה אדומה על הגרוטאה'], Colors.red),
        _arrow(),
        _step('4. סילוק לגריטה', ['העברה למתקן מורשה לטיפול בגרוטאות'], Colors.red[800]!),
        _arrow(),
        _step('5. גביית הוצאות', ['המועצה זכאית להחזר הוצאות הסילוק'], Colors.grey[700]!),
      ],
    );
  }

  Widget _header(String title, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
      child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16), textAlign: TextAlign.center),
    );
  }

  Widget _step(String title, List<String> items, Color color) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 14)),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('• $item', style: const TextStyle(fontSize: 12)),
          )),
        ],
      ),
    );
  }

  Widget _stepBranch(String title, List<String> items, Color color) => _step(title, items, color);

  Widget _arrow() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 2),
      child: Center(child: Text('▼', style: TextStyle(fontSize: 18, color: Colors.grey))),
    );
  }
}
