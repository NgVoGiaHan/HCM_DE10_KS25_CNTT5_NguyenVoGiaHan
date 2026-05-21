
CREATE DATABASE IF NOT EXISTS company;
USE company;


CREATE TABLE Customers(
	customer_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    email VARCHAR(50) NOT NULL,
    join_date DATETIME NOT NULL DEFAULT (CURRENT_DATE())
);

CREATE TABLE Insurance_Packages (
	package_id VARCHAR(10) PRIMARY KEY,
    package_name VARCHAR(100) NOT NULL,
    max_limit INT NOT NULL CHECK (max_limit > 0),
    base_premium INT NOT NULL CHECK (base_premium > 0),
    -- Sửa đổi: Thêm CHECK ràng buộc tên chứa các từ khóa theo yêu cầu đề bài
    CONSTRAINT chk_package_name CHECK (
		package_name LIKE '%Sức khỏe%' OR 
        package_name LIKE '%Ô tô%' OR 
        package_name LIKE '%Nhân thọ%' OR 
        package_name LIKE '%Du lịch%' OR 
        package_name LIKE '%Tai nạn%'
    )
);

CREATE TABLE Policies (
	policy_id VARCHAR(10) PRIMARY KEY,
    customer_id VARCHAR(10) NOT NULL,
    package_id VARCHAR(10) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATETIME NOT NULL,
    status ENUM ('Active','Expired','Cancelled') DEFAULT 'Active',
    CONSTRAINT fk_pol_customer FOREIGN KEY(customer_id) REFERENCES Customers(customer_id) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT fk_pol_package FOREIGN KEY(package_id) REFERENCES Insurance_Packages(package_id) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT chk_policy_date CHECK (end_date > start_date)
);

CREATE TABLE Claims(
	claim_id VARCHAR(10) PRIMARY KEY,
    policy_id VARCHAR(10) NOT NULL,
    claim_date DATETIME NOT NULL DEFAULT(CURRENT_DATE()),
    claim_amount INT NOT NULL CHECK(claim_amount > 0),
    status VARCHAR(50) NOT NULL DEFAULT 'Pending',
    CONSTRAINT fk_claim_policy FOREIGN KEY(policy_id) REFERENCES Policies(policy_id),
    CONSTRAINT chk_claim_status CHECK (status IN ('Pending','Approved','Rejected'))
);

CREATE TABLE Claim_Processing_Log (
	log_id VARCHAR(10) PRIMARY KEY,
    claim_id VARCHAR(10) NOT NULL,
    action_detail TEXT NOT NULL, 
    recorded_at DATETIME NOT NULL DEFAULT(CURRENT_TIMESTAMP()),
    processor VARCHAR(50) NOT NULL,
    CONSTRAINT fk_log_claim FOREIGN KEY(claim_id) REFERENCES Claims (claim_id)
);



INSERT INTO Customers (customer_id,full_name,phone_number,email,join_date) VALUES
('C001','Nguyen Hoang Long','0901112223','long.nh@gmail.com','2024-01-15'),
('C002','Tran Thi Kim Anh ','0988877766','anh.tk@yahoo.com','2024-03-10'),
('C003','Le Hoang Nam','0903334445','nam.lh@outlook.com','2025-05-20'),
('C004','Pham Minh Duc','0355556667','duc.pm@gmail.com','2025-08-12'),
('C005','Hoang Thu Thao','0779998881','thao.ht@gmail.com','2026-01-01');

INSERT INTO Insurance_Packages (package_id,package_name,max_limit,base_premium) VALUES
('PKG01','Bảo hiểm Sức khỏe Gold',500000000,5000000),
('PKG02','Bảo hiểm Ô tô Liberty',1000000000,15000000),
('PKG03','Bảo hiểm Nhân thọ An Bình',2000000000,25000000),
('PKG04','Bảo hiểm Du lịch Quốc tế ',100000000,1000000),
('PKG05','Bảo hiểm Tai nạn 24/7',200000000,2500000);

INSERT INTO Policies(policy_id,customer_id,package_id,start_date,end_date,status) VALUES 
('POL101','C001','PKG01','2024-01-15','2025-01-15','Expired'),
('POL102','C002','PKG02','2024-03-10','2026-03-10','Active'),
('POL103','C003','PKG03','2025-05-20','2035-05-20','Active'),
('POL104','C004','PKG04','2025-08-12','2025-09-12','Expired'),
('POL105','C005','PKG01','2026-01-01','2027-01-01','Active');

INSERT INTO Claims (claim_id,policy_id,claim_date,claim_amount,status) VALUES 
('CLM901','POL102','2024-06-15',12000000,'Approved'),
('CLM902','POL103','2025-10-20',50000000,'Pending'),
('CLM903','POL101','2024-11-05',5500000,'Approved'),
('CLM904','POL105','2026-01-15',2000000,'Rejected'),
('CLM905','POL102','2025-02-10',120000000,'Approved');

INSERT INTO Claim_Processing_Log (log_id,claim_id,action_detail,recorded_at,processor) VALUES
('L001','CLM901','Đã nhận hồ sơ hiện trường','2024-06-15 09:00','Admin_01'),
('L002','CLM901','Chấp nhận bồi thường xe tai nạn','2024-06-20 14:30','Admin_01'),
('L003','CLM902','Đang thẩm định hồ sơ bệnh án','2025-10-21 10:00','Admin_02'),
('L004','CLM904','Từ chối do lỗi cố ý của khách hàng','2026-01-16 16:00','Admin_03'),
('L005','CLM905','Đã thanh toán qua chuyển khoản','2025-02-15 08:30','Accountant_01');



-- Câu 1: Tăng phí bảo hiểm cơ bản 15% cho max_limit > 500.000.000
UPDATE Insurance_Packages
SET base_premium = base_premium * 1.15
WHERE max_limit > 500000000;

-- Câu 2: Xóa nhật ký trước ngày 2025-06-20
DELETE FROM Claim_Processing_Log WHERE recorded_at < '2025-06-20';


-- Câu 1: Hợp đồng 'Active' kết thúc trong năm 2026
SELECT * FROM Policies 
WHERE status = 'Active' AND end_date BETWEEN '2026-01-01 00:00:00' AND '2026-12-31 23:59:59';

-- Câu 2: Khách hàng tên 'Hoang', tham gia từ năm 2025 đến nay
SELECT full_name, email
FROM Customers
WHERE full_name LIKE '%Hoang%' AND join_date >= '2025-01-01';

-- Câu 3: Lấy 3 dòng tiền bồi thường cao thứ 2, 3, 4 (bỏ qua dòng cao nhất)
SELECT claim_amount 
FROM Claims
ORDER BY claim_amount DESC
LIMIT 3 OFFSET 1;


-- Câu 1: Hiển thị cả hợp đồng chưa có yêu cầu bồi thường (Dùng Left Join với Claims)
SELECT c.full_name, i.package_name, p.start_date, s.claim_amount
FROM Customers c
INNER JOIN Policies p ON c.customer_id = p.customer_id
INNER JOIN Insurance_Packages i ON i.package_id = p.package_id
LEFT JOIN Claims s ON s.policy_id = p.policy_id;

-- Câu 2: Tổng số tiền bồi thường đã chi trả (status = 'Approved') > 50.000.000 theo từng khách hàng
SELECT c.full_name, SUM(s.claim_amount) AS total_approved_amount
FROM Customers c 
INNER JOIN Policies p ON p.customer_id = c.customer_id
INNER JOIN Claims s ON s.policy_id = p.policy_id
WHERE s.status = 'Approved'
GROUP BY c.customer_id, c.full_name
HAVING SUM(s.claim_amount) > 50000000;

-- Câu 3: Gói bảo hiểm có số lượng khách hàng đăng ký nhiều nhất
SELECT i.package_name, COUNT(p.policy_id) AS total_policies
FROM Insurance_Packages i
LEFT JOIN Policies p ON i.package_id = p.package_id
GROUP BY i.package_id, i.package_name
ORDER BY total_policies DESC
LIMIT 1;

----------------------------------

-- Câu 1: Tạo Composite Index tên idx_policy_status_date
CREATE INDEX idx_policy_status_date ON Policies (status, start_date);

-- Câu 2: Tạo View vw_customer_summary
CREATE OR REPLACE VIEW vw_customer_summary AS 
SELECT 
    c.full_name, 
    COUNT(p.policy_id) AS total_policies_owned,
    SUM(i.base_premium) AS total_base_premium
FROM Customers c
LEFT JOIN Policies p ON p.customer_id = c.customer_id
LEFT JOIN Insurance_Packages i ON i.package_id = p.package_id
GROUP BY c.customer_id, c.full_name;

-- Kiểm tra View
SELECT * FROM vw_customer_summary;


-- Câu 1: Tự động ghi log khi một yêu cầu bồi thường chuyển trạng thái sang 'Approved'
DELIMITER //
CREATE TRIGGER trg_after_claim_approved
AFTER UPDATE ON Claims
FOR EACH ROW
BEGIN
    IF NEW.status = 'Approved' AND OLD.status <> 'Approved' THEN
        INSERT INTO Claim_Processing_Log (log_id, claim_id, action_detail, recorded_at, processor)
        VALUES (
            CONCAT('L', FLOOR(RAND() * 900 + 100)), 
            NEW.claim_id, 
            'Payment processed to customer', 
            NOW(), 
            'System_Auto'
        );
    END IF;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_before_delete_policy
BEFORE DELETE ON Policies
FOR EACH ROW
BEGIN
    IF OLD.status = 'Active' THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Cannot delete an Active policy contract!';
    END IF;
END //
DELIMITER ;


-- Câu 1: Kiểm tra hạn mức yêu cầu bồi thường (sp_check_claim_limit)
DELIMITER //
CREATE PROCEDURE sp_check_claim_limit (
    IN p_claim_id VARCHAR(10),
    OUT p_message VARCHAR(50)
)
BEGIN
    DECLARE v_claim_amount INT;
    DECLARE v_max_limit INT;
    
    SELECT c.claim_amount, i.max_limit 
    INTO v_claim_amount, v_max_limit
    FROM Claims c
    INNER JOIN Policies p ON c.policy_id = p.policy_id
    INNER JOIN Insurance_Packages i ON p.package_id = i.package_id
    WHERE c.claim_id = p_claim_id;
    
    IF v_claim_amount > v_max_limit THEN
        SET p_message = 'Exceeded';
    ELSE
        SET p_message = 'Valid';
    END IF;
END //
DELIMITER ;


-- Câu 2: Viết Stored Procedure sp_cancel_policy để hủy một hợp đồng bảo hiểm sử dụng Transaction
DELIMITER //
CREATE PROCEDURE sp_cancel_policy (
    IN p_policy_id VARCHAR(10),
    IN p_claim_id VARCHAR(10),
    OUT p_message VARCHAR(50)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Failed';
    END;

    START TRANSACTION;
    
    IF NOT EXISTS (SELECT 1 FROM Policies WHERE policy_id = p_policy_id) THEN
        SET p_message = 'Policy not found';
        ROLLBACK;
        
    ELSEIF NOT EXISTS (SELECT 1 FROM Claims WHERE claim_id = p_claim_id AND policy_id = p_policy_id) THEN
        SET p_message = 'Invalid claim for policy';
        ROLLBACK;
        
    ELSE
        UPDATE Policies 
        SET status = 'Cancelled' 
        WHERE policy_id = p_policy_id;
        
        INSERT INTO Claim_Processing_Log (log_id, claim_id, action_detail, recorded_at, processor)
        VALUES (
            CONCAT('L', FLOOR(RAND() * 900 + 100)),
            p_claim_id,
            'Customer requested cancellation',
            NOW(),
            'System_Proc'
        );
        
        COMMIT;
        SET p_message = 'Cancelled successfully';
    END IF;
END //
DELIMITER ;