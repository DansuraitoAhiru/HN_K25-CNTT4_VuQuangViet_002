CREATE DATABASE policy_management;
USE policy_management;

CREATE TABLE Customers (
	customer_id VARCHAR(5) PRIMARY KEY,
	fullname VARCHAR(100) NOT NULL,
	phone_number VARCHAR(15) NOT NULL,
	email VARCHAR(100) NOT NULL,
	join_date DATE DEFAULT (CURRENT_DATE())
);

CREATE TABLE Insurance_Packages (
	package_id VARCHAR(5) PRIMARY KEY,
	package_name VARCHAR(100) NOT NULL,
	max_limit INT NOT NULL CHECK(max_limit > 0) DEFAULT 0,
	base_premium DECIMAL(18, 2) NOT NULL
);

CREATE TABLE Policies (
	policy_id VARCHAR(10) PRIMARY KEY,
	customer_id VARCHAR(5) NOT NULL,
    FOREIGN KEY(customer_id) REFERENCES Customers(customer_id),
	package_id VARCHAR(5) NOT NULL,
    FOREIGN KEY(package_id) REFERENCES Insurance_Packages(package_id),
	start_date DATE NOT NULL,
    end_date DATE NOT NULL,
	status VARCHAR(20) CHECK(status IN('Active', 'Expired', 'Cancelled')) DEFAULT 'Active'
);

CREATE TABLE Claims (
	claim_id VARCHAR(10) PRIMARY KEY,
	policy_id VARCHAR(10) NOT NULL,
    FOREIGN KEY(policy_id) REFERENCES Policies(policy_id),
	claim_date DATE NOT NULL,
	claim_amount DECIMAL(18, 2) NOT NULL CHECK(claim_amount>0),
	status VARCHAR(20) NOT NULL CHECK(status IN ('Pending', 'Approved', 'Rejected'))
);

CREATE TABLE Claim_Processing_Log (
	log_id VARCHAR(5) PRIMARY KEY,
	claim_id VARCHAR(10) NOT NULL,
    FOREIGN KEY(claim_id) REFERENCES Claims(claim_id),
	action_detail VARCHAR(255),
	recorded_at DATETIME DEFAULT CURRENT_TIMESTAMP,
	processor VARCHAR(100) NOT NULL
);

INSERT INTO Customers(customer_id, fullname, phone_number, email, join_date)
VALUES
	('C001', 'Nguyen Hoang Long', '0901112223', 'long.nh@gmail.com', '2024-01-15'),
    ('C002', 'Tran Thi Kim Anh', '0988877766', 'anh.tk@yahoo.com', '2024-03-10'),
	('C003', 'Le Hoang Nam', '0903334445', 'nam.lh@outlook.com', '2025-05-20'),
	('C004', 'Pham Minh Duc', '0355556667', 'duc.pm@gmail.com', '2025-08-12'),
	('C005', 'Hoang Thu Thao', '0779998881', 'thao.ht@gmail.com', '2026-05-01');

INSERT INTO Insurance_Packages(package_id, package_name, max_limit, base_premium)
VALUES
	('PKG01', 'Bảo hiểm Sức khỏe Gold', 500000000, 5000000),
	('PKG02', 'Bảo hiểm Ô tô Liberty', 1000000000, 15000000),
	('PKG03', 'Bảo hiểm Nhân thọ An Bình', 2000000000, 25000000),
	('PKG04', 'Bảo hiểm Du lịch Quốc tế', 100000000, 1000000),
	('PKG05', 'Bảo hiểm Tai nạn 24/7', 200000000, 2500000);

INSERT INTO  Policies(policy_id, customer_id, package_id, start_date, end_date, status)
VALUES
	('POL101', 'C001', 'PKG01', '2024-01-15', '2025-01-15', 'Expired'),
	('POL102', 'C002', 'PKG02', '2024-03-10', '2026-03-10', 'Active'),
	('POL103', 'C003', 'PKG03', '2025-05-20', '2035-05-20', 'Active'),
    ('POL104', 'C004', 'PKG04', '2025-08-12', '2025-09-12', 'Expired'),
	('POL105', 'C005', 'PKG01', '2026-01-01', '2027-01-01', 'Active');

INSERT INTO Claims(claim_id, policy_id, claim_date, claim_amount, status)
VALUES
	('CLM901', 'POL102', '2024-06-15', 12000000, 'Approved'),
	('CLM902', 'POL103', '2025-10-20', 50000000, 'Pending'),
	('CLM903', 'POL101', '2024-11-05', 5500000, 'Approved'),
	('CLM904', 'POL105', '2026-01-15', 2000000, 'Rejected'),
	('CLM905', 'POL102', '2025-02-10', 120000000, 'Approved');

INSERT INTO Claim_Processing_Log(log_id, claim_id, action_detail, recorded_at, processor)
VALUES
	('L001', 'CLM901', 'Đã nhận hồ sơ hiện trường', '2024-06-15 09:00', 'Admin_01'),
	('L002', 'CLM901', 'Chấp nhận bồi thường xe tai nạn', '2024-06-20 14:30', 'Admin_01'),
	('L003', 'CLM902', 'Đang thẩm định hồ sơ bệnh án', '2025-10-21 10:00', 'Admin_02'),
    ('L004', 'CLM904', 'Từ chối do lỗi cố ý của khách hàng', '2026-01-16 16:00', 'Admin_03'),
	('L005', 'CLM905', 'Đã thanh toán qua chuyển khoản', '2025-02-15 08:30', 'Accountant_01');

-- cau 1
UPDATE Insurance_Packages
SET base_premium = base_premium * 1.15
WHERE max_limit > 500000000;
SELECT * FROM Insurance_Packages;

-- cau 2
DELETE FROM Claim_Processing_Log
WHERE recorded_at < '2025-06-17';
SELECT * FROM Claim_Processing_Log;

-- Truy van co ban
-- cau 1
SELECT * FROM Policies WHERE status = 'Active' AND YEAR(end_date) = 2026;

-- cau 2
SELECT fullname, email FROM Customers
WHERE fullname like '%Hoang%' AND YEAR(join_date) >= 2025;

-- cau 3
SELECT * FROM Claims
ORDER BY claim_amount DESC
LIMIT 3 OFFSET 1;

-- Truy van nang cao
-- cau 1
SELECT c.fullname, p.package_name, po.start_date, cl.claim_amount
FROM Customers c
LEFT JOIN Policies po ON po.customer_id = c.customer_id
LEFT JOIN Insurance_Packages p ON p.package_id = po.package_id
LEFT JOIN Claims cl ON cl.policy_id = po.policy_id;

-- cau 2
SELECT c.fullname, SUM(cl.claim_amount) as total_amount
FROM Claims cl
JOIN Policies po ON po.policy_id = cl.policy_id
JOIN Customers c ON c.customer_id = po.customer_id
WHERE cl.status = 'Approved'
GROUP BY c.customer_id
HAVING total_amount > 50000000;

-- cau 3
SELECT p.package_id, p.package_name, COUNT(po.customer_id) as total_number
FROM Insurance_Packages p
JOIN Policies po ON po.package_id = p.package_id
GROUP BY p.package_id
ORDER BY total_number DESC
LIMIT 1;

-- index view
-- cau 1
CREATE INDEX idx_policy_status_date ON Policies(status, start_date);

-- cau 2
CREATE VIEW vw_customer_summary AS
SELECT c.fullname, COUNT(po.package_id) as total_number, SUM(p.base_premium) as total_fee
FROM Customers c
JOIN Policies po ON po.customer_id = c.customer_id
JOIN Insurance_Packages p ON p.package_id = po.package_id
GROUP BY c.customer_id;
SELECT * FROM vw_customer_summary;

-- trigger
-- cau 1
DELIMITER //
CREATE TRIGGER trg_after_claim_approved
AFTER UPDATE ON Claims
FOR EACH ROW
BEGIN
	DECLARE v_log_id VARCHAR(5);
    IF New.status = 'Approved' THEN
		SET v_log_id = LAST_INSERT_ID() + 1;
        INSERT INTO Claim_Processing_Log
        VALUES(v_log_id, OLD.claim_id, 'Payment processed to customer', current_date(), 'Admnin');
	END IF;
END //
DELIMITER ;
UPDATE Claims
SET status = 'Approved'
WHERE claim_id = 'CLM902';
SELECT * FROM Claim_Processing_Log;

-- cau 2
DELIMITER //
CREATE TRIGGER prevent_delete_status_active
BEFORE DELETE ON Policies
FOR EACH ROW
BEGIN 
	IF OLD.status = 'Active' THEN
		signal sqlstate '45000'
        SET message_text = 'Ko the xoa hop dong nay co status la Active';
	END IF;
END //
DELIMITER ;
DELETE FROM Policies
WHERE policy_id = 'POL103';