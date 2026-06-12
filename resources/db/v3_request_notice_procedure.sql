DELIMITER $$

DROP PROCEDURE IF EXISTS createRequest $$
CREATE PROCEDURE createRequest(
    IN p_uid INT,
    IN p_title VARCHAR(255),
    IN p_content TEXT,
    IN p_type VARCHAR(20)
)
BEGIN
    IF p_type NOT IN ('board', 'onetoone') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '지원하지 않는 문의 유형입니다.';
    END IF;

    INSERT INTO Request(uID, r_title, r_content, r_type, r_status)
    VALUES (p_uid, p_title, p_content, p_type, '대기');
END $$

DROP PROCEDURE IF EXISTS updateResponse $$
CREATE PROCEDURE updateResponse(IN p_request_id INT, IN p_response TEXT)
BEGIN
    UPDATE Request
    SET r_response = p_response, r_status = '답변완료', r_updatedAt = NOW()
    WHERE requestID = p_request_id;
END $$

DROP PROCEDURE IF EXISTS updateRequest $$
CREATE PROCEDURE updateRequest(
    IN p_request_id INT,
    IN p_uid INT,
    IN p_title VARCHAR(255),
    IN p_content TEXT
)
BEGIN
    UPDATE Request
    SET r_title = p_title, r_content = p_content, r_updatedAt = NOW()
    WHERE requestID = p_request_id AND uID = p_uid;
END $$

DROP PROCEDURE IF EXISTS deleteRequest $$
CREATE PROCEDURE deleteRequest(IN p_request_id INT, IN p_uid INT)
BEGIN
    DELETE FROM Request WHERE requestID = p_request_id AND uID = p_uid;
END $$

DROP PROCEDURE IF EXISTS selectAllRequests $$
CREATE PROCEDURE selectAllRequests(IN p_type VARCHAR(20))
BEGIN
    SELECT * FROM Request WHERE r_type = p_type ORDER BY r_createdAt DESC;
END $$

DROP PROCEDURE IF EXISTS selectMyRequest $$
CREATE PROCEDURE selectMyRequest(IN p_uid INT)
BEGIN
    SELECT * FROM Request WHERE uID = p_uid ORDER BY r_createdAt DESC;
END $$

DROP PROCEDURE IF EXISTS NoticeProcedure $$
CREATE PROCEDURE NoticeProcedure(
    IN p_action VARCHAR(20),
    IN p_notice_id INT,
    IN p_title VARCHAR(100),
    IN p_content VARCHAR(255),
    IN p_priority INT,
    IN p_mid INT
)
BEGIN
    CASE p_action
        WHEN 'CREATE' THEN
            INSERT INTO Notice(n_title, n_content, n_createAt, n_updateAt, n_priority, mID)
            VALUES (p_title, p_content, NOW(), NOW(), p_priority, p_mid);
        WHEN 'UPDATE' THEN
            UPDATE Notice
            SET n_title = p_title,
                n_content = p_content,
                n_updateAt = NOW(),
                n_priority = p_priority
            WHERE noticeID = p_notice_id;
        WHEN 'DELETE' THEN
            DELETE FROM Notice WHERE noticeID = p_notice_id;
        WHEN 'SELECT' THEN
            SELECT noticeID, n_title, n_content, n_createAt, n_updateAt, n_priority, mID
            FROM Notice
            ORDER BY n_priority DESC, n_createAt DESC;
        WHEN 'SELECT_ONE' THEN
            SELECT noticeID, n_title, n_content, n_createAt, n_updateAt, n_priority, mID
            FROM Notice
            WHERE noticeID = p_notice_id;
        ELSE
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '지원하지 않는 공지 작업입니다.';
    END CASE;
END $$

DELIMITER ;
