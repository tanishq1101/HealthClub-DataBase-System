# Phase 0 — Running SQL Server on your Mac (Docker route)

The coursework **requires MS SQL Server** (Task 3), and Tasks 4d (trigger) and 4e
(stored procedure) use SQL-Server-specific **T-SQL**. There is no shortcut around
this — Supabase/Postgres would force a rewrite and wouldn't match what the marker
expects. On a Mac, SQL Server runs inside a **Docker container**. You query it with
**Azure Data Studio** (the Mac equivalent of SSMS).

Do these steps **in order**. Each has a check so you know it worked before moving on.

---

## Step 1 — Install Docker Desktop

1. Download Docker Desktop for Mac (Apple Silicon build) from docker.com.
2. Install it, open it, leave it running (whale icon in the menu bar).

**Check:** open Terminal and run:

```bash
docker --version
```

You should see something like `Docker version 27.x`. If "command not found",
Docker Desktop isn't installed or isn't running yet.

---

## Step 2 — Pull and run SQL Server 2022

Apple Silicon (M1/M2/M3/M4) needs the `--platform linux/amd64` flag — the image is
x86 and runs under emulation. This is normal and works fine for coursework-size data.

Copy-paste this whole block into Terminal (pick your own strong password, keep it
somewhere safe — you'll need it constantly):

```bash
docker run -e "ACCEPT_EULA=Y" \
  -e "MSSQL_SA_PASSWORD=HealthClub#2026" \
  -p 1433:1433 \
  --name healthclub-sql \
  --platform linux/amd64 \
  -d mcr.microsoft.com/mssql/server:2022-latest
```

Password rule: SQL Server rejects weak passwords. It needs 8+ chars with upper,
lower, digit and symbol. `HealthClub#2026` satisfies this — change it if you like,
but keep the same complexity.

**Check:** run `docker ps`. You should see `healthclub-sql` with status `Up`.
If it says `Exited`, run `docker logs healthclub-sql` and check the output — the
usual cause is a too-weak password.

### Restarting later
The container persists. After a reboot, just run:
```bash
docker start healthclub-sql
```
You do **not** re-run the long `docker run` command again.

---

## Step 3 — Install Azure Data Studio (your query tool)

1. Download **Azure Data Studio** for macOS from Microsoft's site (free).
2. Open it → **New Connection**.
3. Fill in:
   - **Server:** `localhost,1433`  (note the comma, not a colon)
   - **Authentication type:** SQL Login
   - **User name:** `sa`
   - **Password:** the one from Step 2 (`HealthClub#2026`)
   - **Trust server certificate:** tick / set to True (needed for local Docker)
4. Connect.

**Check:** the left panel shows a server tree with `Databases` under it.
You can now open a new query window and run SQL.

---

## Step 4 — Create the coursework database

In a new query window, run:

```sql
CREATE DATABASE HealthClub;
GO
USE HealthClub;
GO
SELECT 'Connected to ' + DB_NAME() AS Status;
```

You should see `Connected to HealthClub`. **Setup is done.** Everything else in
this project runs inside this database.

---

## FALLBACK — if Docker on Apple Silicon won't behave

If Step 2 keeps exiting, or emulation is too slow, use **Azure SQL Database free
tier** instead. Same T-SQL, runs in Microsoft's cloud, no container:

1. Sign in to the Azure portal with a Microsoft account (free).
2. Create a resource → **Azure SQL Database** → choose the **free offer**
   (100,000 vCore-seconds/month — far more than this project needs).
3. Set an admin login + password; allow your IP through the firewall when prompted.
4. In Azure Data Studio, connect with the server name Azure gives you
   (`yourserver.database.windows.net`), SQL Login, your admin user/password.

The coursework SQL is identical. The only differences: you skip the Docker steps,
and the database already exists (you don't `CREATE DATABASE`, you connect to the
one Azure made).

> Note for the report: whichever route you use, you can state "MS SQL Server 2022"
> as your DBMS — Azure SQL Database is the same engine. Mention Docker/Azure as an
> implementation detail in your Task 3 narrative; it reads as good problem-solving.

---

## What to screenshot here (for Task 3 evidence)

- `docker ps` showing the container `Up` **(if Docker route)**
- Azure Data Studio connected, server tree visible
- The `Connected to HealthClub` result from Step 4

Save these into `12_Evidence/` as you go. The previous attempt lost marks for
missing output screenshots — capture everything from the very start.
