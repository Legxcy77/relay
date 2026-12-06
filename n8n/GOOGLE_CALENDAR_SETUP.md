# เชื่อมต่อ Google Calendar จริงใน n8n (สำหรับ Relay)

1. เปิด `http://localhost:5678` -> เปิด Workflow **`Personal Command Hub (Webhook + Ollama)`**
2. กด `+` เพิ่มโหนด **`Google Calendar`** (เช่น *Create an event* หรือ *Get many events*)
3. กด **`Create new credential`** -> เลือก **Google Calendar OAuth2 API** -> ทำตามขั้นตอน Sign in with Google (หรือใส่ Client ID / Secret จาก Google Cloud Console โดยตั้ง Redirect URI เป็น `http://localhost:5678/rest/oauth2-credential/callback`)
4. เชื่อมต่อโหนด `Google Calendar` เข้ากับ `AI Agent` (เป็น Tool) หรือต่อจาก `Is Direct Command?` เพื่อให้คำสั่งปฏิทินจากแอป **Relay** ลงปฏิทินจริงครับ
