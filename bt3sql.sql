-- cau 7 lay ra id cua q co >=4
select questionid from answer
group by QuestionID
having count(*)>=4;

select * from department d
join account a on d.DepartmentID=a.DepartmentID;
select * from `account` a
join  department d on a.DepartmentID=d.DepartmentID
join position p on a.PositionID=p.PositionID
where PositionName='dev';
select * from account a
join department d on a.DepartmentID=d.DepartmentID
where AccountID>3;
-- lay ra cau hoi hoi nhieu nhat trong de thi
