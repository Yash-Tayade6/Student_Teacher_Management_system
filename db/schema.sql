CREATE DATABASE IF NOT EXISTS student_db;
USE student_db;

CREATE TABLE IF NOT EXISTS users (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  role          ENUM('teacher','student') NOT NULL,
  full_name     VARCHAR(80)  NOT NULL,
  username      VARCHAR(30)  NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ---------- classes, students, subjects, marks ----------
CREATE TABLE IF NOT EXISTS classes (
  id               INT AUTO_INCREMENT PRIMARY KEY,
  name             VARCHAR(60) NOT NULL,
  teacher_username VARCHAR(30) NOT NULL,
  FOREIGN KEY (teacher_username) REFERENCES users(username) ON DELETE CASCADE
);

-- a student belongs to one class only
CREATE TABLE IF NOT EXISTS class_students (
  student_username VARCHAR(30) NOT NULL PRIMARY KEY,
  class_id         INT NOT NULL,
  FOREIGN KEY (student_username) REFERENCES users(username) ON DELETE CASCADE,
  FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS subjects (
  id       INT AUTO_INCREMENT PRIMARY KEY,
  class_id INT NOT NULL,
  code     VARCHAR(12) NOT NULL,
  name     VARCHAR(60) NOT NULL,
  credits  INT NOT NULL,
  FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS results (
  subject_id       INT NOT NULL,
  student_username VARCHAR(30) NOT NULL,
  marks            INT NOT NULL,
  attended         INT NOT NULL,
  held             INT NOT NULL,
  PRIMARY KEY (subject_id, student_username),
  FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE CASCADE,
  FOREIGN KEY (student_username) REFERENCES users(username) ON DELETE CASCADE
);

-- ---------- notices, events, deadlines ----------
CREATE TABLE IF NOT EXISTS notices (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  class_id   INT NOT NULL,
  title      VARCHAR(120) NOT NULL,
  body       VARCHAR(500) NOT NULL DEFAULT '',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS events (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  class_id   INT NOT NULL,
  title      VARCHAR(120) NOT NULL,
  event_date DATE NOT NULL,
  place      VARCHAR(80) NOT NULL DEFAULT '',
  FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS deadlines (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  class_id   INT NOT NULL,
  subject_id INT NULL,
  title      VARCHAR(120) NOT NULL,
  due_date   DATE NOT NULL,
  FOREIGN KEY (class_id) REFERENCES classes(id) ON DELETE CASCADE,
  FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE SET NULL
);
