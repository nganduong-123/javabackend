use testingsystem;
-- Q1. In tên phòng ban ⇒ liệt kê toàn bộ account thuộc phòng ban đó
DROP PROCEDURE IF EXISTS sp_GetAccountsByDepartment;
DELIMITER $$
CREATE PROCEDURE sp_GetAccountsByDepartment(IN p_DepartmentName VARCHAR(255))
BEGIN
    SELECT  A.AccountID, A.Email, A.Username, A.FullName, A.DepartmentID, A.PositionID, A.CreateDate,d.DepartmentName
    FROM    `Account` A
    JOIN    Department D ON D.DepartmentID = A.DepartmentID
    WHERE   D.DepartmentName = p_DepartmentName
    ORDER BY A.FullName;
END$$
DELIMITER ;
 CALL sp_GetAccountsByDepartment('Sale');

-- Q2. Đếm số account trong mỗi group
DROP PROCEDURE IF EXISTS sp_CountAccountsEachGroup;
DELIMITER $$
CREATE PROCEDURE sp_CountAccountsEachGroup()
BEGIN
    SELECT  G.GroupID, G.GroupName, COUNT(GA.AccountID) AS MemberCount
    FROM    `Group` G
    LEFT JOIN GroupAccount GA ON GA.GroupID = G.GroupID
    GROUP BY G.GroupID, G.GroupName
    ORDER BY MemberCount DESC, G.GroupName;
END$$
DELIMITER ;
CALL sp_CountAccountsEachGroup();

-- Q3. Thống kê mỗi type question có bao nhiêu câu hỏi tạo trong tháng hiện tại
DROP PROCEDURE IF EXISTS sp_CountQuestionsByType_CurrentMonth;
DELIMITER $$
CREATE PROCEDURE sp_CountQuestionsByType_CurrentMonth()
BEGIN
    SELECT  T.TypeID, T.TypeName,
            COUNT(Q.QuestionID) AS QuestionCountInCurrentMonth
    FROM    TypeQuestion T
    LEFT JOIN Question Q
           ON Q.TypeID = T.TypeID
          AND MONTH(Q.CreateDate) = MONTH(CURDATE())
          AND YEAR(Q.CreateDate)  = YEAR(CURDATE())
    GROUP BY T.TypeID, T.TypeName
    ORDER BY T.TypeID;
END$$
DELIMITER ;
 CALL sp_CountQuestionsByType_CurrentMonth();

-- Q4. Trả về TypeID có nhiều câu hỏi nhất (tính toàn bộ)
DROP PROCEDURE IF EXISTS sp_GetTypeId_MostQuestions;
DELIMITER $$
CREATE PROCEDURE sp_GetTypeId_MostQuestions()
BEGIN
    SELECT  T.TypeID
    FROM    TypeQuestion T
    JOIN    Question Q ON Q.TypeID = T.TypeID
    GROUP BY T.TypeID
    ORDER BY COUNT(*) DESC
    LIMIT 1;
END$$
DELIMITER ;
CALL sp_GetTypeId_MostQuestions();

-- Q5. Dùng kết quả Q4 để tìm TypeName tương ứng

-- MySQL không gọi thủ tục trong SELECT, nên ta viết 1 thủ tục trả luôn tên (hoặc trả cả id + name).

DROP PROCEDURE IF EXISTS sp_GetType_MostQuestions;
DELIMITER $$
CREATE PROCEDURE sp_GetType_MostQuestions()
BEGIN
    SELECT  T.TypeID, T.TypeName, COUNT(*) AS TotalQuestions
    FROM    TypeQuestion T
    JOIN    Question Q ON Q.TypeID = T.TypeID
    GROUP BY T.TypeID, T.TypeName
    HAVING  COUNT(*) = (
        SELECT MAX(cnt) FROM (
            SELECT COUNT(*) AS cnt
            FROM Question
            GROUP BY TypeID
        ) x
    );
END$$
DELIMITER ;
 CALL sp_GetType_MostQuestions();

-- Q6. Nhập 1 chuỗi ⇒ trả về:

-- (Result set 1) các Group có tên chứa chuỗi

-- (Result set 2) các User có username chứa chuỗi

DROP PROCEDURE IF EXISTS sp_Search_GroupOrUser_ByKeyword;
DELIMITER $$
CREATE PROCEDURE sp_Search_GroupOrUser_ByKeyword(IN p_keyword VARCHAR(255))
BEGIN
    -- Kết quả 1: Group
    SELECT  G.GroupID, G.GroupName, G.CreatorID, G.CreateDate
    FROM    `Group` G
    WHERE   G.GroupName LIKE CONCAT('%', p_keyword, '%')
    ORDER BY G.GroupName;

    -- Kết quả 2: User (Account)
    SELECT  A.AccountID, A.Username, A.FullName, A.Email, A.CreateDate
    FROM    `Account` A
    WHERE   A.Username LIKE CONCAT('%', p_keyword, '%')
    ORDER BY A.Username;
END$$
DELIMITER ;
 CALL sp_Search_GroupOrUser_ByKeyword('java');
 -- Bản hoàn thiện nên dùng cho Câu 8:
DROP PROCEDURE IF EXISTS sp_LongestQuestionByType;
DELIMITER $$
CREATE PROCEDURE sp_LongestQuestionByType(IN p_TypeName VARCHAR(50))
BEGIN
    SELECT 
        Q.QuestionID,
        Q.Content,
        T.TypeName,
        CHAR_LENGTH(Q.Content) AS ContentLen,
        Q.CreatorID,
        Q.CreateDate
    FROM 
        Question Q
        JOIN TypeQuestion T ON T.TypeID = Q.TypeID
    WHERE 
        T.TypeName = p_TypeName
    HAVING 
        CHAR_LENGTH(Q.Content) = (
            SELECT MAX(CHAR_LENGTH(Q2.Content))
            FROM Question Q2
            JOIN TypeQuestion T2 ON T2.TypeID = Q2.TypeID
            WHERE T2.TypeName = p_TypeName
        );
END$$
DELIMITER ;
call sp_LongestQuestionByType('eassy');
-- q9 Viết 1 store cho phép người dùng xóa exam dựa vào ID

DROP PROCEDURE IF EXISTS sp_DeleteExamByID;
DELIMITER $$
CREATE PROCEDURE sp_DeleteExamByID(IN p_ExamID INT)
BEGIN
    -- Xóa các bản ghi liên quan trong bảng trung gian trước (ví dụ ExamQuestion)
    DELETE FROM ExamQuestion WHERE ExamID = p_ExamID;
    
    -- Sau đó xóa chính exam đó
    DELETE FROM Exam WHERE ExamID = p_ExamID;

    -- In ra số bản ghi đã xóa
    SELECT ROW_COUNT() AS DeletedRows, CONCAT('Exam ID ', p_ExamID, ' deleted successfully!') AS Message;
END$$
DELIMITER ;
 CALL sp_DeleteExamByID(5);


-- q10 Tìm ra các exam được tạo từ 3 năm trước và xóa đi (sử dụng store ở câu 9),sau đó in ra số record đã remove.


DROP PROCEDURE IF EXISTS sp_DeleteOldExams;
DELIMITER $$
CREATE PROCEDURE sp_DeleteOldExams()
BEGIN
    DECLARE v_exam_id INT;
    DECLARE v_deleted_count INT DEFAULT 0;
    
    -- Tạo con trỏ để duyệt từng ExamID cũ hơn 3 năm
    DECLARE cur CURSOR FOR
        SELECT ExamID FROM Exam WHERE CreateDate < DATE_SUB(CURDATE(), INTERVAL 3 YEAR);
    DECLARE CONTINUE HANDLER FOR NOT FOUND CLOSE cur;

    OPEN cur;
    loop_label: LOOP
        FETCH cur INTO v_exam_id;
        IF v_exam_id IS NULL THEN
            LEAVE loop_label;
        END IF;

        -- Gọi store câu 9 để xóa từng exam
        CALL sp_DeleteExamByID(v_exam_id);
        SET v_deleted_count = v_deleted_count + 1;
    END LOOP;
    CLOSE cur;

    SELECT v_deleted_count AS TotalRemoved, 'Exams older than 3 years have been deleted' AS Message;
END$$
DELIMITER ;
 CALL sp_DeleteOldExams();




-- q11 Viết store cho phép xóa phòng ban (Department) theo tên,
-- các account thuộc phòng đó được chuyển về phòng chờ việc (phòng default).

DROP PROCEDURE IF EXISTS sp_DeleteDepartmentByName;
DELIMITER $$
CREATE PROCEDURE sp_DeleteDepartmentByName(IN p_DepartmentName VARCHAR(255))
BEGIN
    DECLARE v_dept_id INT;
    DECLARE v_waiting_id INT;

    -- Lấy ID của phòng cần xóa
    SELECT DepartmentID INTO v_dept_id
    FROM Department WHERE DepartmentName = p_DepartmentName;

    -- Lấy ID của phòng "phòng chờ việc"
    SELECT DepartmentID INTO v_waiting_id
    FROM Department WHERE DepartmentName IN ('Phòng chờ việc', 'Waiting');

    IF v_dept_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Phòng ban không tồn tại';
    END IF;

    -- Chuyển account về phòng chờ việc
    UPDATE Account
    SET DepartmentID = v_waiting_id
    WHERE DepartmentID = v_dept_id;

    -- Xóa phòng ban
    DELETE FROM department WHERE departmentid = v_dept_id;
    SELECT CONCAT('Department "', p_DepartmentName, '" deleted. Accounts moved to waiting dept.') AS Message;
END$$
DELIMITER ;
 CALL sp_DeleteDepartmentByName('Sale');
  
-- q12 Viết store để in ra mỗi tháng có bao nhiêu câu hỏi được tạo trong năm nay

DROP PROCEDURE IF EXISTS sp_CountQuestionsEachMonth_CurrentYear;
DELIMITER $$
CREATE PROCEDURE sp_CountQuestionsEachMonth_CurrentYear()
BEGIN
    SELECT 
        MONTH(CreateDate) AS MonthNumber,
        COUNT(*) AS QuestionCount
    FROM Question
    WHERE YEAR(CreateDate) = YEAR(CURDATE())
    GROUP BY MONTH(CreateDate)
    ORDER BY MonthNumber;
END$$
DELIMITER ;
 CALL sp_CountQuestionsEachMonth_CurrentYear();