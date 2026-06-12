DELIMITER $$

DROP PROCEDURE IF EXISTS adminlogin $$
CREATE PROCEDURE adminlogin(IN p_admin_id VARCHAR(50), IN p_admin_pw VARCHAR(255))
BEGIN
    SELECT * FROM Admins WHERE adminID = p_admin_id AND adminPW = p_admin_pw;
END $$

DROP PROCEDURE IF EXISTS changeAdminPassword $$
CREATE PROCEDURE changeAdminPassword(IN p_admin_id VARCHAR(50), IN p_new_pw VARCHAR(255), OUT p_result INT)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Admins WHERE adminID = p_admin_id) THEN
        SET p_result = -1;
    ELSEIF EXISTS (SELECT 1 FROM Admins WHERE adminID = p_admin_id AND adminPW = p_new_pw) THEN
        SET p_result = 0;
    ELSE
        UPDATE Admins SET adminPW = p_new_pw WHERE adminID = p_admin_id;
        SET p_result = 1;
    END IF;
END $$

DROP PROCEDURE IF EXISTS changeUserPassword $$
CREATE PROCEDURE changeUserPassword(
    IN p_user_id VARCHAR(50),
    IN p_phone VARCHAR(50),
    IN p_new_pw VARCHAR(255),
    OUT p_result INT
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Users WHERE userID = p_user_id AND phone = p_phone) THEN
        SET p_result = -1;
    ELSEIF EXISTS (
        SELECT 1 FROM Users WHERE userID = p_user_id AND phone = p_phone AND userPW = p_new_pw
    ) THEN
        SET p_result = 0;
    ELSE
        UPDATE Users SET userPW = p_new_pw WHERE userID = p_user_id AND phone = p_phone;
        SET p_result = 1;
    END IF;
END $$

DROP PROCEDURE IF EXISTS deleteUserInfo $$
CREATE PROCEDURE deleteUserInfo(IN p_user_id VARCHAR(50))
BEGIN
    DELETE FROM Users WHERE userID = p_user_id;
END $$

DROP PROCEDURE IF EXISTS findAdminID $$
CREATE PROCEDURE findAdminID(IN p_admin_name VARCHAR(50), IN p_admin_phone VARCHAR(50))
BEGIN
    SELECT * FROM Admins WHERE adminName = p_admin_name AND adminPhone = p_admin_phone;
END $$

DROP PROCEDURE IF EXISTS findUserID $$
CREATE PROCEDURE findUserID(IN p_name VARCHAR(50), IN p_phone VARCHAR(50))
BEGIN
    SELECT * FROM Users WHERE name = p_name AND phone = p_phone;
END $$

DROP PROCEDURE IF EXISTS registerAdmin $$
CREATE PROCEDURE registerAdmin(
    IN p_role VARCHAR(50),
    IN p_admin_id VARCHAR(50),
    IN p_admin_pw VARCHAR(255),
    IN p_admin_name VARCHAR(50),
    IN p_admin_phone VARCHAR(50)
)
BEGIN
    INSERT INTO Admins(role, adminID, adminPW, adminName, adminPhone)
    VALUES (p_role, p_admin_id, p_admin_pw, p_admin_name, p_admin_phone);
END $$

DROP PROCEDURE IF EXISTS registerUser $$
CREATE PROCEDURE registerUser(
    IN p_name VARCHAR(50),
    IN p_user_id VARCHAR(50),
    IN p_user_pw VARCHAR(255),
    IN p_phone VARCHAR(50),
    IN p_account VARCHAR(50),
    IN p_admin_check VARCHAR(50)
)
BEGIN
    INSERT INTO Users(name, userID, userPW, phone, account, createAt, adminCheck)
    VALUES (p_name, p_user_id, p_user_pw, p_phone, p_account, CURRENT_DATE, p_admin_check);
END $$

DROP PROCEDURE IF EXISTS searchUserInfo $$
CREATE PROCEDURE searchUserInfo(IN p_uid INT)
BEGIN
    SELECT uID, name, userID, phone, account, createAt FROM Users WHERE uID = p_uid;
END $$

DROP PROCEDURE IF EXISTS sp_admin_delete_by_id $$
CREATE PROCEDURE sp_admin_delete_by_id(IN p_admin_id VARCHAR(50))
BEGIN
    DELETE FROM Admins WHERE adminID = p_admin_id;
END $$

DROP PROCEDURE IF EXISTS sp_admin_get_by_mid $$
CREATE PROCEDURE sp_admin_get_by_mid(IN p_mid INT)
BEGIN
    SELECT adminID, adminPW, adminName, role, adminPhone FROM Admins WHERE mID = p_mid;
END $$

DROP PROCEDURE IF EXISTS sp_admin_update_by_id $$
CREATE PROCEDURE sp_admin_update_by_id(
    IN p_admin_id VARCHAR(50),
    IN p_admin_pw VARCHAR(255),
    IN p_admin_name VARCHAR(100),
    IN p_role VARCHAR(20),
    IN p_phone VARCHAR(50),
    IN p_original_admin_id VARCHAR(50)
)
BEGIN
    UPDATE Admins
    SET adminID = p_admin_id,
        adminPW = COALESCE(p_admin_pw, adminPW),
        adminName = COALESCE(p_admin_name, adminName),
        role = COALESCE(p_role, role),
        adminPhone = COALESCE(p_phone, adminPhone)
    WHERE adminID = p_original_admin_id;
END $$

DROP PROCEDURE IF EXISTS sp_user_change_admin_check $$
CREATE PROCEDURE sp_user_change_admin_check(IN p_user_id VARCHAR(50), IN p_status VARCHAR(20))
BEGIN
    UPDATE Users SET adminCheck = p_status WHERE userID = p_user_id;
END $$

DROP PROCEDURE IF EXISTS sp_user_get_by_id $$
CREATE PROCEDURE sp_user_get_by_id(IN p_user_id VARCHAR(50))
BEGIN
    SELECT uID, name, userID, userPW, phone, account, createAt, adminCheck
    FROM Users
    WHERE userID = p_user_id;
END $$

DROP PROCEDURE IF EXISTS sp_user_list_all $$
CREATE PROCEDURE sp_user_list_all()
BEGIN
    SELECT * FROM Users ORDER BY createAt DESC, uID DESC;
END $$

DROP PROCEDURE IF EXISTS sp_user_list_by_status $$
CREATE PROCEDURE sp_user_list_by_status(IN p_status VARCHAR(20))
BEGIN
    SELECT uID, name, userID, phone, account, createAt, adminCheck
    FROM Users
    WHERE adminCheck = p_status
    ORDER BY createAt DESC, uID DESC;
END $$

DROP PROCEDURE IF EXISTS updateUserInfo $$
CREATE PROCEDURE updateUserInfo(
    IN p_name VARCHAR(50),
    IN p_new_user_id VARCHAR(50),
    IN p_phone VARCHAR(50),
    IN p_account VARCHAR(50),
    IN p_original_user_id VARCHAR(50)
)
BEGIN
    UPDATE Users
    SET name = p_name, userID = p_new_user_id, phone = p_phone, account = p_account
    WHERE userID = p_original_user_id;
END $$

DROP PROCEDURE IF EXISTS userlogin $$
CREATE PROCEDURE userlogin(IN p_user_id VARCHAR(50), IN p_user_pw VARCHAR(255))
BEGIN
    SELECT * FROM Users WHERE userID = p_user_id AND userPW = p_user_pw;
END $$

DELIMITER ;
