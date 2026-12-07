# Team 5 - No6: Product Management (Mini Shop)

Final project repository for **MAT3542 1 - Web Application Development** (VNU University of Science - HUS).

---

## Team Members and Role Division

| Role | Full Name | Student ID | Class | Core Responsibility | Mandatory / Bonus Points |
|---|---|---|---|---|---|
| **Role A (Team Lead)** | Bui Quang Chien | 23001837 | 68KHMT&TT | Accounts, server-side authorization, reporting, shared auth/mail/API client | 11 + 2 |
| **Role B** | Le Kha Dung | 23001847 | 68KHMT&TT | Admin categories, products, order search, shared image upload | 11 + 0 |
| **Role C** | Pham Hung | 22001598 | 67KHMT&TT | Public shop catalog, cart, checkout transaction, order lifecycle and cancellation | 12 + 1 |

**Cross-Review Matrix:** Role A reviews Role C, Role B reviews Role A, Role C reviews Role B.

---

## Target Runtime Versions

| Component | Target Version |
|---|---|
| PHP | 8.6.x (baseline 8.6.0) |
| Vue.js | 3.5.x (baseline 3.5.47) |
| Node.js | 26.x LTS (baseline 26.14.0) |
| MySQL | 8.0.x (`utf8mb4_unicode_ci`) |

---

## Current Repository Status (Checkpoint T2)

In strict compliance with course checkpoint rules (delivering exact milestone scope without premature T4/T5 features on `main`), each member develops their assigned modules on a separate feature branch and opens a Pull Request into `main`.

### Completed on `main` (Shared Foundation + Role A)

1. **Shared Database Schema and Seed Data (`sql/`):**
   - `sql/schema.sql`: Complete 8-table schema (`admins`, `users`, `categories`, `products`, `carts`, `orders`, `order_details`, `order_histories`).
   - `sql/seed.sql`: Sample accounts (active/locked/inactive), visible/hidden/empty categories, 16 products, and sample orders across all statuses.
2. **Role A - No1 Login, Logout, Server-Side Authorization, and Home Shells:**
   - Unified login screen authenticating `users` first by email and `admins` second by `login_id`.
   - Separate server-side sessions (`$_SESSION['admin']` and `$_SESSION['user']`), per-request DB verification of `users.status = 1` and `admins.actived_flag = 1`, `session_regenerate_id(true)`, and CSRF protection (`X-CSRF-Token`).
   - Shared API client (`final-frontend/src/services/api.js`), reactive auth store (`src/stores/auth.js`), router guard (`src/router/index.js`), and shared `AppHeader.vue` (32x32 avatar, login timestamp, Logout).
   - Admin Home and User Home shells ready for Role B and Role C links.

### In Progress on Member Feature Branches (Checkpoint T2)

- **Role B (Le Kha Dung) - Branch `feat/role-b-t2-categories`:**
  - `No2` Admin Category Search/Delete (10/20 pagination, product count, safe deletion).
  - `No3` Admin Category Registration (3-step flow: Input -> Confirm -> Complete).
- **Role C (Pham Hung) - Branch `feat/role-c-t2-shop`:**
  - `No15` Public Shop Product Browse and Basic Search (visible categories only, keyword/category filtering, 10/20 pagination).

---

## Branching and Pull Request Workflow

1. Sync `main` and create your feature branch:
   ```bash
   git checkout main
   git pull origin main
   git checkout -b feat/role-b-t2-categories   # or feat/role-c-t2-shop
   ```
2. Implement only your assigned modules following the integration contracts in `docs/architecture-t2.md`.
3. Verify frontend build (`cd final-frontend && npm run build`) and test API endpoints locally before opening a Pull Request into `main`.
4. Request review from the assigned reviewer according to the Cross-Review Matrix before merging.

---

## Repository Structure

```text
team_5_no_6/
├── docker/
│   └── php/
│       └── Dockerfile
├── docker-compose.yml
├── sql/
│   ├── schema.sql
│   └── seed.sql
├── final-api/
│   ├── app/
│   │   ├── common/
│   │   │   ├── api.php                 # Starter JSON, CORS, and ApiException helpers
│   │   │   ├── db.php                  # Singleton PDO connection (env-aware)
│   │   │   └── auth.php                # Session separation, RBAC, and CSRF helpers
│   │   ├── controller/
│   │   │   ├── common.php              # Shared integer, pagination (10/20), and LIKE helpers
│   │   │   ├── announcement.php        # Starter reference controller
│   │   │   └── auth.php                # Role A: No1 Login, Logout, Session status
│   │   └── model/
│   │       ├── announcement.php        # Starter reference model
│   │       └── user.php                # Role A: users and admins queries
│   ├── batch/
│   │   └── log/
│   └── web/
│       └── avatar/
├── final-frontend/
│   ├── package.json
│   ├── vite.config.js
│   ├── index.html
│   └── src/
│       ├── assets/style.css
│       ├── services/api.js             # Shared HTTP client with credentials and CSRF header
│       ├── stores/auth.js              # Shared reactive auth state
│       ├── router/index.js             # Route guards (Role B and C register routes here)
│       ├── components/AppHeader.vue    # Shared navigation header and account menu
│       └── views/
│           ├── auth/LoginView.vue      # Role A: No1 unified login
│           ├── admin/AdminHomeView.vue # Role A: Admin Home shell
│           └── user/UserHomeView.vue   # Role A: User Home shell
├── docs/
│   ├── team-assignment.md
│   └── architecture-t2.md
└── README.md
```

---

## Setup and Execution

### Option 1: Local Execution (PHP + MySQL + Node.js)

1. Import database schema and sample data:
```bash
mysql -u root -p < sql/schema.sql
mysql -u root -p < sql/seed.sql
```
2. Start the PHP API server from `final-api`:
```bash
cd final-api
php -S 127.0.0.1:8000
```
3. Start the Vue 3 frontend from `final-frontend`:
```bash
cd final-frontend
npm install
npm run dev
```
4. Open `http://127.0.0.1:5173` in a browser.

### Option 2: Docker Compose

```bash
docker compose up --build
```

- Frontend: `http://127.0.0.1:5173`
- Backend API: `http://127.0.0.1:8000`
- MySQL: `http://127.0.0.1:3306` (`root` / `root`, database `team_5_no_6`)

---

## Demo Accounts (Checkpoint T2)

| Account | Password | Role | Status | Expected Behavior |
|---|---|---|---|---|
| `admin001` | `admin123` | Admin | Active (`actived_flag = 1`) | Redirects to `/admin` |
| `admin002` | `admin123` | Admin | Locked (`actived_flag = 0`) | Rejected with generic credential error |
| `user01@example.com` | `admin123` | User | Active (`status = 1`) | Redirects to `/user` |
| `user02@example.com` | `admin123` | User | Active (`status = 1`) | Redirects to `/user` |
| `locked@example.com` | `admin123` | User | Locked (`status = 2`) | Rejected with locked account message |
| `newuser@example.com` | `admin123` | User | Inactive (`status = 0`) | Rejected with activation required message |
