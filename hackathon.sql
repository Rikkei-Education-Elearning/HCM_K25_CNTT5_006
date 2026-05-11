CREATE DATABASE Book_manager;

USE Book_manager;

-- Tạo bảng
CREATE TABLE Users (
	user_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL UNIQUE
);

CREATE TABLE Categories (
	category_id VARCHAR(5) PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Books (
	book_id VARCHAR(5) PRIMARY KEY,
    title VARCHAR(100) NOT NULL UNIQUE,
    category_id VARCHAR(5),
    price DECIMAL(10,2) CHECK (price >= 0) DEFAULT 0,
    stock INT NOT NULL,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id) ON DELETE SET NULL
);

CREATE TABLE Borrows (
	borrow_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id VARCHAR(5),
    book_id VARCHAR(5),
    borrow_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id) 
);

-- Thêm thông tin vào bảng
INSERT INTO Users (user_id, full_name, email, phone)
VALUES
	('U01', 'Nguyễn Văn An', 'a@m.com', '0912345678'),
    ('U02', 'Trần Thị Bích', 'b@m.com', '0923456789'),
    ('U03', 'Lê Hoàng Minh', 'mi@m.com', '0934567890'),
    ('U04', 'Phạm Thu Hà', 'h@m.com', '0945678901'),
    ('U05', 'Võ Quốc Huy', 'hu@m.com', '0956789012');
    
INSERT INTO Categories (category_id, category_name)
VALUES 
	('C01', 'IT'),
    ('C02', 'Literature'),
    ('C03', 'Science'),
    ('C04', 'History');
    
INSERT INTO Books (book_id, title, category_id, price, stock)
VALUES 
	('B01', 'Clean Code', 'C01', 250000.00, 10),
    ('B02', 'Design Pattern', 'C01', 300000.00, 5),
    ('B03', 'Tat Den', 'C02', 50000.00, 20),
    ('B04', 'Universe', 'C03', 150000.00, 8),
    ('B05', 'Sapiens', 'C04', 200000.00, 15);
    
INSERT INTO Borrows (borrow_id, user_id, book_id, borrow_date, status)
VALUES 
	(1, 'U01', 'B01', '2025-10-01', 'Borrowing'),
    (2, 'U02', 'B03', '2025-10-02', 'Returned'),
    (3, 'U01', 'B02', '2025-10-03', 'Returned'),
    (4, 'U04', 'B05', '2025-10-04', 'Lost'),
    (5, 'U05', 'B01', '2025-10-05', 'Borrowing');

-- Cập nhật bảng
-- cập nhật giá và số lượng
UPDATE Books 
SET stock = stock + 10, price = price * 1.05
WHERE title = 'Sapiens';

-- cập nhật số điện thoại
UPDATE Users 
SET phone = '0999999999'
WHERE user_id = 'U03';

-- xóa tất cả bản ghi có trạng thái là returned và mượn trước ngày 2025-10-03
DELETE FROM Borrows 
WHERE status = 'Returned' AND borrow_date < '2025-10-03';

-- Truy vấn cơ bản
-- liệt kê danh sách có giá đền bù từ 100000 đến 250000
SELECT book_id, title, price 
FROM Books 
WHERE price BETWEEN 100000 AND 250000;

-- lấy thông tin những người có họ là Nguyen
SELECT full_name, email
FROM Users
WHERE full_name LIKE 'Nguyen%';

-- lấy ra 3 sách có giá đền bù cao nhất trong thư viện
SELECT borrow_id, user_id, borrow_date 
FROM Borrows
ORDER BY borrow_date DESC;

-- hiển thị danh sách bỏ qua 2 sách đầu 
SELECT book_id, title, price
FROM Books 
ORDER BY price DESC
LIMIT 3;

SELECT title, stock 
FROM Books 
LIMIT 3 OFFSET 2;

-- hiển thị danh sách user có phiếu borrowing
SELECT br.borrow_id, u.full_name, b.title, br.borrow_date
FROM Borrows br
JOIN Users u 
ON u.user_id = br.user_id
JOIN Books b 
ON b.book_id = br.book_id
WHERE br.status = 'Borrowing';

-- liệt kê danh mục và tựa sách thuộc danh mục đó
SELECT c.category_name, b.title
FROM Categories c 
LEFT JOIN Books b 
ON b.category_id = c.category_id;

-- Tổng số sách mượn theo trạng thái
SELECT status, COUNT(*) Total_borrow
FROM Borrows 
GROUP BY status;

-- thống kê và hiển thị tên người dùng đã mượn 2 cuốn sách trở lên
SELECT u.full_name, COUNT(b.book_id) so_sach_muon 
FROM Users u
JOIN Borrows b
ON u.user_id = b.user_id
GROUP BY u.user_id
HAVING COUNT(b.book_id) >= 2;

-- Lấy thông tin chi tiết các cuốn sách có giá đền bù nhỏ hơn giá đền bù trung bình của tất cả sách 
SELECT book_id, title, price
FROM Books
WHERE price < (SELECT AVG(price) FROM Books);

-- hiển thị tên và full name những người dùng đã từng mượn cuốn sách clean code
SELECT u.full_name, phone
FROM Users u
JOIN Borrows br
ON u.user_id = br.user_id
JOIN Books b 
ON br.book_id = b.book_id
WHERE br.book_id = (SELECT book_id FROM Books WHERE title = 'Clean Code');
