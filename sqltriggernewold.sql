use testingsystem;
DROP TABLE IF EXISTS log_change_department;
CREATE TABLE `log_change_department`(
	id						INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Username				VARCHAR(50) NOT NULL ,
    OldDepartment			VARCHAR(50) NOT NULL,
   -- NewDepartment         VARCHAR(50) NOT NULL,
    ChangeDate				DATETIME NOT NULL
);
SELECT * FROM log_change_department;

DROP TRIGGER IF EXISTS Trg_AfUpdateAccountAdd_log_change_department;
DELIMITER $$
	CREATE TRIGGER Trg_AfUpdateAccountAdd_log_change_department
	AFTER UPDATE ON account
    FOR EACH ROW
    BEGIN		
        DECLARE v_DepartmentName VARCHAR(50);
        SELECT DepartmentName INTO v_DepartmentName FROM department WHERE DepartmentID = OLD.DepartmentID;
       -- SELECT DepartmentName INTO v_DepartmentName FROM department WHERE DepartmentID = new.DepartmentID;
        INSERT INTO log_change_department (Username, OldDepartment,	 ChangeDate) 
        VALUES 								(OLD.Username, 	v_DepartmentName ,now());

    END$$
DELIMITER ;

UPDATE account SET DepartmentID = '4' WHERE (AccountID = '9');



-- Question: Tạo trigger không cho phép thêm user vào department tên 'Sale'
DROP TRIGGER IF EXISTS Trg_BfInsertIntoAccountCheckDepartment;
DELIMITER $$

CREATE TRIGGER Trg_BfInsertIntoAccountCheckDepartment
BEFORE INSERT ON account
FOR EACH ROW
BEGIN
    DECLARE dept_name VARCHAR(50);

    -- Lấy tên phòng ban tương ứng với DepartmentID của user mới
    SELECT DepartmentName INTO dept_name
    FROM department
    WHERE DepartmentID = NEW.DepartmentID;

    -- Nếu là phòng 'Sale' thì chặn insert
    IF (dept_name = 'Sale') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'khong the them !!!';
    END IF;
END$$

DELIMITER $$;
-- cau 3 moi group toi da 5 nguoi
CREATE TRIGGER Trg_BfInsertIntoAccountCheckDepartment
BEFORE INSERT ON `group`
FOR EACH ROW
BEGIN
    DECLARE count_menber INT;
    select count(*) into count_menber 
    from `group`
    group by groupid;
    IF (count_menber >=5) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'khong the them !!!';
    END IF;
END$$

DELIMITER ;
insert into `group` (
