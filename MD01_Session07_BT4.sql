CREATE TABLE customer
(
    customer_id SERIAL PRIMARY KEY,
    full_name   VARCHAR(100),
    region      VARCHAR(50)
);

CREATE TABLE orders
(
    order_id     SERIAL PRIMARY KEY,
    customer_id  INT REFERENCES customer (customer_id),
    total_amount DECIMAL(10, 2),
    order_date   DATE,
    status       VARCHAR(20)
);

CREATE TABLE product
(
    product_id SERIAL PRIMARY KEY,
    name       VARCHAR(100),
    price      DECIMAL(10, 2),
    category   VARCHAR(50)
);

CREATE TABLE order_detail
(
    order_id   INT REFERENCES orders (order_id),
    product_id INT REFERENCES product (product_id),
    quantity   INT,
    PRIMARY KEY (order_id, product_id)
);

-- 1. Tạo 1.000 khách hàng
INSERT INTO customer (full_name, region)
SELECT
    'Customer ' || i,
    (ARRAY['North', 'South', 'Central', 'Highlands'])[floor(random() * 4 + 1)]
FROM generate_series(1, 1000) s(i);

-- 2. Tạo 500 sản phẩm
INSERT INTO product (name, price, category)
SELECT
    'Product ' || i,
    (random() * 5000000 + 50000)::DECIMAL(10,2),
    (ARRAY['Electronics', 'Home Decor', 'Fashion', 'Sports', 'Books'])[floor(random() * 5 + 1)]
FROM generate_series(1, 500) s(i);

-- 3. Tạo 10.000 đơn hàng (Đây là bảng chính để test Index)
INSERT INTO orders (customer_id, total_amount, order_date, status)
SELECT
    floor(random() * 1000 + 1)::INT,
    (random() * 10000000)::DECIMAL(10,2),
    CURRENT_DATE - (random() * 365)::INT, -- Ngày ngẫu nhiên trong 1 năm qua
    (ARRAY['Pending', 'Shipped', 'Delivered', 'Cancelled'])[floor(random() * 4 + 1)]
FROM generate_series(1, 10000) s(i);

-- 4. Tạo khoảng 25.000 chi tiết đơn hàng (Mỗi đơn có 1-5 sản phẩm)
INSERT INTO order_detail (order_id, product_id, quantity)
SELECT
    o.order_id,
    floor(random() * 500 + 1)::INT,
    floor(random() * 5 + 1)::INT
FROM orders o
         CROSS JOIN LATERAL generate_series(1, 3) -- Tạo tối đa 3 sản phẩm mỗi đơn
ON CONFLICT (order_id, product_id) DO NOTHING;

SELECT count(*) FROM order_detail;
-- QUAN TRỌNG: Cập nhật thống kê để Optimizer hoạt động chuẩn
ANALYZE customer, orders, product, order_detail;

--1
create view v_revenue_by_region as
select c.region, sum(o.total_amount) as total_revenue
from customer c
join orders o on c.customer_id = o.customer_id
group by c.region;

select * from v_revenue_by_region
order by total_revenue desc
limit 3;

--2
create materialized view my_monthly_sales as
    select date_trunc('month', o.order_date) as month, sum(o.total_amount) as monthly_revenue
    from orders o
    group by date_trunc('month', o.order_date);

select * from my_monthly_sales;

create or replace view v_pending_orders as
    select o.order_id, o.customer_id, o.total_amount, o.status from orders o
where o.status = 'Pending' with check option;

update v_pending_orders set status = 'Shipped' where order_id = 3;

--3
create view v_revenue_above_avg as
select region from v_revenue_by_region where total_revenue > (select avg(total_revenue) from v_revenue_by_region);



