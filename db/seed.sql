-- Demo data for the Student Management System (all names are made up).
-- Run AFTER schema.sql:   mysql -u root -p < db/seed.sql
-- Safe to run again: it removes the demo users first, then re-creates everything.
--
-- Demo logins (same password for all):  Demo@1234
--   Teacher : teacher_demo
--   Student : student_demo   (also: aarav.mehta, diya.nair, kabir.singh, ...)

USE student_db;

-- Clean start (cascades to classes, marks, notices, events, deadlines)
DELETE FROM users WHERE username IN ('teacher_demo', 'student_demo', 'aarav.mehta', 'diya.nair', 'kabir.singh', 'ananya.iyer', 'vihaan.patel', 'ishita.rao', 'arjun.das');

-- Users
INSERT INTO users (role, full_name, username, password_hash) VALUES
('teacher','Meera Kulkarni','teacher_demo','600000:gR/a87WaIn0GH0Qx69pgrQ==:VfEsZ4aBSHhB5xcLfMkB53JpboWtqTBDR2g0JYeGtd4='),
('student','Rohan Verma','student_demo','600000:ZTL7wvCC+sfi8tM0eO8TwQ==:nQegWnWBhtSu6DaFjW6ASK74S3+wD4pU4blQTGmNsBk='),
('student','Aarav Mehta','aarav.mehta','600000:VKxvlFcsVOUBtF0ecPY1LA==:j3YWqMYueMIQKUcL1/ph/BfwrzijiNFxB5Bjg9Oe+8U='),
('student','Diya Nair','diya.nair','600000:t7oCfznKe6D4HAfKY9eYSg==:QZebxv80Y4ITU6Rkc8PP64Yp2rh1Uj2am9DNo0D04SM='),
('student','Kabir Singh','kabir.singh','600000:scAeglZVikzhmivjAkf1fw==:XfY4KFhKRsrwu5bfgk/hvqpUcKmONmRX3FZDM34jUd8='),
('student','Ananya Iyer','ananya.iyer','600000:ocaUgDFVfgDw9EPJ0J8Sqg==:CEizWmS0hl1cxGUdSlop8cBhGOH4oYXKEUthQp58wew='),
('student','Vihaan Patel','vihaan.patel','600000:DBrcp13+zniANQJQkY3P2w==:IYlxQwbVD0ioQgcO80jpbaljg4TXRsMIlgErFZ0KhTs='),
('student','Ishita Rao','ishita.rao','600000:mNMhtmdvgFIcudoW8SokYw==:n5AqY7bjcWMdRnH4zHMi9QoxXhqjGnlnm0tk2cvDkFY='),
('student','Arjun Das','arjun.das','600000:HUWjet/l4Xz0cZf5GR/m6g==:PnJo8TfeckgudVy6DaiblF1ZJAxMD8WnmrOeS8Zh4E8=');

-- Class and its students
INSERT INTO classes (name, teacher_username) VALUES ('Data Science - Semester 3', 'teacher_demo');
SET @cid = LAST_INSERT_ID();
INSERT INTO class_students (student_username, class_id) VALUES
('student_demo', @cid),
('aarav.mehta', @cid),
('diya.nair', @cid),
('kabir.singh', @cid),
('ananya.iyer', @cid),
('vihaan.patel', @cid),
('ishita.rao', @cid),
('arjun.das', @cid);

-- Subjects
INSERT INTO subjects (class_id, code, name, credits) VALUES
(@cid,'DS201','Data Structures',4),
(@cid,'DS202','Database Management',4),
(@cid,'DS203','Probability and Statistics',3),
(@cid,'DS204','Machine Learning Basics',4),
(@cid,'DS205','Python Programming',3);

-- Marks and attendance
INSERT INTO results (subject_id, student_username, marks, attended, held) VALUES
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS201'),'student_demo',92,30,30),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS202'),'student_demo',85,27,28),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS203'),'student_demo',78,22,24),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS204'),'student_demo',88,25,26),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS205'),'student_demo',95,22,22),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS201'),'aarav.mehta',72,29,30),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS202'),'aarav.mehta',77,25,28),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS203'),'aarav.mehta',56,23,24),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS204'),'aarav.mehta',58,22,26),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS205'),'aarav.mehta',55,21,22),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS201'),'diya.nair',65,23,30),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS202'),'diya.nair',79,24,28),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS203'),'diya.nair',67,19,24),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS204'),'diya.nair',79,20,26),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS205'),'diya.nair',88,17,22),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS201'),'kabir.singh',66,19,30),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS202'),'kabir.singh',89,19,28),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS203'),'kabir.singh',88,15,24),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS204'),'kabir.singh',55,18,26),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS205'),'kabir.singh',54,14,22),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS201'),'ananya.iyer',60,25,30),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS202'),'ananya.iyer',61,25,28),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS203'),'ananya.iyer',88,20,24),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS204'),'ananya.iyer',95,21,26),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS205'),'ananya.iyer',89,19,22),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS201'),'vihaan.patel',64,25,30),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS202'),'vihaan.patel',87,26,28),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS203'),'vihaan.patel',88,19,24),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS204'),'vihaan.patel',65,23,26),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS205'),'vihaan.patel',86,19,22),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS201'),'ishita.rao',72,26,30),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS202'),'ishita.rao',81,24,28),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS203'),'ishita.rao',67,22,24),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS204'),'ishita.rao',96,24,26),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS205'),'ishita.rao',57,19,22),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS201'),'arjun.das',85,26,30),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS202'),'arjun.das',73,26,28),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS203'),'arjun.das',70,21,24),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS204'),'arjun.das',56,20,26),
((SELECT id FROM subjects WHERE class_id=@cid AND code='DS205'),'arjun.das',78,17,22);

-- Deadlines (dates are relative to today, so they always look upcoming)
INSERT INTO deadlines (class_id, subject_id, title, due_date) VALUES
(@cid,(SELECT id FROM subjects WHERE class_id=@cid AND code='DS202'),'Assignment 4: SQL joins',CURDATE() + INTERVAL 3 DAY),
(@cid,(SELECT id FROM subjects WHERE class_id=@cid AND code='DS204'),'Mini project report',CURDATE() + INTERVAL 9 DAY),
(@cid,(SELECT id FROM subjects WHERE class_id=@cid AND code='DS201'),'Lab record submission',CURDATE() + INTERVAL 14 DAY),
(@cid,NULL,'Semester fee payment',CURDATE() + INTERVAL 20 DAY);

-- Events
INSERT INTO events (class_id, title, event_date, place) VALUES
(@cid,'Annual Tech Fest',CURDATE() + INTERVAL 8 DAY,'Main Auditorium'),
(@cid,'Guest lecture: Careers in Data',CURDATE() + INTERVAL 15 DAY,'Seminar Hall'),
(@cid,'Hackathon',CURDATE() + INTERVAL 25 DAY,'Computer Lab 2');

-- Notices
INSERT INTO notices (class_id, title, body, created_at) VALUES
(@cid,'Mid-semester exams start next month','The timetable will be shared on the notice board. Please carry your ID card to every exam.',NOW() - INTERVAL 1 DAY),
(@cid,'Lab timetable updated','Database lab has moved to Thursday 2 PM. Python lab stays on Tuesday.',NOW() - INTERVAL 3 DAY),
(@cid,'Project topics','Submit your mini project topic to the class teacher by the end of this week.',NOW() - INTERVAL 6 DAY);
