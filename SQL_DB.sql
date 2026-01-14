/* Step Project Part 2
26.07.2025
by V.Borodina */

/* 1. Створіть базу даних для управління курсами. База має включати наступні таблиці:
- students: student_no, teacher_no, course_no, student_name, email, birth_date.
- teachers: teacher_no, teacher_name, phone_no
- courses: course_no, course_name, start_date, end_date */
DROP DATABASE IF EXISTS courses;

CREATE DATABASE IF NOT EXISTS courses;
USE courses;

SHOW DATABASES;

DROP TABLE IF EXISTS teachers;
CREATE TABLE IF NOT EXISTS teachers (
	teacher_no INT AUTO_INCREMENT PRIMARY KEY,
    teacher_name VARCHAR(255) NOT NULL,
    phone_no VARCHAR(255) NOT NULL );

DROP TABLE IF EXISTS courses;
CREATE TABLE IF NOT EXISTS courses (
course_no INT AUTO_INCREMENT PRIMARY KEY, 
course_name VARCHAR(255) NOT NULL, 
start_date DATE, 
end_date DATE );

DROP TABLE IF EXISTS students;
CREATE TABLE IF NOT EXISTS students (
student_no INT AUTO_INCREMENT PRIMARY KEY, 
teacher_no INT, 
course_no INT, 
student_name VARCHAR(255) NOT NULL, 
email VARCHAR(255), 
birth_date DATE );

-- 2. Додайте будь-які данні (7-10 рядків) в кожну таблицю.
START TRANSACTION;

INSERT INTO teachers (teacher_name, phone_no) VALUES
('Dr. Alice Kovalenko', '+380671112233'),
('Prof. Oleksandr Petrenko', '+380631234567'),
('Iryna Shevchenko', '+380503456789'),
('Serhii Bondarenko', '+380993334455'),
('Larysa Shulha', '+380684448899'),
('Roman Kovalchuk', '+380672227733'),
('Natalia Zelenko', '+380504443322');

INSERT INTO courses (course_name, start_date, end_date) VALUES
('Database Systems', '2025-01-15', '2025-05-30'),
('Data Analysis with Python', '2025-02-01', '2025-06-15'),
('Web Development Basics', '2025-03-10', '2025-07-20'),
('Machine Learning Intro', '2025-01-20', '2025-06-01'),
('UI/UX Design Fundamentals', '2025-02-10', '2025-06-30'),
('Operating Systems', '2025-03-05', '2025-07-25'),
('Networking Basics', '2025-04-01', '2025-08-01');

INSERT INTO students (teacher_no, course_no, student_name, email, birth_date) VALUES
(1, 1, 'Maksym Hrytsenko', 'maksym.h@gmail.com', '2003-08-21'),
(2, 2, 'Olha Baran', 'olha.baran@example.com', '2002-12-11'),
(3, 3, 'Taras Melnyk', 'taras.m@gmail.com', '2001-05-05'),
(4, 4, 'Yuliia Datsenko', 'yuliia.d@example.com', '2004-03-18'),
(5, 5, 'Andrii Kravets', 'andrii.k@example.com', '2003-09-30'),
(6, 6, 'Natalia Vozniuk', 'n.vozniuk@example.com', '2002-06-24'),
(7, 7, 'Denys Romanenko', 'denys.r@example.com', '2000-11-07'),
(1, 1, 'Ihor Bilous', 'ihor.b@example.com', '2003-02-13'),
(2, 2, 'Kateryna Tkach', 'kateryna.t@example.com', '2002-04-04'),
(3, 3, 'Dmytro Lytvyn', 'dmytro.l@example.com', '2001-07-29');

COMMIT;

-- 3. По кожному викладачу покажіть кількість студентів з якими він працював
SELECT t.teacher_no,
		t.teacher_name,
        COUNT(s.student_no) AS student_count
FROM courses.teachers t
INNER JOIN courses.students s
ON t.teacher_no = s.teacher_no
GROUP BY t.teacher_no, t.teacher_name
ORDER BY t.teacher_no;

-- 4. Спеціально зробіть 3 дубляжі в таблиці students (додайте ще 3 однакові рядки) 
START TRANSACTION;
INSERT INTO students (teacher_no, course_no, student_name, email, birth_date) VALUES
(1, 1, 'Maksym Hrytsenko', 'maksym.h@gmail.com', '2003-08-21'),
(1, 1, 'Maksym Hrytsenko', 'maksym.h@gmail.com', '2003-08-21'),
(1, 1, 'Maksym Hrytsenko', 'maksym.h@gmail.com', '2003-08-21');
COMMIT;

-- 5. Напишіть запит який виведе дублюючі рядки в таблиці students
WITH duplicate_groups AS (
  SELECT s.teacher_no,
		s.course_no,
		s.student_name,
		s.email,
		s.birth_date
  FROM courses.students s
  GROUP BY s.teacher_no, s.course_no, s.student_name, s.email, s.birth_date
  HAVING COUNT(*) > 1
)

SELECT s.student_no,
       s.teacher_no,
       s.course_no,
       s.student_name,
       s.email,
       s.birth_date
FROM students s
JOIN duplicate_groups d
  ON s.teacher_no = d.teacher_no
 AND s.course_no = d.course_no
 AND s.student_name = d.student_name
 AND s.email = d.email
 AND s.birth_date = d.birth_date
ORDER BY s.student_no;