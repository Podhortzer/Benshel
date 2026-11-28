// הגדרות החיבור ל-Supabase. מלאו את שני הערכים לפי המדריך (שלב 3).
// המפתח כאן הוא המפתח הציבורי (anon / publishable) ומותר שיהיה גלוי:
// ההגנה על הנתונים נעשית בדאטה-בייס עצמו, כך שכל משתמש רואה רק את התוצאות שלו.
window.BIATO_CONFIG = {
  supabaseUrl: "https://vcshuxflmhawprunbzkd.supabase.co",        // למשל https://abcdefgh.supabase.co
  supabaseKey: "sb_publishable_MARvi0WWbcMgNhQiVr5MdA_B-THRDGO",   // מתחיל ב-eyJ... או ב-sb_publishable_...
  google: true,      // כפתור "המשך עם Google"
  magicLink: false   // קישור כניסה במייל: להפעיל רק אחרי שמגדירים שירות מייל (ראו המדריך)
};
