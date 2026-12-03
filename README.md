# Lens Lab — สื่อการเรียนรู้เรื่องแสงและเลนส์ ม.3

เว็บ static สำหรับ GitHub Pages + Supabase (ฐานข้อมูลและระบบยืนยันตัวตน)

## คุณสมบัติ
- ธีมพาสเทลและรองรับมือถือ
- บทเรียนเลนส์นูน เลนส์เว้า และสมการเลนส์บาง (สูตรเศษส่วน)
- แผนภาพลูกศรวัตถุ/ภาพ แสดงหัวตั้งหรือหัวกลับตามผลคำนวณ
- นักเรียนเข้าสู่ระบบด้วยชื่อ-นามสกุล เลขที่ ห้องเรียน (ใช้ Supabase Anonymous Auth ไม่ต้องใช้อีเมล)
- Pre-test / Post-test อย่างละ 5 ข้อ พร้อมบันทึกคะแนน
- Simulation Lab ปรับระยะวัตถุ/ความยาวโฟกัส พร้อมโจทย์ตัวเลขและบันทึกคำตอบ
- ระบบครู: รายชื่อนักเรียน ลบข้อมูลนักเรียน ดูผล และจัดการลิงก์สื่อ

## 1. สร้าง GitHub Repository
1. เข้า https://github.com แล้ว Sign in
2. กดปุ่ม **New repository**
3. ตั้งชื่อ เช่น `lens-lab-m3`
4. เลือก **Public**
5. เลือก **Add a README file** หรือไม่เลือกก็ได้ แล้วกด **Create repository**
6. ในหน้า repository กด **Add file > Upload files**
7. แตกไฟล์ ZIP นี้ในคอมพิวเตอร์ แล้วลากไฟล์และโฟลเดอร์ทั้งหมด (index.html, styles.css, app.js, config.js, supabase, README.md) ไปวาง
8. กด **Commit changes**

## 2. เปิด GitHub Pages
1. ไปที่แท็บ **Settings**
2. เลือก **Pages** ที่เมนูซ้าย
3. ในส่วน **Build and deployment** เลือก Source = **Deploy from a branch**
4. Branch เลือก `main` และ Folder เลือก `/ (root)`
5. กด **Save** รอสักครู่ แล้วเปิด URL ที่ GitHub แสดง เช่น `https://ชื่อผู้ใช้.github.io/lens-lab-m3/`

## 3. ตั้งค่า Supabase (จำเป็นสำหรับข้อมูลออนไลน์และระบบครู)
1. สร้าง Project ที่ https://supabase.com
2. ไปที่ **Project Settings > API** คัดลอก Project URL และ anon/public key
3. เปิดไฟล์ `config.js` ใน GitHub กดดินสอแก้ไข แล้วใส่ค่า:
   `SUPABASE_URL: "https://xxxx.supabase.co"`
   `SUPABASE_ANON_KEY: "eyJ..."`
   ใส่ `CLASS_CODE` ได้ถ้าต้องการกำหนดรหัสชั้นเรียน
4. ใน Supabase ไปที่ **Authentication > Providers** เปิด Anonymous Sign-Ins
5. ไปที่ **SQL Editor** วางเนื้อหาไฟล์ `supabase/schema.sql` แล้วกด Run
6. สร้างบัญชีครูใน Authentication > Users ด้วยอีเมลและรหัสผ่านของครู
7. คัดลอก User UID ของครู จากนั้นกลับ SQL Editor รัน:
   `insert into public.profiles(user_id, role) values ('ใส่-UID-ครู', 'teacher') on conflict(user_id) do update set role='teacher';`
8. บันทึก `config.js` และรอ GitHub Pages deploy ใหม่

## 4. ทดลองใช้งาน
- นักเรียนกดเข้าสู่ระบบ กรอกชื่อ-นามสกุล เลขที่ และห้องเรียน
- นักเรียนทำ Pre-test, ทดลองใน Lab, ส่งคำตอบและทำ Post-test
- ครูเข้าสู่ระบบด้วยบัญชีครูเพื่อดูข้อมูลและลบนักเรียน/จัดการสื่อ

## ข้อควรทราบด้านความปลอดภัย
- GitHub Pages เป็นพื้นที่เผยแพร่โค้ดสาธารณะ ไม่ใช่ฐานข้อมูล
- ใช้ได้เฉพาะ Supabase anon/public key ใน `config.js` ห้ามใส่ `service_role` key หรือรหัสผ่านครูในไฟล์
- ผู้ใช้ที่มี role ครูสามารถดูและลบข้อมูลนักเรียนทั้งหมดในฐานข้อมูลนี้ได้ ควรจำกัดบัญชีครูให้เฉพาะผู้ได้รับอนุญาต
- การลบนักเรียนจะลบผลทดสอบและบันทึก Lab ที่เชื่อมโยงด้วย (cascade)
- ก่อนใช้จริงกับนักเรียน ต้องทดสอบ RLS และแนวทางคุ้มครองข้อมูลส่วนบุคคลของโรงเรียน
- หากยังไม่ตั้งค่า Supabase เว็บไซต์จะทำงานได้ในโหมดทดลองบางส่วน โดยเก็บข้อมูลเฉพาะใน browser เครื่องนั้น ไม่ซิงก์ข้ามอุปกรณ์ และระบบครูใช้งานไม่ได้

## ข้อจำกัดของภาพจำลอง
แผนภาพเป็นภาพประกอบเชิงแนวคิดเพื่อการเรียนรู้ ไม่ใช่แบบจำลองทางแสงระดับห้องปฏิบัติการที่ใช้มาตราส่วนจริง ควรตรวจทานผลและเครื่องหมายของสมการตามแนวทางที่ครูใช้สอน
