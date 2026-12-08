# Neuron Market — AI Freelancing Platform

Neuron Market is a web application for managing AI and technology freelance projects. Clients can post projects, review freelancer proposals, and track assignments and payments. Freelancers can showcase their skills, browse opportunities, submit proposals, and monitor their work and earnings.

The project combines a browser-based interface with a PHP API and a Microsoft SQL Server database. Its database design models the main freelancing workflow, from project requirements and proposals through assignments, payments, and reviews.

## Features
- Manage client and freelancer profiles
- Browse freelancers, skills, AI services, and projects
- Post projects with budgets, deadlines, and skill requirements
- Submit, review, and accept freelancer proposals
- Track assignments, payment status, and remaining balances
- Record reviews and ratings
- View dashboard summaries and client and freelancer reports

## Project Files
- `run.bat` / `run.ps1` — Zero-config Windows launcher that sets up portable PHP, builds the database, and starts the app
- `index.html` — Administrative dashboard for managing platform records and viewing reports
- `portal.html` — Client and freelancer portal
- `api.php` — PHP endpoints used by the web interfaces
- `Database - Table Creation.sql` — Creates the database tables and relationships
- `Data Insertion.sql` — Adds sample records
- `Advanced_SQL_Development.sql` — Adds database procedures, functions, triggers, and views
- `Database Analysis.pdf` — Database analysis and design documentation

## Technology
- HTML, CSS, and JavaScript
- PHP with PDO SQL Server (`pdo_sqlsrv`)
- Microsoft SQL Server

## Setup

### Option 1: Quick Start (Recommended — Zero-Config Launcher)
> **Prerequisite:** Microsoft SQL Server must be installed and running locally on Windows.

1. Click the green **`<> Code`** button on GitHub and select **Download ZIP** (or clone the repository).
2. **Extract the entire ZIP folder** so all project files remain together in the same directory.
3. Double-click **`run.bat`** inside the extracted folder.
   - This automatically downloads a portable PHP 8.2 runtime with `pdo_sqlsrv`, creates and populates `AI_FreelancingDB` on local SQL Server, starts a local PHP server on port `8000`, and opens `http://localhost:8000/portal.html`.
   - *(Optional)* If you prefer hosting through **Apache (XAMPP)** instead of the built-in PHP server, start Apache in XAMPP and open `http://localhost/<folder-name>/portal.html` after the database is created.
4. Keep the terminal window open while using the application.

### Option 2: Manual Setup (If `run.bat` Doesn't Work)
1. Create the database and tables by running `Database - Table Creation.sql` in SQL Server.
2. Run `Data Insertion.sql` to add the sample data.
3. Run `Advanced_SQL_Development.sql` to create the stored procedures, functions, triggers, and views used by the application.
4. Configure the server and database credentials at the top of `api.php`.
5. Make sure PHP’s `pdo_sqlsrv` extension is enabled.
6. Start Apache (e.g., via XAMPP) or another PHP-enabled web server, then open `index.html` or `portal.html`.

---

The `portal.html` interface includes a demo mode that stores changes in the browser when the API is unavailable. Demo-mode changes are local to that browser and are not saved to SQL Server.
