CREATE TABLE Departments (
    Dept_ID   INT PRIMARY KEY,
    Dept_Name VARCHAR(100)
);

CREATE TABLE Patients (
    Patient_ID INT PRIMARY KEY,
    Full_Name  VARCHAR(100),
    Phone      VARCHAR(20),
    Dept_ID    INT
);

CREATE TABLE Invoices (
    Invoice_ID INT PRIMARY KEY,
    Patient_ID INT,
    Amount     DECIMAL(10, 2)
);

INSERT INTO Departments VALUES (1, 'Nội'), (2, 'Ngoại');

INSERT INTO Patients VALUES
    (1, 'Minh Thu',  '0901111111', 1),
    (2, 'Hồng Vân',  '0902222222', 1),
    (3, 'Cao Cường', '0903333333', 2);

INSERT INTO Invoices VALUES
    (101, 1, 500000.00),
    (102, 1, 300000.00),
    (103, 2, 150000.00),
    (104, 3, 800000.00);


DELIMITER //
CREATE PROCEDURE GetPatientDebt(
    IN  p_patient_id INT,
    IN  p_phone      VARCHAR(20),
    OUT p_total_debt DECIMAL(10, 2),
    OUT p_status_msg VARCHAR(255)
)
BEGIN
    DECLARE v_debt DECIMAL(10, 2) DEFAULT 0;

    IF p_patient_id IS NULL AND p_phone IS NULL THEN
        SET p_total_debt = 0;
        SET p_status_msg = 'Lỗi: Vui lòng nhập ID hoặc Số điện thoại để tra cứu.';

    ELSEIF p_patient_id IS NOT NULL THEN
        SELECT COALESCE(SUM(i.Amount), 0)
        INTO v_debt
        FROM Invoices i
        WHERE i.Patient_ID = p_patient_id;

        IF v_debt = 0 THEN
            SET p_total_debt = 0;
            SET p_status_msg = 'Không tìm thấy bệnh nhân với ID được cung cấp.';
        ELSE
            SET p_total_debt = v_debt;
            SET p_status_msg = CONCAT('Tổng nợ theo ID: ', FORMAT(v_debt, 0), ' VNĐ');
        END IF;

    ELSEIF p_phone IS NOT NULL THEN
        SELECT COALESCE(SUM(i.Amount), 0)
        INTO v_debt
        FROM Invoices i
        JOIN Patients p ON i.Patient_ID = p.Patient_ID
        WHERE p.Phone = p_phone;

        IF v_debt = 0 THEN
            SET p_total_debt = 0;
            SET p_status_msg = 'Không tìm thấy bệnh nhân với SĐT được cung cấp.';
        ELSE
            SET p_total_debt = v_debt;
            SET p_status_msg = CONCAT('Tổng nợ theo SĐT: ', FORMAT(v_debt, 0), ' VNĐ');
        END IF;

    END IF;
END //
DELIMITER ;


CALL GetPatientDebt(1, NULL, @debt, @msg);
SELECT @debt AS Total_Debt, @msg AS Status_Message;

CALL GetPatientDebt(NULL, '0902222222', @debt, @msg);
SELECT @debt AS Total_Debt, @msg AS Status_Message;

CALL GetPatientDebt(NULL, NULL, @debt, @msg);
SELECT @debt AS Total_Debt, @msg AS Status_Message;

CALL GetPatientDebt(999, NULL, @debt, @msg);
SELECT @debt AS Total_Debt, @msg AS Status_Message;