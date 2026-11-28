// הגדרות החיבור ל-Supabase. מלאו את שני הערכים לפי המדריך (שלב 3).
// המפתח כאן הוא המפתח הציבורי (anon / publishable) ומותר שיהיה גלוי:
// ההגנה על הנתונים נעשית בדאטה-בייס עצמו, כך שכל משתמש רואה רק את התוצאות שלו.
window.BIATO_CONFIG = {
  supabaseUrl: "YOUR_SUPABASE_URL",        // למשל https://abcdefgh.supabase.co
  supabaseKey: "YOUR_SUPABASE_ANON_KEY",   // מתחיל ב-eyJ... או ב-sb_publishable_...
  google: true,      // כפתור "המשך עם Google"
  magicLink: false   // קישור כניסה במייל: להפעיל רק אחרי שמגדירים שירות מייל (ראו המדריך)
};
