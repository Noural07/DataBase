-- SUBQUERY

-- 1 --
SELECT 
  s.id, 
  s.name,
  (SELECT AVG(e.grade) 
   FROM "Exams" e 
   WHERE e.studentId = s.id) AS average_grade
FROM "Students" s;

--id,name,average_grade
--1,Jakob Varring,"2.0000000000000000"
--2,John-John,"12.0000000000000000"
--3,Kim-Arne,"4.0000000000000000"
--4,John Doe,"10.0000000000000000"
--5,Jane Doe,"7.0000000000000000"
--6,Nalla Eobleh,"0.00000000000000000000"

-- 2 --
SELECT s.id, s.name, e.grade
FROM "Students" s
JOIN "Exams" e ON s.id = e.studentId
WHERE (s.id, e.programId) = (
  SELECT e.studentId, e.programId
  FROM "Exams" e
  WHERE e.grade = (SELECT MAX(grade) FROM "Exams")
  LIMIT 1
);

--id,name,grade
--2,John-John,12

-- 3 --

SELECT s.name
FROM "Students" s
WHERE s.id IN (
  SELECT e.studentId
  FROM "Enrollments" e
  JOIN "Courses" c ON e.courseId = c.id
  JOIN "Programs" p ON c.programId = p.id
  WHERE p.name = 'Multimediedesigner'
);

-- Jakob Varring
--Nalla Eobleh


-- 4 --

SELECT s.name,
       (
         SELECT MAX(e.grade)
         FROM "Exams" e
         WHERE e.studentId = s.id
       ) AS best_grade
FROM "Students" s;

--name,best_grade
--Jakob Varring,2
--John-John,12
--Kim-Arne,4
--John Doe,10
--Jane Doe,7
--Nalla Eobleh,"0"

------------------------------------------------------------------------------------------------------------------------------------------


-- Views 

-- 1 --

CREATE VIEW student_overview AS
SELECT s.name AS student_name,
       p.name AS program_name,
       p.level AS program_level
FROM "Students" s
JOIN "Programs" p ON s.programId = p.id;

--student_name,program_name,program_level
--Jakob Varring,Multimediedesigner,AP
--John-John,Digital konceptudvikling,Top-op
--Kim-Arne,Webudvikling,Top-op
--John Doe,Datamatiker,AP
--Jane Doe,Softwareudvikling,Top-op
--Nalla Eobleh,Multimediedesigner,AP

-- 2 --

CREATE VIEW failed_exams AS
SELECT s.name AS student_name,
       e.grade AS exam_grade
FROM "Students" s
JOIN "Exams" e ON s.id = e.studentId
WHERE e.grade < 2;

--student_name,exam_grade
--Nalla Eobleh,"0"


-- 3 -- 

CREATE VIEW program_avg_grades AS
SELECT p.name AS program_name,
       AVG(e.grade) AS average_grade
FROM "Exams" e
JOIN "Programs" p ON e.programId = p.id
GROUP BY p.name;

--program_name,average_grade
--Digital konceptudvikling,"12.0000000000000000"
--Datamatiker,"10.0000000000000000"
--Webudvikling,"4.0000000000000000"
--Multimediedesigner,"1.00000000000000000000"
--Softwareudvikling,"7.0000000000000000"


-- 4 -- 

CREATE VIEW course_enrollments AS
SELECT c.name AS course_name,
       p.name AS program_name,
       COUNT(e.studentId) AS student_count
FROM "Courses" c
JOIN "Programs" p ON c.programId = p.id
JOIN "Enrollments" e ON c.id = e.courseId
GROUP BY c.name, p.name;

--course_name,program_name,student_count
--Programmering 1,Datamatiker,1
--Multimedieproduktion 2,Multimediedesigner,2
--Multimedieproduktion 1,Multimediedesigner,2
--Systemudvikling 1,Datamatiker,1


------------------------------------------------------------------------------------------------------------------------------------

-- Functions opgaver

-- 1 -- 

CREATE OR REPLACE FUNCTION get_student_count()
RETURNS INTEGER AS
$$
BEGIN
  RETURN (SELECT COUNT(*) FROM "Students");
END;
$$ LANGUAGE plpgsql;

-- bruger den 
SELECT get_student_count();

--get_student_count
--6

-- 2 -- 

CREATE OR REPLACE FUNCTION get_avg_grade(programId INT)
RETURNS NUMERIC AS
$$
BEGIN
  RETURN (
    SELECT AVG(e.grade)
    FROM "Exams" e
    JOIN "Programs" p ON e.programId = p.id
    WHERE p.id = $1  
  );
END;
$$ LANGUAGE plpgsql;

SELECT get_avg_grade(1);

---------------------------------------------------------------------------------------------------

-- Stored Procedures Opgaver

-- 1 -- 

CREATE OR REPLACE PROCEDURE list_all_students()
LANGUAGE plpgsql
AS $$
DECLARE
  student RECORD;
BEGIN
  
  FOR student IN
    SELECT s.name AS student_name, p.name AS program_name
    FROM "Students" s
    JOIN "Programs" p ON s.programId = p.id
  LOOP
    
    RAISE NOTICE 'Student: %, Program: %', student.student_name, student.program_name;
  END LOOP;
END;
$$;








