--Task 1##############################################################################################
SELECT c.Code, -- Got confuced which code would pick
	   Title,
	   d.Name,
	   CAST(CreditHours AS INT ) 
	   ,Price
FROM academic.Courses AS c
INNer Join academic.Departments AS d
on c.DepartmentId =d.Id
ORDER BY Price DESC


--Task 2 ############################################################################################## 
SELECT D.Code AS [Dep Code],
	   d.Name AS Department,
	   c.Code AS [Course Code] ,
	   c.Title AS Course 
FROM academic.Departments AS d
LEFT JOIN academic.Courses AS c
ON D.Id = C.DepartmentId
ORDER BY Course ASC

--just for test => no departement is empty !!!
SELECT
	   d.Name AS Department,
	   c.Title AS Course 
FROM academic.Departments AS d
LEFT JOIN academic.Courses AS c
ON D.Id = C.DepartmentId
WHERE c.Title is null

--Task 3 ##############################################################################################

SELECT S.StudentNumber AS [Student No],
	   CONCAT(U.FirstName,' ', U.LastName) AS [Full Name],
	   U.Email AS Email,
	   U.PhoneNumber AS Phone,
	   CAST(u.CreatedAtUtc AS date) AS Admitted,
	   DATEDIFF(DAY, u.CreatedAtUtc,GETUTCDATE()) AS [Days Since Admission],
	   S.CurrentGpa
FROM [identity].StudentProfiles AS S
INNER JOIN [identity].Users AS U
ON s.UserId = U.Id
ORDER BY  u.CreatedAtUtc DESC , StudentNumber ASC

--Task 4 ##############################################################################################
SELECT C.Code,
	   C.Title,
	   C.CreditHours
	   ,C.Price
FROM academic.Courses AS C
ORDER BY CreditHours DESC , C.Code ASC

--Task 5##############################################################################################
--ERROR => depts not paid since 2024
SELECT S.StudentNumber AS [Student No],
	   I.InvoiceNumber AS Invoice,
	   I.TotalAmount AS Total,
	   I.PaidAmount AS Paid,
	   I.TotalAmount - I.PaidAmount AS Remaining,
	   I.DueAtUtc AS [Due (UTC)],
	  DATEDIFF(DAY,GETUTCDATE(),I.DueAtUtc) AS [Days Until Due]
FROM finance.Invoices AS I
INNER JOIN [identity].StudentProfiles AS S
ON I.StudentId =S.Id
WHERE  I.TotalAmount - I.PaidAmount>0
ORDER BY Remaining DESC , Invoice ASC

-- Task 6 ##############################################################################################
SELECT 
		I.InvoiceNumber AS Invoice,
		I.TotalAmount AS [Invoice Total],
		P.Amount AS Payment,
		P.PaidAtUtc AS [Paid At (UTC)],
		CASE WHEN PaidAtUtc IS NULL THEN 'No Qualifying Payment'
		ELSE 'Payment Recorded'
		END AS Status
FROM finance.Payments AS P
INNER JOIN finance.Invoices AS I
ON I.Id = P.InvoiceId
ORDER BY Invoice ASC , [Paid At (UTC)] DESC

-- Task 7 ##############################################################################################

SELECT C.Title AS Course,
	   S.SectionCode AS Section,
	   T.Name AS Term,
	   S.Capacity AS Seats,
	   DATEDIFF(DAY,T.StartDate,T.EndDate) AS [Term Lengh (days)]
FROM academic.Courses AS C
INNER JOIN delivery.Sections AS S
ON C.Id =S.CourseId
INNER JOIN delivery.AcademicTerms AS T
ON  S.TermId = T.Id
ORDER BY T.StartDate DESC , Section ASC

-- Task 8 ############################################################################################## 

SELECT S.StudentNumber AS [Student No],
	   CONCAT(U.FirstName,' ',U.LastName) AS [Full Name],
	   E.SectionId AS Section,
	   CAST(E.EnrolledAtUtc AS DATETIME) AS [Enrolled At (UTC)],
	   E.FinalScore AS [Final Score],
	   CASE WHEN E.FinalGrade IS NULL THEN 'Pending'
	   ELSE E.FinalGrade
	   END AS Grade
FROM [identity].StudentProfiles AS S
INNER JOIN [identity].Users AS U
ON S.UserId = U.Id
INNER JOIN delivery.Enrollments AS E
ON S.Id = E.StudentId
INNER JOIN delivery.Sections AS SEC
ON E.SectionId = SEC.Id
ORDER BY E.FinalScore DESC , S.StudentNumber ASC


-- Task 9 ##############################################################################################
SELECT C.Title AS Course ,
	   M.Title AS Module,
	   L.Title AS Lesson,
	   ISNULL(L.EstimatedMinutes ,0) AS Minutes,
	   CASE WHEN M.Title IS NULL THEN 'Module Missing'  --> مفسش داتا
	   WHEN L.Title IS NULL THEN 'Lesson Missing'       --> مفيش داتا 
	   WHEN  L.IsPublished =0 THEN 'Draft'
	   ELSE 'Ready'
	   END AS Status
FROM academic.Courses AS C
LEFT JOIN content.CourseModules AS M
ON C.Id = M.CourseId
LEFT JOIN content.Lessons AS L
ON M.Id = L.ModuleId
ORDER BY Course ASC , Module ASC , LESSON ASC


-- Task 10 ##############################################################################################
SELECT I.EmployeeNumber AS [Employee No],
	   CONCAT(U.FirstName,' ', U.LastName) AS Instructor,
	   I.AcademicTitle AS Title,
	   C.Title AS Course,
	   S.SectionCode AS Section,
	   DATEDIFF(MONTH,HireDate,GETUTCDATE()) AS [Months of Service],
	   CASE WHEN  I.AcademicTitle IN ('Assistant Professor' , 'Teaching Assistant') THEN 'Supporting Instructor'
	   WHEN  I.AcademicTitle IN ('Lecturer','Professor') THEN 'Lead Instructor'
	   END AS Responsibility
FROM [identity].InstructorProfiles AS I
INNER JOIN [Identity].Users AS U
ON I.UserId = U.Id
JOIN academic.Departments AS D
ON D.Id = I.DepartmentId
INNER JOIN academic.Courses AS C
ON D.Id = C.DepartmentId
INNER JOIN delivery.Sections AS S
ON S.CourseId = C.Id
ORDER BY HireDate ASC , Instructor ASC

--a little help
SELECT DISTINCT AcademicTitle
FROM [identity].InstructorProfiles --Assistant Professor/Teaching Assistant =>Lead Instructor
								   -- Lecturer / Professor  => Supporting Instructor


-- Task 11 ##############################################################################################
SELECT STU.StudentNumber AS [Student No],
	   CONCAT(U.FirstName,' ',U.LastName) AS Name,
	   C.Code AS Code,
	   C.Title AS Course,
	   SEC.SectionCode AS Section,
	   C.PassingScore [Pass Mark],
	   E.FinalScore AS Score,
	   E.FinalScore - C.PassingScore AS [Difference],
	   CASE WHEN E.FinalScore - C.PassingScore >0 THEN 'Passed'
	        WHEN E.FinalScore - C.PassingScore<=0 THEN 'Failed'
			ELse 'Pending'
		END AS Result
FROM [identity].StudentProfiles AS STU
INNER JOIN [identity].Users AS U
ON U.Id = STU.UserId
INNER JOIN delivery.Enrollments AS E
ON STU.Id =E.StudentId
INNER JOIN delivery.Sections AS SEC
ON E.SectionId = SEC.Id
INNER JOIN academic.Courses AS C
ON SEC.CourseId = C.Id
ORDER BY Course ASC , Score DESC


-- Task 12 ############################################################################################## 
SELECT  C.Title AS Course ,
		S.SectionCode AS Section,
		S.Capacity AS Capacity,
		ISNULL(n,0) AS [Seats Taken],
		S.Capacity-ISNULL(n,0) AS [Seats Left],
		CAST(ISNULL(n, 0) * 100.0 / S.Capacity AS decimal(5,2)) AS Occupancy--> رقمين بعدالعلامه(تقريب
FROM academic.Courses AS C
INNER JOIN delivery.Sections AS S
ON C.Id = S.CourseId
LEFT JOIN (SELECT SectionId,
			COUNT(*) AS n
			FROM delivery.Enrollments
			GROUP BY SectionId) AS seats
ON seats.SectionId =S.Id
ORDER BY Occupancy DESC , Section ASC

-- Task 13 ##############################################################################################
SELECT  C.Code AS Code,
        C.Title AS Course,
        COUNT(E.FinalScore) AS Graded,
        CAST(MAX(E.FinalScore * 1.0) AS DECIMAL(5,2)) AS Highest,
        CAST(MIN(E.FinalScore * 1.0) AS DECIMAL(5,2)) AS Lowest,
        CAST(AVG(E.FinalScore * 1.0) AS DECIMAL(5,2)) AS Average,
        SUM(CASE WHEN E.FinalScore >= C.PassingScore THEN 1 ELSE 0 END) AS Passed,
        SUM(CASE WHEN E.FinalScore <  C.PassingScore THEN 1 ELSE 0 END) AS Failed
FROM academic.Courses AS C
INNER JOIN delivery.Sections AS S
    ON S.CourseId = C.Id
INNER JOIN delivery.Enrollments AS E
    ON E.SectionId = S.Id
WHERE E.FinalScore IS NOT NULL
GROUP BY C.Id, C.Code, C.Title, C.PassingScore
HAVING COUNT(E.FinalScore) >= 10
   AND AVG(E.FinalScore * 1.0) >= 85
ORDER BY AVG(E.FinalScore * 1.0) DESC, C.Code ASC;


-- Task 14 ##############################################################################################
SELECT  DATEPART(YEAR , E.EnrolledAtUtc) AS [Year] ,                               --YEAR(E.EnrolledAtUtc) AS Year,
			    DATEPART(MONTH , E.EnrolledAtUtc) AS [Month #],
				DATENAME(MONTH , E.EnrolledAtUtc) AS [Month],
				COUNT(*) AS Enrollments,
				COUNT(DISTINCT E.StudentId) AS Students,
				COUNT(DISTINCT  S.CourseId) AS Cources
FROM delivery.Enrollments AS E
INNER JOIN delivery.Sections AS S
ON S.Id = E.SectionId
WHERE DATEPART(YEAR, E.EnrolledAtUtc) = DATEPART(YEAR, SYSUTCDATETIME())
GROUP BY --E.EnrolledAtUtc,
         DATEPART(YEAR , E.EnrolledAtUtc),
         DATEPART(MONTH , E.EnrolledAtUtc),
		 DATENAME(MONTH , E.EnrolledAtUtc)
HAVING COUNT(*) >= 20
ORDER BY Year ASC ,  [Month #] ASC

--TEST
SELECT DISTINCT DATEPART(YEAR , E.EnrolledAtUtc) AS Year,
DATEPART(MONTH , E.EnrolledAtUtc) AS [Month]             --2026 => 2 , 9 , 10 , 11
FROM delivery.Enrollments AS E
ORDER BY Year ASC , Month ASC


-- Task 15 ##############################################################################################

SELECT c.Code,
	   Title, 
	   Price
FROM academic.Courses AS c
where Price >(SELECT AVG(Price)
				  FROM academic.Courses
				  )
ORDER BY Price DESC , Code ASC

-- Task 16 ##############################################################################################

WITH Ranked AS (
    SELECT C.Code,
           C.Title,
           C.CreditHours,
           C.Price,
           DENSE_RANK() OVER (ORDER BY C.CreditHours DESC) AS CreditRank
    FROM academic.Courses AS C
    WHERE C.IsActive = 1
)
SELECT Code,
       Title        AS Course,
       CreditHours  AS [Credit Hours],
       Price
FROM Ranked
WHERE CreditRank <= 2
ORDER BY CreditHours DESC, Price DESC, Code ASC;


-- Task 17 ##############################################################################################
WITH RANKED2 AS (
					SELECT *,
					DENSE_RANK() OVER(ORDER BY C.Price DESC) AS PriceRank
					FROM academic.Courses AS C
					WHERE C.IsActive = 1
)

SELECT C.Code,
	   C.Title AS Course,
	   C.CreditHours AS [Credit Hours],
	   C.Price
FROM RANKED2 AS C
WHERE  PriceRank = 2
ORDER BY CreditHours DESC , Course ASC , Code ASC


-- Task 18 ##############################################################################################
WITH RES AS (
      SELECT C.Code AS [Course Code],
			 C.Title AS Course,
			 C.Price,
			 D.Name AS [Departement Name],
	         DENSE_RANK() OVER (PARTITION BY D.Id 
	                            ORDER BY C.Price DESC)AS PriceRank
	  FROM academic.Departments AS D 
	  INNER JOIN academic.Courses AS C
	  ON D.Id = C.DepartmentId
	  WHERE C.IsActive=1
    )
SELECT  RES.[Departement Name],
        RES.[Course Code] ,
		RES.Course,
		RES.Price
FROM RES
WHERE PriceRank = 1


-- Task 19 ##############################################################################################

SELECT  D.Name AS Department,
		 COUNT(*) AS [Graded Courses],
	    CAST(AVG ([Courses Avg])  AS DECIMAL(5,2)) AS [Department Average]
FROM academic.Courses AS C
INNER JOIN 
(SELECT S.CourseId ,
	   AVG(E.FinalScore*1.0) AS [Courses Avg]
FROM delivery.Enrollments AS E
INNER JOIN delivery.Sections AS S
ON E.SectionId = S.Id
WHERE E.FinalScore IS NOT NULL
GROUP BY S.CourseId ) AS RES
ON  RES.CourseId =C.Id
INNER JOIN academic.Departments AS D
ON D.Id = C.DepartmentId
GROUP BY D.Id , D.Name
ORDER BY [Department Average] DESC , Department ASC

--TEST
SELECT *
FROM academic.Departments -- 18 DEP , 3 DELETED => 15 FOR NOW