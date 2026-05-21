-- Phần 1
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
    max_limit INT NOT NULL CHECK (max_limit>0),
    base_premium INT NOT NULL CHECK (base_premium>0)
);

CREATE TABLE Policies (
	policy_id VARCHAR(10) PRIMARY KEY,
    customer_id VARCHAR(10 ) NOT NULL,
    FOREIGN KEY(customer_id) REFERENCES Customers(customer_id),
    package_id VARCHAR(10) NOT NULL ,
    FOREIGN KEY(package_id) REFERENCES Insurance_Packages(package_id),
    start_date DATE NOT NULL,
    end_date DATETIME NOT NULL ,
    status ENUM ('Active','Expired','Cancalled') DEFAULT 'Active'
);

CREATE TABLE Claims(
	claim_id VARCHAR(10) PRIMARY KEY,
    policy_id VARCHAR(10) NOT NULL,
    foreign key(policy_id) references Policies(policy_id),
    claim_date DATETIME NOT NULL DEFAULT(CURRENT_DATE()),
    claim_amount INT NOT NULL CHECK(claim_amount>0),
    status VARCHAR(50) NULL CHECK (status IN ('Pending','Approved','Rejected')) DEFAULT 'Pending'
);

CREATE TABLE Claims_Processing_Log (
	log_id VARCHAR(10) PRIMARY KEY,
    claim_id VARCHAR(10) NOT NULL ,
    FOREIGN KEY(claim_id) REFERENCES Claims (claim_id),
    acction_detail TEXT NOT NULL,
    recorded_at DATETIME NOT NULL DEFAULT(CURRENT_TIMESTAMP()),
    processor VARCHAR(50) NOT NULL 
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

INSERT INTO Claims_Processing_Log (log_id,claim_id,acction_detail,recorded_at,processor) VALUES
('L001','CLM901','Đã nhận hồ sơ hiện trường','2024-06-15 09:00','Admin_01'),
('L002','CLM901','Chấp nhận bồi thường xe tai nạn','2024-06-20 14:30','Admin_01'),
('L003','CLM902','Đang thẩm định hồ sơ bệnh án','2025-10-21 10:00','Admin_02'),
('L004','CLM904','Từ chối do lỗi cố ý của khách hàng','2026-01-16 16:00','Admin_03'),
('L005','CLM905','Đã thanh toán qua chuyển khoản','2025-02-15 08:30','Accountant_01');

-- Câu 1
UPDATE Insurance_Packages
SET base_premium= base_premium*1.15
WHERE max_limit > 500000000;


-- Câu 2

DELETE FROM Claims_Processing_Log WHERE recorded_at < '2025-06-20';

-- Phần 2 

-- Câu 1

SELECT * FROM Policies where status='Active' AND end_date BETWEEN '2026-01-01' AND '2026-12-31';
-- Câu 2

SELECT full_name,email
FROM Customers
WHERE full_name LIKE '%Hoang%' AND join_date > '2025-01-01';

-- Câu 3
SELECT claim_amount 
FROM Claims
ORDER BY claim_amount DESC
LIMIT 3 OFFSET 1;

-- Phần 3
-- Câu 1
SELECT c.full_name,i.package_name,p.start_date,s.claim_amount
FROM Customers c
JOIN Policies p ON  c.customer_id=p.customer_id
INNER JOIN Insurance_Packages i ON i.package_id=p.package_id
LEFT JOIN Claims s ON s.policy_id=p.policy_id;

-- Câu 2
SELECT full_name, sum(claim_amount)
FROM Customers c 
INNER JOIN Policies p ON p.customer_id=c.customer_id
JOIN Claims s ON s.policy_id=p.policy_id
GROUP BY full_name
HAVING sum(claim_amount)>50000000 ;


-- câu 3 
SELECT i.package_name,count(s.claim_amount) AS total_claim_amount
FROM Insurance_Packages i 
INNER JOIN Policies p ON i.package_id=p.package_id
INNER JOIN Claims s ON s.policy_id=p.policy_id
GROUP BY  package_name
HAVING count(s.claim_amount)=2;

-- Phần 4
-- câu 1
-- create index on idx_policy_status_date (status,start_date)  ;

-- câu 2
CREATE VIEW vw_customer_summary AS 
SELECT full_name, count(s.claim_amount) AS total_claim_amount,sum(i.max_limit)
FROM Customers c
INNER JOIN Policies p ON p.customer_id=c.customer_id
INNER JOIN Insurance_Packages i ON i.package_id=p.package_id
INNER JOIN Claims s ON s.policy_id=p.policy_id
GROUP BY  full_name;
SELECT * FROM  vw_customer_summary;

-- Phần 5
-- câu 1 
delimiter //
CREATE TRIGGER trg_after_claim_approved
ALTER INSERT Claims_Processing_Log
FOR EACH ROW
BEGIN 
	IF(NEW.status='Approved') THEN 
		INSERT INTO Claims_Processing_Log
END
delimiter ; 




