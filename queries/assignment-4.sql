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