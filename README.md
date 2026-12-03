# Student Management System

A web app where **teachers** manage a class and **students** see their own results. Built with Java Servlets, JSP and MySQL.

## Features

**Teacher**
- Sign up and log in as a teacher
- Create a class and add or remove students
- Add subjects (code, name, credits)
- Enter marks and attendance for each student
- Post notices, events and deadlines for the class

**Student**
- Sign up and log in as a student
- See their academics (marks) and attendance
- See subjects, deadlines, notices and events for their class

**Security**
- Passwords are hashed with salted PBKDF2 (600,000 iterations), never stored as plain text
- Database queries use prepared statements
- Signup checks (minimum 8-character password, matching confirmation)

## Screenshots

| Login | Teacher dashboard | Student dashboard |
|---|---|---|
| ![Login](docs/screenshots/login.png) | ![Teacher](docs/screenshots/teacher-dashboard.png) | ![Student](docs/screenshots/student-dashboard.png) |

**More screens**

| Marks and attendance (teacher) | Notices (teacher) | Subjects, notices and events (student) |
|---|---|---|
| ![Marks](docs/screenshots/teacher-marks-attendance.png) | ![Notices](docs/screenshots/teacher-notices.png) | ![Student more](docs/screenshots/student-dashboard-more.png) |

## Tech stack

- Java 11, Servlets, JSP
- MySQL 8 (JDBC)
- Maven (WAR packaging, Jetty plugin for running locally)
- HTML, CSS, JavaScript

## Project structure

```
src/main/java/
  controller/   Servlets (login, signup, logout, teacher, student dashboard)
  dao/          Database access (users, classes, marks, notices...)
  util/         DB connection, password hashing, HTML escaping
src/main/webapp/
  *.jsp, css/, js/        Pages and styling
  WEB-INF/views/          Teacher and student dashboards
db/schema.sql             Database tables
db/seed.sql               Optional demo data (made-up names)
```

## How to run it on your computer

**You need:** JDK 11 or newer, Maven, and MySQL 8.

**1. Create the database**

```
mysql -u root -p < db/schema.sql
```

**2. (Optional) Load the demo data**

This adds a made-up teacher, 8 students, 5 subjects, marks, attendance, notices, events and deadlines, so you can try the app straight away.

```
mysql -u root -p < db/seed.sql
```

**3. Set your MySQL password** (the app reads it from an environment variable, so no password is stored in the code)

- Windows (Command Prompt): `set DB_PASSWORD=your_mysql_password`
- Windows (PowerShell): `$env:DB_PASSWORD="your_mysql_password"`
- Mac / Linux: `export DB_PASSWORD=your_mysql_password`

Optional: `DB_USER` (default `root`) and `DB_URL` (default `jdbc:mysql://localhost:3306/student_db`).

**4. Start the app** (in the same terminal window)

```
mvn jetty:run
```

**5. Open it**

http://localhost:8080/student-app/login

### Demo logins (if you loaded the demo data)

All demo accounts use the password `Demo@1234`. The names and data are made up.

| Role | Username |
|---|---|
| Teacher | `teacher_demo` |
| Student | `student_demo` |

Other students: `aarav.mehta`, `diya.nair`, `kabir.singh`, `ananya.iyer`, `vihaan.patel`, `ishita.rao`, `arjun.das`.

Or skip the demo data: sign up as a teacher, create a class, then sign up a student and add them to that class.

## What I learned

- Building a multi-page web app with the Servlet and JSP (MVC) pattern
- Password hashing and safe database access
- Designing a relational schema with foreign keys
- Keeping secrets out of source code
