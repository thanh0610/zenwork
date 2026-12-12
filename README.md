# ZenWork — All-in-one Workspace (Tiếng Việt)

Ứng dụng Web quản lý công việc, dự án và cuộc sống cá nhân toàn diện với giao diện tối giản phong cách **Linear / Notion**, xây dựng bằng **Next.js (App Router) + TypeScript + Tailwind CSS + Zustand + Recharts**.

## Tính năng chính
1. **Chế độ Công việc / Cá nhân (Work-Life Toggle):** Ẩn toàn bộ dự án công việc và thông báo nhóm khi bật chế độ *Cá nhân*.
2. **Quản lý Dự án, Sub-tasks không giới hạn cấp độ & Cộng tác:** CRUD Dự án & Sub-tasks đệ quy, Kho mẫu dự án (lưu/tạo nhanh từ mẫu), Tab Tài liệu đính kèm, Phân quyền vai trò (*Quản trị viên*, *Thành viên*, *Khách*) và bình luận gắn thẻ `@Mention`.
3. **Đa góc nhìn (Multi-view) & Lịch hợp nhất:** Chuyển mượt giữa Cây công việc, Bảng Kanban kéo thả (4 cột), Biểu đồ Gantt/Timeline và Lịch Time-blocking kéo thả hợp nhất việc dự án + lịch cá nhân kèm **phát hiện xung đột lịch trình**.
4. **Kế hoạch Ngắn hạn / Dài hạn & Trợ lý AI chia nhỏ mục tiêu:** Nút "Tự động phân rã bằng AI" qua `/api/ai/breakdown` (tự động dùng `GEMINI_API_KEY` nếu có hoặc engine phân rã thông minh nội bộ) và đẩy cột mốc vào dự án thực tế.
5. **Việc cá nhân, Chuỗi thói quen (Habit Streak) & Pomodoro:** Check-in chuỗi thói quen 7 ngày, nhắc nhở lịch sinh hoạt định kỳ, đồng hồ Pomodoro tích hợp trên từng đầu việc và tự động lưu tổng thời gian thực tế.
6. **Báo cáo cuối ngày, Cảnh báo & Bản đồ nhiệt:** Auto Daily Report định dạng sẵn Zalo / Telegram / Email kèm nút Sao chép nhanh, tô đỏ trễ hạn & cảnh báo quá tải nhân sự, Biểu đồ Recharts và Bản đồ nhiệt năng suất.

## Cách chạy dự án

```bash
npm install --legacy-peer-deps
npm run dev
```

Mở trình duyệt tại `http://localhost:3000`.

### Kết nối Gemini AI (tùy chọn)
Tạo file `.env.local` và thêm:
```env
GEMINI_API_KEY=your_api_key_here
```
