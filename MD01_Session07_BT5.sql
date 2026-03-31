-- Tạo bảng khách hàng
CREATE TABLE customers
(
    customer_id SERIAL PRIMARY KEY,
    full_name   VARCHAR(100),
    email       VARCHAR(100) UNIQUE,
    city        VARCHAR(50)
);

-- Tạo bảng sản phẩm (với cột category là mảng TEXT[])
CREATE TABLE products
(
    product_id   SERIAL PRIMARY KEY,
    product_name VARCHAR(100),
    category     TEXT[],
    price        NUMERIC(10, 2)
);

-- Tạo bảng đơn hàng
CREATE TABLE orders
(
    order_id    SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers (customer_id),
    product_id  INT REFERENCES products (product_id),
    order_date  DATE,
    quantity    INT
);

--1
INSERT INTO customers (full_name, email, city)
VALUES ('Chuong Pham', 'chuong.pham@email.com', 'Hanoi'),
       ('Le Minh Tuan', 'tuan.le@email.com', 'Ho Chi Minh'),
       ('Nguyen Thu Ha', 'ha.nguyen@email.com', 'Da Nang'),
       ('Hoang Anh', 'anh.hoang@email.com', 'Hanoi'),
       ('Vu Duc', 'duc.vu@email.com', 'Can Tho');

INSERT INTO products (product_name, category, price)
VALUES ('ESP32 Development Board', ARRAY ['iot', 'hardware', 'electronics'], 150000.00),
       ('Java Spring Boot Masterclass', ARRAY ['java', 'software', 'learning'], 450000.00),
       ('PostgreSQL Optimization Guide', ARRAY ['database', 'sql', 'learning'], 320000.00),
       ('Zigbee Smart Gateway', ARRAY ['iot', 'smart-home'], 850000.00),
       ('Mechanical Keyboard G15 Custom', ARRAY ['hardware', 'accessories'], 1200000.00);

INSERT INTO orders (customer_id, product_id, order_date, quantity)
SELECT floor(random() * 5 + 1)::INT,        -- Ngẫu nhiên từ 5 khách hàng trên
       floor(random() * 5 + 1)::INT,        -- Ngẫu nhiên từ 5 sản phẩm trên
       CURRENT_DATE - (random() * 30)::INT, -- Ngày trong vòng 30 ngày qua
       floor(random() * 10 + 1)::INT        -- Số lượng từ 1 đến 10
FROM generate_series(1, 1000);

-- Sau khi bơm xong, nhớ cập nhật thống kê cho database nhé
ANALYZE customers, products, orders;

--2
create index idx_customers_email on customers (email);
create index idx_customers_city on customers using hash (city);
create index idx_products_category on products using gin (category);
--kich hoat extension ho tro btree cho gist
CREATE EXTENSION IF NOT EXISTS btree_gist;
create index idx_products_price on products using gist (price);

--3
-- b-tree
select *
from customers c
where c.email = 'chuong.pham@email.com';
--gin
select *
from products p
where p.category @> ARRAY ['electronics'];
--gist
select *
from products p where p.price between 150000 and 450000;

explain analyze select * from customers c where c.email = 'ha.nguyen@email.com';

--4 thuc hien clustered index tren bang orders theo cot order_date
CREATE INDEX idx_orders_date ON orders USING btree (order_date);
cluster orders using idx_orders_date;

explain analyze select o.order_id, o.order_date
from orders o
where o.order_date = '2026-03-04';

--5
create view v_top_3_customers as
select o.customer_id, count(o.order_id) as total_orders
from orders o
group by o.customer_id
order by total_orders desc
limit 3;

create view v_top_3_customers_total_amount_highest as
select o.customer_id, sum(o.quantity * p.price) as total_amount
from orders o
join products p on o.product_id = p.product_id
group by o.customer_id
order by total_amount desc
limit 3;

create view v_total_amount_by_product as
select p.product_id, sum(o.quantity * p.price) as total_amount
from orders o
join products p on o.product_id = p.product_id
group by p.product_id;

--6
create view v_customer_city as
    select c.customer_id, c.full_name, city from customers c with check option;

update v_customer_city set city = 'HCM' where customer_id = 1;