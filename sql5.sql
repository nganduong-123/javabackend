USE testingsystem;
-- cau 1 Tạo view có chứa danh sách nhân viên thuộc phòng ban sale
create or replace  view vw_dsnv as (
select d.DepartmentID,a.FullName,d.DepartmentName from account as a
join department as d on a.DepartmentID=d.DepartmentID
where DepartmentName='sale'
);
select * from vw_dsnv;
-- cau 2 Tạo view có chứa thông tin các account tham gia vào nhiều group nhất
CREATE OR REPLACE VIEW vw_GetAccount AS
WITH CTE_GetListCountAccount AS(
SELECT count(GA1.AccountID) AS countGA1 FROM groupaccount GA1
    GROUP BY GA1.AccountID
    )
SELECT A.AccountID, A.Username, count(GA.AccountID) AS SL FROM groupaccount GA
INNER JOIN account A ON GA.AccountID = A.AccountID
GROUP BY GA.AccountID
HAVING count(GA.AccountID) = (
SELECT MAX(countGA1) AS maxCount FROM CTE_GetListCountAccount
);
SELECT * FROM vw_GetAccount;
-- cau 3  Tạo view có chứa câu hỏi có những content quá dài (content quá 300 từ
-- được coi là quá dài) và xóa nó đi
CREATE OR REPLACE VIEW vw_ContenTren18Tu
AS
	SELECT *
	FROM	Question
	WHERE	LENGTH(Content) > 18;
	
SELECT 	* 
FROM 	vw_ContenTren18Tu;

DELETE FROM vw_ContenTren18Tu;
-- cau 4  Tạo view có chứa danh sách các phòng ban có nhiều nhân viên nhất
CREATE OR REPLACE VIEW vw_MaxNV AS
WITH CTE_Count_NV AS(
SELECT count(A1.DepartmentID) AS countDEP_ID FROM account A1
GROUP BY A1.DepartmentID)

SELECT D.DepartmentName, count(A.DepartmentID) AS SL 
FROM account A
INNER JOIN `department` D ON D.DepartmentID = A.DepartmentID
GROUP BY A.DepartmentID
HAVING count(A.DepartmentID) = (SELECT max(countDEP_ID) FROM CTE_Count_NV);

SELECT * FROM vw_MaxNV;
-- cau 5 Tạo view có chứa tất các các câu hỏi do user họ Nguyễn tạo.
CREATE OR REPLACE VIEW vw_Que5
AS
SELECT Q.CategoryID, Q.Content, A.FullName AS Creator FROM question Q
INNER JOIN `account` A ON A.AccountID = Q.CreatorID 
WHERE SUBSTRING_INDEX( A.FullName, ' ', 1 ) = 'Nguyễn';

SELECT * FROM vw_Que5;
update account
set fullname="Nguyễn Văn c"
WHERE accountid=2;
select * from account;





