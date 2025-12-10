create database cg_shop;

use cg_shop;

-- drop database cg_shop;

create table products (
	id			int primary key,
    name		varchar(100),
    description text,
    price		decimal,
    quantity	int
);

select * from products;

-- drop table products;

insert into products (id, name, description, price, quantity) values
(1, 'Quần đùi', 'Quần đùi rách gối', 300.00, 25),
(2, 'Áo sơmi', 'Áo sơ mi Hàn Quốc', 250.00, 25),
(3, 'Áo khoác', 'Áo khoác da trơn, đen', 450.00, 25)
;

select * from products;

update products
set price = 350.00
where id = 1;

-- delete from products where id = 1;

alter table products add column is_active bit default 1;
alter table products change column quantity qty int;
alter table products drop column is_active;

select * from products;

-- Learn constraints: not null, unique, check, default
alter table products modify column id int not null;
alter table products modify column name varchar(100) not null;
alter table products modify column description text not null;
alter table products modify column price decimal not null;
alter table products modify column qty int not null;

insert into products (id, name, description, price, qty) values
(6, 'Quần jean2', 'Quần jean xanh đen2', 450, null)
;

alter table products add column link varchar(255) unique;

update products set link = '/quan-dui' where id = 1;
update products set link = '/ao-somi' where id = 2;
update products set link = '/ao-khoac' where id = 3;
update products set link = '/quan-kaki' where id = 4;
update products set link = '/quan-jean' where id = 5;

alter table products
add constraint ck_products_qty check (qty > 0);

update products set qty = -25 where id = 1;

alter table products add column is_active bit default 1;

select * from products;

-- primary key, foreign key, composite key
-- users-roles (n-n) => tách 1 mối quan hệ n-n thành 
-- 2 mối quan hệ 1-n thông qua 1 bảng trung gian
create table roles (
	id int auto_increment primary key,
    name varchar(45) not null,
    description varchar(255)
);

create table users (
	id int auto_increment primary key,
    username varchar(45) not null,
    password varchar(255) not null,
    full_name varchar(255) not null,
    phone varchar(100) not null unique,
    email varchar(255) not null unique
);

create table users_roles (
	user_id int not null,
    role_id int not null,
    primary key (user_id, role_id), -- composite key
    foreign key (user_id) references users(id),
    foreign key (role_id) references roles(id)
);

insert into roles (name, description) values
('ROLE_ADMIN', 'Người dùng'),
('ROLE_USER', 'Quản trị viên')
;

insert into users (username, password, full_name, phone, email) values
('admin123', 'Admin@123', 'CG Admin', '0901234567', 'admin@gmail.com'),
('user123', 'User@123', 'CG User 123', '0901234123', 'user123@gmail.com'),
('user456', 'User@456', 'CG User 456', '0901234456', 'user456@gmail.com')
;

insert into users_roles (user_id, role_id) values
(1, 1),
(2, 2),
(3, 2)
;

select * from products;

delete from products where id = 5;

-- Operators: <>, between, like, in
select * from products where link <> '/ao-khoac';
select * from products where price between 300 and 450;
select * from products where name like 'Áo%';
select * from products where name like '%kaki';

select * from users;
select * from users where full_name like '%User%';

select * from users where full_name like '%User%' or full_name like '%Admin';

select * from products where id in (2,3,4);

update products set is_active = 0 where id = 3;

insert into products (id, name, description, price, qty, link, is_active) values
(6, 'Quần jean', 'Quần jean xanh đen', 250, 15, '/quan-jean-xanh-den', false)
;

insert into products 

select * from products;

-- AND, OR, NOT
select * from products where price >= 300 and is_active = 1;

select * from products where price >= 300 or is_active = 1;

select * from products where not is_active = 0;

-- Lấy ra danh sách sản phẩm có giá nằm ngoài khoảng 300-450 và số lượng > 20 và đang hoạt động
select * from products where (price < 300 or price > 450) and qty > 20 and not is_active = 0;

-- customers -> orders -> orders_details -> products (1-N, 1-N)
create table customers (
	id int auto_increment primary key,
    full_name varchar(255) not null,
    phone varchar(100) not null unique,
    email varchar(255) not null unique,
    address varchar(255) not null
);

create table orders (
	id int auto_increment primary key,
    customer_id int not null,
    order_date date not null,
    total double not null,
    foreign key (customer_id) references customers(id)
);

create table orders_details (
	id int auto_increment primary key,
    order_id int not null,
    product_id int not null,
    qty int not null,
    price double not null,
    foreign key (order_id) references orders(id),
    foreign key (product_id) references products(id)
);

insert into customers (full_name, phone, email, address) values
('Nguyễn Văn Tèo', '0901234567', 'teo@gmail.com', '123 CMT8, Q.Nam Từ Liêm, TP.HN'),
('Lê Trạng Tý', '0901234789', 'ty@gmail.com', '456 CMT8, Q.10, TP.HCM')
;

insert into orders (customer_id, order_date, total) values
(1, current_date(), 5000.00),
(2, current_date(), 10000.00)
;

insert into orders_details (order_id, product_id, qty, price) values
(1, 6, 6, 500.00),
(1, 2, 6, 333.33),
(2, 3, 10, 1000.00)
;

-- INNER JOIN: Hiển thị danh sách đơn hàng và tên khách hàng của đơn hàng đó
select o.id as order_id, c.full_name as customer_name, 
		o.order_date, o.total as order_total
from customers c
inner join orders o on o.customer_id = c.id;

select * from products;

-- LEFT JOIN: Hiển thị danh sách tất cả sản phẩm và chi tiết đơn hàng
select p.id as product_id, p.name as product_name,
		od.id as order_detail_id, od.product_id
from products p
left join orders_details od on p.id = od.product_id;

-- RIGHT JOIN: Hiển thị danh sách tất cả chi tiết đơn hàng và đơn hàng 
insert into roles (name, description) values
('ROLE_COORDINATOR', 'Cộng tác viên')
;

select *
from users_roles ur 
right join roles r on ur.role_id = r.id;

-- JOIN nhiều hơn 2 bảng
select *
from users u
join users_roles ur on u.id = ur.user_id
join roles r on ur.role_id = r.id;

-- FULL OUTER JOIN
CREATE TABLE students (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(255),
    course_id INT
);
INSERT INTO students (student_id, student_name, course_id)
VALUES
    (1, 'Alice', 101),
    (2, 'Bob', 102),
    (3, 'Charlie', NULL),
    (4, 'David', 103);
    
CREATE TABLE courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(50) NOT NULL
);
INSERT INTO courses (course_id, course_name)
VALUES
    (101, 'Mathematics'),
    (102, 'Physics'),
    (103, 'Chemistry'),
    (104, 'Computer Science');
    
select * from students;
select * from courses;

select * 
from students s
inner join courses c on s.course_id = c.course_id;
    
-- Example 1: Enrolled Students and Courses
SELECT s.student_id, s.student_name, c.course_name
FROM students s
LEFT JOIN courses c ON s.course_id = c.course_id
UNION
SELECT s.student_id, s.student_name, c.course_name
FROM students s
RIGHT JOIN courses c ON s.course_id = c.course_id;

-- ORDER BY -> ASC | DESC
select * from products;

select * from products order by price asc;
select * from products order by price desc;

-- GROUP BY, ORDER BY
select * from products;
alter table products add column product_type varchar(45);
update products set product_type = 'Quần' where id in (1, 4, 6);
update products set product_type = 'Áo' where id in (2, 3);

-- Đếm số lượng quần và số lượng áo có trong bảng products
select count(id) as qty, product_type
from products
group by product_type;

select product_type, count(id) as qty  
from products
group by product_type
order by qty asc;

-- HAVING
select count(id) as qty, product_type
from products p
group by product_type
having qty > 2;









































