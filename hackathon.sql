CREATE DATABASE BorrowBook ;
use  BorrowBook ;


-- Phần 1 
-- 1. Tạo 4 bảng 
CREATE TABLE Users(
		user_id VARCHAR(5) PRIMARY KEY NOT NULL ,
        full_name VARCHAR(100) NOT NULL ,
        email VARCHAR(100) NOT NULL UNIQUE ,
        phone VARCHAR(15) NOT NULL UNIQUE 
);

CREATE TABLE Categories (
		category_id VARCHAR(5) PRIMARY KEY NOT NULL ,
        category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Book (
		book_id VARCHAR(5) PRIMARY KEY NOT NULL,
        title VARCHAR(100) NOT NULL UNIQUE,
        category_id VARCHAR(5) NOT NULL ,
        price DECIMAL(10,2) NOT NULL ,
        stock INT NOT NULL CHECK(stock>0)  ,
        FOREIGN KEY (category_id) REFERENCES Categories(category_id)  
        
);

CREATE TABLE Borrows(
		borrow_id INT AUTO_INCREMENT PRIMARY KEY ,
        user_id VARCHAR(5) NOT NULL ,
        book_id VARCHAR(5) NOT NULL ,
        borrow_date DATE NOT NULL, 
        status VARCHAR(20) NOT NULL ,
        
        
		FOREIGN KEY (user_id) REFERENCES Users(user_id) ,
        FOREIGN KEY (book_id) REFERENCES Book(book_id)
        
);


-- 2. Chèn dữ liệu mẫu 
-- Bảng Users 
INSERT INTO Users VALUES 
('U01' , 'Nguyễn Văn An' , 'a@m.com' , '0912345678'),
('U02' , 'Trần Thị Bich' , 'b@m.com' , '0923456789'),
('U03' , 'Lê Hoàng Minh' , 'mi@m.com' , '0934567890'),
('U04' , 'Phạm Thu Hà' , 'h@m.com' , '0945678901'),
('U05' , 'Võ Quốc Huy' , 'hu@gmail.com' , '0956789012');


-- Bảng Categories 
INSERT INTO Categories VALUES 
('C01','IT'),
('C02','Literature'),
('C03','Science'),
('C04','History');

-- Bảng Book 
INSERT INTO Book VALUES
('B01','Clean Code','C01',250000.00,10) ,
('B02','Design Pattern','C01',300000.00,5) ,
('B03','Tat Den','C02',50000.00,20) ,
('B04','Universe','C03',150000.00,8) ,
('B05','Sapiens','C04',200000.00,15) ;


-- Bảng Borrows 
INSERT INTO Borrows VALUES 
(1,'U01','B01','2025-10-01','Borrowing'),
(2,'U02','B03','2025-10-02','Returned'),
(3,'U03','B02','2025-10-03','Returned'),
(4,'U04','B05','2025-10-04','Lost'),
(5,'U05','B01','2025-10-05','Borrowing');


-- 3. Tăng sách 'Sapiens' thêm 10 quyển và giá thêm 5%
UPDATE Book 
SET stock = stock + 10 , 
price = price * 1.05 
WHERE title = 'Sapiens' ;


-- 4. Cập nhật số điện thoại của user có user_id = 'U03' thành 0999999999
UPDATE Users 
SET phone = 0999999999 
WHERE user_id = 'U03' ;


-- 5. Xoá tất cả các bản ghi mượn sách trong bảng Borrow có trang thái là 'Returned' và mượn trước ngày '2025-10-03'
DELETE FROM Borrows 
WHERE status = 'Returned' AND 
( borrow_date < '2025-10-03') ;


-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN 

-- 6. Liệt kê các sách gồm book_id , title , price có giá đền bù từ 100000 đến 250000 và đang có stock > 0 
SELECT book_id , title , price 
FROM Book 
WHERE (price BETWEEN 100000 AND 250000 ) AND stock > 0 ; 


-- 7. Lấy thông tin full_name , email của những người dùng họ Nguyen
SELECT full_name , email 
FROM Users 
WHERE full_name LIKE 'Nguyen%' ;


-- 8. Hiển thị danh sách mượn gồm borrow_id , user_id , borrow_date ( borrow_date giảm dần ) 
SELECT borrow_id , user_id , borrow_date
FROM Borrows 
ORDER BY borrow_date DESC ;

-- 9. Lấy ra 3 sách có giá đền bù đắt nhất thư viện 
SELECT title , price 
FROM Book 
ORDER BY price DESC 
LIMIT 3 ;


-- 10. Hiển thị danh sách title , stock từ bảng Book , bỏ qua 2 sách đầu tiên và lấy 2 sách tiếp theo 
SELECT title , stock 
FROM Book 
LIMIT 2 OFFSET 2 ;


-- Phần 3 

-- 11. Hiển thị danh sách gồm : borrow_id , full_name , title , borrow_date . 
-- Chỉ lấy những phiếu đang có trang thái 'Borrowing'
SELECT  br.borrow_id , u.full_name , b.title , br.borrow_date
FROM Borrows br
JOIN Users u 
ON u.user_id = br.user_id 
JOIN Book b
ON  b.book_id = br.book_id 
WHERE br.status = 'Borrowing' ;



-- 12. Liệt kê tất cả các category và title thuộc danh mục đó. Hiển thị cả hững danh mục chưa có cuốn sách nào 
SELECT c.category_name , b.title
FROM Categories c
LEFT JOIN Book b 
ON c.category_id = b.category_id ;


-- 13. Tính tổng số lượt mượn sách theo từng trạng thái (status) . Kết quả gồm hai cột: status và Total_Borrows
SELECT status , COUNT(borrow_id) AS Total_Borrows
FROM Borrows 
GROUP BY status ;


-- 14. Thống kê số lượng sách mà mỗi người dùng đã mượn . Chỉ hiển thị tên người dùng có 2 lượt mượn trở lên 
SELECT u.full_name , COUNT(b.book_id) AS total_borrow 
FROM Borrows b
JOIN Users u 
ON u.user_id = b.user_id 
GROUP BY u.full_name 
HAVING  COUNT(b.book_id) > 1 ;


-- 15. Lấy thông tin chi tiết các cuốn sách có giá đền bù nhỏ hơn giá đền bù trung bình 
-- của tất cả các cuốn sách trong thư viện 

SELECT book_id , title , price , stock
FROM Book 
WHERE price < (
SELECT AVG(price) 
FROM Book ) ;

-- 16. Hiển thị full_name và phone của những người dùng đã từng mượn cuốn sách có tên là 'Clean Code' 

SELECT u.full_name , u.phone , b.title AS book_borrowed 
FROM Borrows br
JOIN Users u 
ON u.user_id =   br.user_id 
JOIN Book b 
ON b.book_id = br.book_id 
WHERE b.title = 'Clean Code' ;



