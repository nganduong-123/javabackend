-- cau 1 Viết lệnh để lấy ra danh sách nhân viên và thông tin phòng ban của họ
USE testingsystem;
SELECT * FROM account as a
join department as d on a.departmentid=d.departmentid;
-- cau 2  Viết lệnh để lấy ra thông tin các account được tạo sau ngày 20/12/2010
select * from account 
where createdate>'2010-12-20';
-- cau 3  Viết lệnh để lấy ra tất cả các developer
select * from `account` a
join  department d on a.DepartmentID=d.DepartmentID
join position p on a.PositionID=p.PositionID
where PositionName='dev';
-- cau 4  Viết lệnh để lấy ra danh sách các phòng ban có >3 nhân viên
select d.departmentname,count(a.departmentid) as sl from account as a
join department as d on a.departmentid=d.departmentid
group by a.departmentid
having count(a.departmentid)>2;
-- cau 5 Viết lệnh để lấy ra danh sách câu hỏi được sử dụng trong đề thi nhiều nhat
with cte_maxcount as(
select count(e.questionid) as sl from examquestion e
group by e.questionid
)
select q.content, count(e.questionid) as slmax from examquestion as e
join question as q on e.questionid=q.questionid
group by e.questionid
having count(e.questionid)=(select max(sl) from cte_maxcount);

-- cau 6 : Thông kê mỗi category Question được sử dụng trong bao nhiêu Question

select c.categoryid,c.categoryname,count(q.categoryid) as sl  from question as q
join categoryquestion as c on q.categoryid=c.categoryid
group by q.categoryid
-- cau 7  Thông kê mỗi Question được sử dụng trong bao nhieu Exam
select * from question;
select * from examquestion;
SELECT q.QuestionID, q.Content , count(eq.QuestionID) FROM examquestion eq
RIGHT JOIN question q ON q.QuestionID = eq.QuestionID
GROUP BY q.QuestionID;
-- csu 8  Lấy ra Question có nhiều câu trả lời nhất
with cte_maxans as (
select count(a.questionid) as slmax from answer as a
group by a.questionid
)
select q.content,q.questionid, count(a.questionid) as sl from answer as a 
join question as q on a.questionid=q.questionid
group by a.questionid
having count(a.questionid) =(select max(slmax) from cte_maxans);
-- cau 9 Thống kê số lượng account trong mỗi group

SELECT		G.GroupID, COUNT(GA.AccountID) AS 'SO LUONG'
FROM		GroupAccount GA 
JOIN 	`Group` G ON	GA.GroupID = G.GroupID
GROUP BY	G.GroupID
ORDER BY	G.GroupID ASC;
-- cau 10 Tìm chức vụ có ít người nhất
SELECT P.PositionID, P.PositionName, count( A.PositionID) AS SL FROM account A
INNER JOIN position P ON A.PositionID = P.PositionID
GROUP BY A.PositionID
HAVING count(A.PositionID)= (SELECT MIN(minP) FROM(
SELECT count(B.PositionID) AS minP FROM account B
GROUP BY B.PositionID) AS minPA);
-- cau 11 hống kê mỗi phòng ban có bao nhiêu dev, test, scrum master, PM
SELECT d.DepartmentID,d.DepartmentName, p.PositionName, count(p.PositionName) FROM `account` a
INNER JOIN department d ON a.DepartmentID = d.DepartmentID
INNER JOIN position p ON a.PositionID = p.PositionID
GROUP BY d.DepartmentID, p.PositionID;
-- cau 12 Lấy thông tin chi tiết của câu hỏi bao gồm: thông tin cơ bản của 
-- question, loại câu hỏi, ai là người tạo ra câu hỏi, câu trả lời là gì, 
select * from question;
select * from typequestion;
select * from answer;
select * from account;
SELECT 
    Q.QuestionID, 
    Q.Content AS QuestionContent,
    TQ.TypeName AS QuestionType,          -- loại câu hỏi
    A.FullName AS CreatorName,            -- người tạo câu hỏi
    ANS.Content AS AnswerContent          -- câu trả lời
FROM Question AS Q
INNER JOIN TypeQuestion AS TQ ON Q.TypeID = TQ.TypeID
INNER JOIN Account AS A ON Q.CreatorID = A.AccountID
INNER JOIN Answer AS ANS ON Q.QuestionID = ANS.QuestionID
ORDER BY Q.QuestionID ASC;
-- cau 13 Lấy ra số lượng câu hỏi của mỗi loại tự luận hay trắc nghiệm
SELECT TQ.TypeID, TQ.TypeName, COUNT(Q.TypeID) AS SL FROM question Q
INNER JOIN typequestion TQ ON Q.TypeID = TQ.TypeID
GROUP BY Q.TypeID;
-- cau 14 Lấy ra group không có account nào
SELECT * FROM `group` g
LEFT JOIN groupaccount ga ON g.GroupID = ga.GroupID
WHERE GA.AccountID IS NULL;
-- cau 16 Lấy ra question không có answer nào.
SELECT q.QuestionID FROM answer a
RIGHT JOIN question q on a.QuestionID = q.QuestionID 
WHERE a.AnswerID IS NULL;
-- cau 17 







