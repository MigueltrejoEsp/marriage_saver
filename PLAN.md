# Marriage Saver — Initial Build Plan

## Context

A Phoenix LiveView web app for couples to log and compare housework contributions over time. The goal is fairness awareness, not competition — partners should see at a glance if the load is balanced. Each completed chore earns points based on difficulty, time, and effort. Points accumulate and reset per weekly/monthly period for comparison reports.

---

## Tech Stack

- **Framework**: Elixir/Phoenix 1.8 + Phoenix LiveView 1.1
- **Database**: PostgreSQL via Ecto
- **UI**: Tailwind CSS + DaisyUI (same as `certificator`)
- **Auth**: `bcrypt_elixir` (same as `certificator`)
- **Pattern**: Traditional Ecto (schemas, changesets, contexts)

---

## Domain Model

### Schemas

```
users
  id, name, email, hashed_password, inserted_at, updated_at

couples
  id, name (optional), inserted_at
  → has_many :memberships

couple_memberships
  id, couple_id, user_id, role (:owner | :member), joined_at
  → unique index on (couple_id, user_id)

couple_invitations
  id, couple_id, token (UUID), email (optional), expires_at, used_at

task_categories
  id, name, description, difficulty (:easy | :medium | :hard),
  points (integer), estimated_minutes (integer),
  effort_level (:low | :medium | :high),
  icon (string, optional), color (hex string, optional),
  couple_id (null = global default), is_active (bool)

completed_tasks
  id, user_id, couple_id, task_category_id,
  notes (text, optional), completed_at (datetime),
  status (:pending | :confirmed | :rejected),
  confirmed_by_user_id (nullable), confirmed_at (nullable),
  inserted_at
```

### Task Confirmation Flow

1. Partner A logs a task → record inserted with `status: :pending`
2. Partner B sees a **"Pending Confirmation"** badge in the dashboard
3. Partner B confirms or rejects:
   - **Confirm** → `status` set to `:confirmed`, `confirmed_by_user_id` and `confirmed_at` filled in → points are awarded
   - **Reject** → `status` set to `:rejected` → no points awarded, Partner A is notified
4. Points are **only counted from confirmed tasks** in all aggregations
5. Pending tasks are shown as "waiting" in the activity feed without point values

### Points Schema (by difficulty)

| Difficulty | Points | Est. Time   | Effort |
|------------|--------|-------------|--------|
| Easy       | 1–2    | < 15 min    | Low    |
| Medium     | 3–5    | 15–60 min   | Medium |
| Hard       | 6–10   | > 60 min    | High   |

### Pre-defined Categories (seeded globally)

- Dishes (Easy, 2 pts, 15 min)
- Trash (Easy, 1 pt, 5 min)
- Laundry (Medium, 4 pts, 45 min)
- Cooking (Medium, 3 pts, 30 min)
- Grocery shopping (Medium, 4 pts, 60 min)
- Vacuuming (Medium, 3 pts, 20 min)
- Bathroom cleaning (Hard, 6 pts, 60 min)
- Deep cleaning (Hard, 8 pts, 90 min)
- Lawn/garden (Hard, 7 pts, 90 min)

---

## Contexts

```
MarriageSaver.Accounts       — User registration/login/password
MarriageSaver.Couples        — Couple creation, invitation flow, membership
MarriageSaver.Housework      — Task categories, task logging, points aggregation
```

---

## Pages & LiveViews

| Route                        | LiveView / Controller       | Purpose                                      |
|------------------------------|-----------------------------|----------------------------------------------|
| `/register`                  | `UserRegistrationLive`      | Sign up                                      |
| `/login`                     | `UserLoginLive`             | Sign in                                      |
| `/`                          | `DashboardLive`             | Points summary, quick-log button, recent tasks |
| `/tasks`                     | `TaskHistoryLive`           | Full task log, filterable by week/month/user  |
| `/log`                       | `LogTaskLive` (or modal)    | Pick category → submit completed task        |
| `/categories`                | `CategoriesLive`            | View/add/edit task categories for this couple |
| `/reports`                   | `ReportsLive`               | Weekly/monthly comparison charts             |
| `/couple/invite`             | `CoupleInviteLive`          | Generate/share invite link                   |
| `/couple/join/:token`        | `CoupleJoinLive`            | Accept invite, join couple                   |

---

## Couple Invitation Flow

1. User A registers → prompted to create/name couple → gets shareable invite link (`/couple/join/:token`)
2. User B registers (or logs in) → visits invite link → joins couple
3. Both are now linked; all task logging and reports are scoped to the couple

---

## Dashboard UI (key widget)

```
┌─────────────────────────────────────────────┐
│         This Week's Score                   │
│                                             │
│   Luana           vs         João           │
│   ████████░░    |    ██████████             │
│    42 pts       |     58 pts                │
│                                             │
│  [+ Log a Task]                             │
│                                             │
│  ⚠ Pending Confirmation (1)                 │
│  • Miguel logged: Dishes — [✓ Confirm] [✗]  │
│                                             │
│  Recent Activity                            │
│  • Miguel — Dishes         +2 pts  2h ago   │
│  • Ana    — Laundry        +4 pts  5h ago   │
│  • Ana    — Vacuuming      ⏳ pending  4h ago│
└─────────────────────────────────────────────┘
```

---

## Implementation Phases

### Phase 1 — Scaffold & Auth
- `mix phx.new marriage_saver --database postgres`
- Add `bcrypt_elixir`, DaisyUI to Tailwind config
- Implement `Accounts` context: User schema, registration, login, session tokens
- `UserRegistrationLive`, `UserLoginLive`

### Phase 2 — Couple Setup
- `Couples` context: Couple, CoupleMembership, CoupleInvitation schemas + migrations
- `CoupleInviteLive`: generate token, display shareable link
- `CoupleJoinLive`: validate token, link user to couple
- Guard all couple-scoped routes with plug that ensures user belongs to a couple

### Phase 3 — Task Categories
- `TaskCategory` schema + migration
- Seed file with global default categories
- `CategoriesLive`: list global + couple-custom categories, add/edit custom ones
- `Housework` context: `list_categories_for_couple/1`, `create_custom_category/2`, `update_category/2`

### Phase 4 — Task Logging & Confirmation
- `CompletedTask` schema + migration (with `status`, `confirmed_by_user_id`, `confirmed_at`)
- `LogTaskLive` (or modal on Dashboard): select category → submit → inserted as `:pending`
- `Housework` context:
  - `log_task/3` → inserts with `status: :pending`
  - `confirm_task/2` → sets `:confirmed`, records confirmer and timestamp
  - `reject_task/2` → sets `:rejected`
  - `pending_tasks_for_partner/2` → tasks logged by partner that current user must review
  - `points_for_couple_this_week/1`, `points_for_couple_this_month/1` → only count `:confirmed` tasks
- Dashboard shows a prominent "Pending Confirmation" section when tasks await review
- LiveView subscribes to PubSub so pending badge updates in real time when partner logs a task

### Phase 5 — Dashboard & Reports
- `DashboardLive`: live points comparison widget, recent activity feed, quick-log button
- `TaskHistoryLive`: paginated task log, filter by period and user
- `ReportsLive`: weekly and monthly breakdown, bar chart comparison (use simple HTML/CSS bars or a JS chart hook)

---

## Critical Files to Create

```
lib/marriage_saver/accounts/user.ex
lib/marriage_saver/accounts.ex
lib/marriage_saver/couples/couple.ex
lib/marriage_saver/couples/couple_membership.ex
lib/marriage_saver/couples/couple_invitation.ex
lib/marriage_saver/couples.ex
lib/marriage_saver/housework/task_category.ex
lib/marriage_saver/housework/completed_task.ex
lib/marriage_saver/housework.ex
lib/marriage_saver_web/live/dashboard_live.ex
lib/marriage_saver_web/live/log_task_live.ex
lib/marriage_saver_web/live/categories_live.ex
lib/marriage_saver_web/live/reports_live.ex
lib/marriage_saver_web/live/couple_invite_live.ex
lib/marriage_saver_web/live/couple_join_live.ex
priv/repo/seeds.exs  (default categories)
```

---

## Verification Plan

1. **Auth**: Register two users, log in/out, session persistence works
2. **Couple link**: User A creates invite link → User B joins → both see shared dashboard
3. **Task logging & confirmation**: Partner A logs a task → Partner B sees it pending → confirms → points appear on both dashboards in real time
4. **Rejection**: Partner B rejects a task → no points awarded, task marked rejected
5. **Custom categories**: Add a custom category → appears in log form for both partners
6. **Reports**: Log and confirm tasks over multiple days → weekly/monthly report reflects correct confirmed-only totals
7. **Access control**: A user from a different couple cannot see another couple's data
