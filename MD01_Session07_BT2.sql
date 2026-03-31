-- Tạo bảng khách hàng
CREATE TABLE customer
(
    customer_id SERIAL PRIMARY KEY,
    full_name   VARCHAR(100),
    email       VARCHAR(100),
    phone       VARCHAR(15)
);

-- Tạo bảng đơn hàng
CREATE TABLE orders
(
    order_id     SERIAL PRIMARY KEY,
    customer_id  INT REFERENCES customer (customer_id),
    total_amount DECIMAL(10, 2),
    order_date   DATE
);

INSERT INTO customer (full_name, email, phone)
VALUES ('Chuong Pham', 'chuong.pham@email.com', '0901234567'),
       ('Quoc Anh', 'quocanh.it@email.com', '0912345678'),
       ('Nguyen Minh Tuan', 'tuan.minh@email.com', '0923456789'),
       ('Le Thi Mai', 'mai.le@email.com', '0934567890'),
       ('Tran Hoang Bach', 'bach.tran@email.com', '0945678901'),
       ('Pham Minh Duc', 'duc.pham@email.com', '0956789012'),
       ('Hoang Thu Ha', 'ha.hoang@email.com', '0967890123'),
       ('Vu Anh Tuan', 'tuan.vu@email.com', '0978901234'),
       ('Dang Thi Giang', 'giang.dang@email.com', '0989012345'),
       ('Bui Tien Dung', 'dung.bui@email.com', '0990123456');

INSERT INTO orders (customer_id, total_amount, order_date)
VALUES (1, 24500000.00, '2026-03-01'),
       (2, 4500000.00, '2026-03-05'),
       (1, 1200000.50, '2026-03-10'),
       (3, 850000.00, '2026-03-12'),
       (4, 3200000.00, '2026-03-15'),
       (5, 150000.00, '2026-03-18'),
       (6, 2100000.00, '2026-03-20'),
       (7, 500000.00, '2026-03-22'),
       (8, 950000.00, '2026-03-25'),
       (10, 1250000.00, '2026-03-27');

--1
create view v_order_summary as
    select c.full_name, o.total_amount, o.order_date
    from customer c
join orders o on c.customer_id = o.customer_id;

--2
select * from v_order_summary;

--3 lay thong tin cua tat ca don hang voi dieu kien total_amount > 1000000
create view v_order_summary_high_value as
    select *
    from orders o
    where o.total_amount > 1000000;

select * from v_order_summary_high_value order by total_amount desc;
update v_order_summary_high_value set total_amount = 30000000 where order_id = 1;

--4
create view v_monthly_sales as
    select o.order_date, sum(o.total_amount) as total_amount
    from orders o
    group by o.order_date;

select * from v_monthly_sales;