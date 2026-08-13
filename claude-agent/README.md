# Claude Agent (autonomous, sandboxed)

סוכן Claude Code עם אוטונומיה מלאה, שרץ בתוך קונטיינר Docker מבודד.
הסוכן מקבל גישה מלאה **רק לתיקייה שממנה מריצים אותו** — לא לשאר המחשב.

## דרישות מקדימות

- Docker מותקן ורץ (`docker --version`)

## הפעלה

```bash
cd /path/to/your/project
./claude-agent/run.sh
```

- בהרצה הראשונה נבנית תמונת Docker (לוקח דקה-שתיים); אחר כך זה מיידי.
- בהרצה הראשונה תתבקשו להתחבר לחשבון Claude — ההתחברות נשמרת
  ב-`~/.claude-docker` כך שלא תצטרכו להתחבר שוב.
- יציאה: `exit` או Ctrl+D. הקונטיינר נמחק, הקבצים בפרויקט נשמרים.

## להפוך את זה לפקודה קבועה

הוסיפו alias לקובץ ההגדרות של הטרמינל (`~/.zshrc` ב-Mac, `~/.bashrc` ב-Linux):

```bash
alias claude-agent='$HOME/abandoned-vehicles-app/claude-agent/run.sh'
```

מעכשיו, מכל תיקייה במחשב:

```bash
cd some-project
claude-agent
```

## אזהרה

הסוכן רץ עם `--dangerously-skip-permissions` — הוא מבצע פעולות בלי לבקש
אישור. הבידוד לקונטיינר הוא רשת הביטחון: הוא יכול לשנות/למחוק קבצים רק
בתיקייה שחיברתם. אל תריצו אותו על תיקיות עם קבצים חשובים שאינם מגובים
או תחת git.
