# NhaTroSmart — Room & Boarding House Management System

A full-stack Java web application (Jakarta Servlet 5.0 / JSP / JSTL 3.0 + SQL Server) for managing boarding house rooms, tenant contracts, monthly utility billing, VietQR payments, maintenance tickets, and guest viewing appointments.

---

## Tech Stack

- **Backend:** Java 17+, Jakarta Servlet 5.0, JSP / JSTL 3.0, Apache Tomcat 10.1
- **Database:** Microsoft SQL Server (`mssql-jdbc 12.4.2`) with **HikariCP 5.0.1** connection pooling
- **Security:** Role-based `AuthFilter`, synchronizer-token `CsrfFilter`, salted `PBKDF2WithHmacSHA256` password hashing (`PasswordUtil`), `HttpOnly` session cookies, JSTL `<c:out>` XSS escaping, and Google OAuth 2.0 Sign-In
- **Frontend:** Bootstrap 5.3, Bootstrap Icons, Chart.js, print-ready `@media print` invoice layouts
- **Testing:** JUnit 5 (Jupiter 5.10.2)

---

## Architecture (4-Layer MVC + Security Filters)

```text
Browser (JSP + JSTL + Bootstrap 5)
   |
   v
Security Filters: CsrfFilter (/*) -> AuthFilter (/admin/*, /customer/*)
   |
   v
Controller Layer (Jakarta Servlets: controller.admin / customer / guest / auth)
   |
   v
Service & Domain Layer (AdminService, CustomerService, GuestService, BillingCalculator)
   |
   v
Data Access Layer (RoomDAO, ContractDAO, InvoiceDAO, TransactionDAO, UserDAO, MaintenanceTicketDAO)
   |
   v
HikariCP Connection Pool (DBContext) -> SQL Server (QuanlyNhatro)
```

---

## Key Features

### 1. Public Guest Portal (`/guest/*`, `/login`)
- Browse available rooms with multi-criteria filtering (price range, max occupants, keyword search) and photo galleries.
- View detailed room information with interactive monthly cost estimator.
- Book room viewing appointments directly (sends live notifications to the Admin Dashboard).
- Register a new tenant account or sign in via Email/Phone or Google OAuth 2.0.

### 2. Customer Portal (`/customer/*`)
- View active lease contract details, room amenities, and utility unit rates.
- View monthly itemized invoices, print/save receipts as PDF, and submit online payments (VietQR / Bank Transfer) with `PENDING` verification workflow until Admin approval.
- Create, track, and cancel maintenance/repair tickets.
- Update profile details and change password.

### 3. Admin Management Dashboard (`/admin/*`)
- **Dashboard & Analytics:** Monthly revenue KPIs, 6-month Chart.js bar chart, pending payment approvals, and a dedicated **Room Viewing Appointments History** tab (`Đang chờ gặp`, `Đã ký hợp đồng` with contract modal, `Không chốt hợp đồng thành công`).
- **Room Management:** Visual floor-map and table views, CRUD operations, local photo upload, and reusable database photo library with recency/region filters.
- **Contract Management:** Create active leases (atomically updating room status via JDBC transaction) and settle/terminate contracts with pro-rated daily room fee and deposit refund calculation.
- **Batch Utility Billing & Invoices:** Enter monthly electricity/water readings in batch, auto-compute totals, print receipts, and approve customer payments (`PENDING` -> `PAID`).
- **Maintenance Tickets, Transactions, Customers & Service Rates:** Full CRUD and status management across all modules.

---

## Quick Start

### 1. Initialize Database (SQL Server)
Run `nhatro.sql` in SQL Server Management Studio (SSMS) or via `sqlcmd`:
```powershell
sqlcmd -S localhost -U sa -P 123456 -I -i nhatro.sql
```
This creates the `QuanlyNhatro` database, all tables, 27 integrity constraints (`CHECK`, `UNIQUE`, filtered unique indexes), and synchronized seed data.

### 2. Configure Environment (Optional)
`DBContext` defaults to `localhost:1433`, database `QuanlyNhatro`, user `sa` / `123456`. Override via environment variables if needed:
- `DB_SERVER`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`
- `GOOGLE_CLIENT_ID` (for Google OAuth 2.0 Sign-In)

### 3. Build & Run
- **Bundled Tomcat script:** Double-click or run `run.bat` (and `stop.bat` to stop Tomcat).
- **Eclipse / Maven:** Import as a Maven Web Project (`pom.xml`) and deploy to Apache Tomcat 10.1.
- Open `http://localhost:8080/Project-room-management/`.

---

## Demo Accounts (Default Password: `123456`)

| Role | Email | Phone | Notes |
| :--- | :--- | :--- | :--- |
| **Admin** | `admin@nhatro.com` | `0901234567` | Full access to `/admin/*` |
| **Customer** | `an.nguyen@gmail.com` | `0912345678` | Active contract for Room `P102` |
| **Customer** | `binh.tran@gmail.com` | `0987654321` | Active contract for Room `P201` |

*(You can log in with either email or phone number.)*

---

## Running Unit Tests

JUnit 5 tests live under `src/test/java/util/`:
- `PasswordUtilTest` — PBKDF2 salted hashing, verification, legacy fallback, and malformed input handling
- `CsrfUtilTest` — CSRF token entropy, format, and constant-time comparison
- `BillingCalculatorTest` — Monthly utility billing, meter delta clamping, occupied-day boundaries, and contract settlement refund math

Run from Eclipse (**Run As -> JUnit Test**) or Maven (`mvn test`).
