# Kiến Trúc Hệ Thống — ZenWork (All-in-one Workspace)

Ứng dụng Web quản lý công việc, dự án và cuộc sống cá nhân toàn diện theo phong cách tối giản **Linear / Notion**, hỗ trợ hoàn toàn **tiếng Việt**, thiết kế Responsive và sẵn sàng mở rộng kết nối Backend (**Supabase / PostgreSQL**).

---

## 1. Cấu Trúc Thư Mục (Folder Architecture)

```text
zenwork-workspace/
├── ARCHITECTURE_PLAN.md              # Tài liệu kiến trúc, cấu trúc dữ liệu & danh sách component
├── package.json
├── next.config.ts
├── tsconfig.json
├── postcss.config.mjs
└── src/
    ├── app/
    │   ├── layout.tsx                # Root Layout (Font Be Vietnam Pro, AppShell, Toaster)
    │   ├── globals.css               # Tailwind CSS v4 + Linear/Notion Design Tokens
    │   ├── page.tsx                  # Trang Tổng quan (Dashboard - thích ứng chế độ Công việc/Cá nhân)
    │   ├── du-an/
    │   │   └── page.tsx              # Quản lý Dự án, Cây Sub-tasks, Kanban, Gantt, Tài liệu, Phân quyền
    │   ├── ke-hoach/
    │   │   └── page.tsx              # Kế hoạch Ngắn hạn/Dài hạn + Trợ lý AI chia nhỏ mục tiêu
    │   ├── lich-thoi-quen/
    │   │   └── page.tsx              # Lịch hợp nhất (Time-blocking), Công việc cá nhân, Habit Streak
    │   ├── bao-cao/
    │   │   └── page.tsx              # Auto Daily Report, Cảnh báo quá tải, Biểu đồ & Heatmap năng suất
    │   └── api/
    │       └── ai/
    │           └── breakdown/
    │               └── route.ts      # API phân rã mục tiêu AI (hỗ trợ Gemini/OpenAI hoặc Mock thông minh)
    ├── types/
    │   └── workspace.ts              # Toàn bộ TypeScript Interfaces & Enums
    ├── services/
    │   └── workspaceService.ts       # Tầng Service trừu tượng (LocalStorage -> dễ chuyển sang Supabase)
    ├── data/
    │   └── mockData.ts               # Bộ dữ liệu mẫu tiếng Việt phong phú, sát thực tế
    ├── store/
    │   └── useWorkspaceStore.ts      # Zustand Store + LocalStorage persistence + Pomodoro Engine
    ├── lib/
    │   ├── utils.ts                  # Tiện ích cn(), định dạng ngày giờ tiếng Việt, tính xung đột & quá tải
    │   └── reportFormatter.ts        # Bộ tạo báo cáo cuối ngày chuẩn Zalo/Telegram/Email
    └── components/
        ├── ui/                       # Thư viện UI chuẩn Shadcn (Button, Badge, Dialog, Tabs, ConfirmDialog...)
        ├── layout/                   # AppShell, Sidebar, TopHeader, WorkLifeToggle, GlobalPomodoroBar
        ├── dashboard/                # DashboardView, OverloadAlertBanner, QuickStatsGrid
        ├── projects/                 # ProjectsWorkspace, TaskTreeView, KanbanBoardView, GanttTimelineView,
        │                             # TaskDetailDrawer, MentionComments, ProjectDocsTab, ProjectMembersTab,
        │                             # ProjectTemplatesModal, ProjectFormModal
        ├── planning/                 # PlanningView, AiGoalBreakdownModal, GoalCard
        ├── schedule/                 # ScheduleHabitsView, UnifiedTimeBlockingCalendar, HabitStreakBoard,
        │                             # PersonalTaskList
        └── reports/                  # ReportsView, DailyReportModal, ProductivityHeatmap,
                                      # ProjectProgressCharts, MemberWorkloadAlerts
```

---

## 2. Cấu Trúc Dữ Liệu (TypeScript Interfaces)

```ts
export type WorkspaceMode = 'work' | 'personal';
export type TaskStatus = 'todo' | 'in_progress' | 'review' | 'done';
export type TaskPriority = 'low' | 'medium' | 'high' | 'urgent';
export type MemberRole = 'admin' | 'member' | 'guest'; // Quản trị viên | Thành viên | Khách

export interface Member {
  id: string;
  name: string;
  handle: string;        // Dùng cho @mention (vd: @minh.anh)
  email: string;
  avatarColor: string;
  initials: string;
  title: string;
  dailyCapacity: number; // Ngưỡng cảnh báo quá tải (mặc định 3 đầu việc/ngày)
}

export interface Comment {
  id: string;
  authorId: string;
  content: string;
  mentions: string[];    // Danh sách memberId được gắn thẻ @mention
  createdAt: string;
}

export interface TaskItem {
  id: string;
  projectId: string;
  parentId: string | null; // Hỗ trợ công việc con lồng nhau không giới hạn cấp độ
  title: string;
  description?: string;
  status: TaskStatus;
  priority: TaskPriority;
  assigneeId: string;
  startDate: string;       // YYYY-MM-DD (dùng cho Gantt & Lịch)
  dueDate: string;         // YYYY-MM-DD (dùng cho cảnh báo trễ hạn)
  estimatedMinutes: number;
  actualMinutes: number;   // Tự động cộng dồn từ Pomodoro & Time Tracking
  pomodoroSessions: number;
  tags: string[];
  comments: Comment[];
  createdAt: string;
  completedAt?: string;
}

export interface ProjectDocument {
  id: string;
  projectId: string;
  title: string;
  type: 'link' | 'file' | 'note';
  url?: string;
  fileName?: string;
  fileSize?: string;
  content?: string;
  uploadedBy: string;
  updatedAt: string;
  comments: Comment[];
}

export interface ProjectMember {
  memberId: string;
  role: MemberRole;
  joinedAt: string;
}

export interface Project {
  id: string;
  name: string;
  code: string;
  description: string;
  color: string;
  icon: string;
  status: 'active' | 'on_hold' | 'completed';
  startDate: string;
  endDate: string;
  members: ProjectMember[];
  isTemplate?: boolean;
  createdAt: string;
}

export interface ProjectTemplate {
  id: string;
  name: string;
  category: string;
  description: string;
  color: string;
  defaultTasks: Array<{
    title: string;
    priority: TaskPriority;
    estimatedMinutes: number;
    offsetDays: number;
    subtasks?: Array<{ title: string; priority: TaskPriority; estimatedMinutes: number }>;
  }>;
}

export interface GoalMilestone {
  id: string;
  title: string;
  timeframe: string;
  estimatedHours: number;
  completed: boolean;
  linkedTaskIds: string[];
  subtasks: Array<{
    id: string;
    title: string;
    estimatedMinutes: number;
    done: boolean;
  }>;
}

export interface StrategicGoal {
  id: string;
  title: string;
  description: string;
  horizon: 'short_term' | 'long_term'; // Ngắn hạn (tuần/tháng) | Dài hạn (quý/năm)
  scope: WorkspaceMode;
  targetPeriod: string;                // VD: "Tuần 50/2026", "Quý 1/2027"
  progress: number;
  milestones: GoalMilestone[];
  createdAt: string;
}

export interface PersonalTask {
  id: string;
  title: string;
  category: 'suc_khoe' | 'hoc_tap' | 'gia_dinh' | 'tai_chinh' | 'ca_nhan';
  dueDate: string;
  reminderTime?: string;   // HH:mm
  recurrence: 'none' | 'daily' | 'weekdays' | 'weekly';
  completed: boolean;
  estimatedMinutes: number;
  actualMinutes: number;
}

export interface Habit {
  id: string;
  name: string;
  icon: string;
  color: string;
  targetPerWeek: number;
  reminderTime: string;
  completedDates: string[]; // Danh sách YYYY-MM-DD đã hoàn thành để tính Habit Streak
}

export interface TimeBlock {
  id: string;
  date: string;             // YYYY-MM-DD
  startHour: number;        // 6 -> 22 (hỗ trợ 0.5h)
  durationHours: number;    // 0.5 -> 4
  title: string;
  sourceType: 'work_task' | 'personal_event';
  sourceId?: string;
  color: string;
}

export interface ProductivityLog {
  date: string;             // YYYY-MM-DD
  hourSlot: number;         // 8, 10, 14, 16, 20
  focusMinutes: number;
  tasksCompleted: number;
}
```

---

## 3. Danh Sách Component & Phân Hệ Chức Năng

| Phân hệ | Component chính | Chức năng cốt lõi |
| :--- | :--- | :--- |
| **1. Layout & Work-Life** | `AppShell`, `Sidebar`, `WorkLifeToggle`, `NotificationsPopover`, `GlobalPomodoroBar` | Chuyển đổi mượt chế độ *Công việc* / *Cá nhân*; ẩn toàn bộ dự án & thông báo nhóm khi ở chế độ *Cá nhân*; thanh Pomodoro nổi theo dõi phiên tập trung toàn cục. |
| **2. Dự án & Cộng tác** | `ProjectsWorkspace`, `TaskTreeView`, `TaskDetailDrawer`, `ProjectTemplatesModal`, `ProjectDocsTab`, `ProjectMembersTab`, `MentionComments` | CRUD Dự án & Sub-tasks đệ quy không giới hạn cấp độ; lưu/tạo từ Kho mẫu dự án; Tab Tài liệu & Phân quyền vai trò (*Quản trị viên*, *Thành viên*, *Khách*); bình luận gắn thẻ `@Mention`. |
| **3. Đa góc nhìn (Multi-view)** | `KanbanBoardView`, `GanttTimelineView`, `UnifiedTimeBlockingCalendar` | Kéo thả Kanban (4 cột trạng thái), biểu đồ Gantt/Timeline dài hạn, và Lịch Time-blocking hợp nhất kéo thả cả việc dự án & lịch cá nhân kèm **cảnh báo xung đột khung giờ**. |
| **4. Kế hoạch & AI** | `PlanningView`, `AiGoalBreakdownModal` | Khu vực Kế hoạch ngắn hạn (tuần/tháng) và dài hạn (quý/năm); nút **"Tự động phân rã bằng AI"** sinh cột mốc + công việc con + thời gian ước tính và lưu trực tiếp vào kế hoạch/dự án. |
| **5. Cá nhân, Thói quen & Pomodoro** | `ScheduleHabitsView`, `HabitStreakBoard`, `PersonalTaskList`, `PomodoroTimer` | Lịch sinh hoạt định kỳ có nhắc nhở, đếm chuỗi **Habit Streak** trực quan, đồng hồ đếm ngược Pomodoro tích hợp trực tiếp trên từng công việc con & tự động ghi nhận thời gian thực tế. |
| **6. Báo cáo & Cảnh báo** | `ReportsView`, `DailyReportGenerator`, `OverloadAlertBanner`, `ProductivityHeatmap`, `ProjectProgressCharts` | **Auto Daily Report** tổng hợp việc *Hoàn thành / Đang làm / Bị trễ* với nút **Sao chép nhanh** (Zalo/Telegram/Email); tô đỏ quá hạn & cảnh báo quá tải nhân sự; Biểu đồ tiến độ & Bản đồ nhiệt năng suất. |

---

## 4. Kiến Trúc Tầng Service (Sẵn sàng kết nối Supabase / PostgreSQL)

Mọi thao tác đọc/ghi dữ liệu đi qua `WorkspaceService` (`src/services/workspaceService.ts`):
- **MVP hiện tại:** `LocalStorageWorkspaceService` tự động nạp bộ dữ liệu mẫu (`seedWorkspaceState`) nếu người dùng mở lần đầu và đồng bộ tức thì vào `localStorage` kèm nút "Khôi phục dữ liệu mẫu".
- **Mở rộng Backend:** Chỉ cần triển khai lớp `SupabaseWorkspaceService` tuân theo cùng interface `IWorkspaceService` và thay thế provider duy nhất tại `workspaceService.ts` mà không phải sửa UI hay Zustand actions.
