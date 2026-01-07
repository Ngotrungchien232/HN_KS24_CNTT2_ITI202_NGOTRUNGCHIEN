CREATE DATABASE mini_project_ss08;
USE mini_project_ss08;

-- Xóa bảng nếu đã tồn tại (để chạy lại nhiều lần)
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS guests;

-- Bảng khách hàng
CREATE TABLE guests (
    guest_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_name VARCHAR(100),
    phone VARCHAR(20)
);

-- Bảng phòng
CREATE TABLE rooms (
    room_id INT PRIMARY KEY AUTO_INCREMENT,
    room_type VARCHAR(50),
    price_per_day DECIMAL(10,0)
);

-- Bảng đặt phòng
CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_id INT,
    room_id INT,
    check_in DATE,
    check_out DATE,
    FOREIGN KEY (guest_id) REFERENCES guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);

INSERT INTO guests (guest_name, phone) VALUES
('Nguyễn Văn An', '0901111111'),
('Trần Thị Bình', '0902222222'),
('Lê Văn Cường', '0903333333'),
('Phạm Thị Dung', '0904444444'),
('Hoàng Văn Em', '0905555555');

INSERT INTO rooms (room_type, price_per_day) VALUES
('Standard', 500000),
('Standard', 500000),
('Deluxe', 800000),
('Deluxe', 800000),
('VIP', 1500000),
('VIP', 2000000);

INSERT INTO bookings (guest_id, room_id, check_in, check_out) VALUES
(1, 1, '2024-01-10', '2024-01-12'), -- 2 ngày
(1, 3, '2024-03-05', '2024-03-10'), -- 5 ngày
(2, 2, '2024-02-01', '2024-02-03'), -- 2 ngày
(2, 5, '2024-04-15', '2024-04-18'), -- 3 ngày
(3, 4, '2023-12-20', '2023-12-25'), -- 5 ngày
(3, 6, '2024-05-01', '2024-05-06'), -- 5 ngày
(4, 1, '2024-06-10', '2024-06-11'); -- 1 ngày


-- PHẦN I: dùng truy vấn cơ bản 

-- 1. Liệt kê tên khách và số điện thoại
select guest_name, phone from guests;

-- 2. Liệt kê các loại phòng khác nhau
select distinct room_type from rooms;

-- 3. Hiển thị loại phòng và giá thuê sắp xếp tăng
select room_type, price_per_day 
from rooms 
-- dùng asc tăng
order by price_per_day asc;

-- 4. Hiển thị các phòng có giá lớn hơn 1.000.000
select  * from rooms where price_per_day > 1000000;

-- 5. Liệt kê các lần đặt phòng trong năm 2024
select * from bookings where year(check_in) = 2024;

-- 6. Số lượng phòng của từng loại
select room_type, COUNT(*) as so_luong_phong
from rooms 
group by  room_type;

-- PHẦN II: sử dụng truy vấn nâng cao 

-- 1. Danh sách đặt phòng chi tiết (Tên khách, Loại phòng, Ngày check-in)
select g.guest_name, r.room_type, b.check_in
from bookings b
join guests g on b.guest_id = g.guest_id
join rooms r on b.room_id = r.room_id;

-- 2. Mỗi khách đã đặt phòng bao nhiêu lần
select g.guest_name, COUNT(b.booking_id) as so_lan_dat
from guests g
join bookings b on g.guest_id = b.guest_id
group by  g.guest_id, g.guest_name;

-- 3. Tính doanh thu của mỗi lần đặt phòng
select 
    b.booking_id,
    r.room_type,
    (DATEDIFF(b.check_out, b.check_in) * r.price_per_day) as doanh_thu
from bookings b
join rooms r on b.room_id = r.room_id;

-- 4. Tổng doanh thu của từng loại phòng
select 
    r.room_type,
    sum(DATEDIFF(b.check_out, b.check_in) * r.price_per_day) as tong_doanh_thu
from bookings b
join rooms r on b.room_id = r.room_id
group by  r.room_type;

-- 5. Tìm khách đặt từ 2 lần trở lên
select g.guest_name, count(b.booking_id) as so_lan_dat
from guests g
join bookings b on g.guest_id = b.guest_id
group by  g.guest_id, g.guest_name
having so_lan_dat >= 2;

-- 6. Tìm loại phòng có số lượt đặt nhiều nhất
select r.room_type, COUNT(b.booking_id) AS so_luot_dat
from rooms r
join bookings b on r.room_id = b.room_id
group by r.room_type
order by so_luot_dat desc
limit 1;

-- PHẦN III: sử đụng truy vấn lồng 

-- 1. Phòng có giá cao hơn giá trung bình
select * from rooms 
where price_per_day > (select avg(price_per_day) from rooms);

-- 2. Khách chưa từng đặt phòng
select * from guests 
where guest_id not in (select distinct guest_id from bookings);

-- 3. Tìm phòng (cụ thể) được đặt nhiều lần nhất
select r.room_id, r.room_type, COUNT(b.booking_id) as so_lan_dat
from rooms r

