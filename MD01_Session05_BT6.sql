create table departments
(
    dept_id   serial primary key,
    dept_name varchar(100)
);
create table employees
(
    emp_id    serial primary key,
    emp_name  varchar(100),
    dept_id   integer references departments (dept_id),
    salary    numeric(10, 2),
    hire_date date
);
create table projects
(
    project_id   serial primary key,
    project_name varchar(100),
    dept_id      integer references departments (dept_id)
);

INSERT INTO departments (dept_name)
VALUES ('Software Engineering'),
       ('Internet of Things'),
       ('Web Development'),
       ('Network Administration'),
       ('Database Management'),
       ('Mobile Development'),
       ('UI/UX Design'),
       ('DevOps'),
       ('Artificial Intelligence'),
       ('Cybersecurity');

INSERT INTO employees (emp_name, dept_id, salary, hire_date)
VALUES ('Chuong Pham', 1, 35000000.00, '2025-08-25'),
       ('Quoc Anh', 1, 32000000.00, '2025-12-26'),
       ('Nguyen Minh Tuan', 3, 28000000.00, '2026-01-10'),
       ('Le Thi Mai', 7, 25000000.00, '2026-02-15'),
       ('Tran Hoang Bach', 4, 30000000.00, '2026-01-19'),
       ('Pham Minh Duc', 8, 33000000.00, '2026-02-03'),
       ('Hoang Thi Thu', 2, 29000000.00, '2025-12-18'),
       ('Dang Van Lam', 9, 40000000.00, '2026-03-01'),
       ('Vu Anh Tuan', 5, 31000000.00, '2026-01-21'),
       ('Bui Tien Dung', 10, 36000000.00, '2026-02-10');

INSERT INTO projects (project_name, dept_id)
VALUES ('MemePicker.com', 3),
       ('Quotify App', 6),
       ('Flood Monitoring System', 2),
       ('CineStay Database Design', 5),
       ('Angular First App', 1),
       ('Agribank Internship Portal', 1),
       ('ESP32 Smart Home', 2),
       ('ASP.NET Core API', 1),
       ('Node.js Express Backend', 3),
       ('Spring Boot Microservices', 1);

--1
select e.emp_name as tennhanvien, d.dept_name as tenphongban, e.salary as luong
from employees e
join departments d on e.dept_id = d.dept_id;

--2
select sum(e.salary) as tongluongtoancongty, avg(e.salary) as mucluongtrungbinh, max(e.salary) as luongcaoNhat, min(e.salary) as luongthapNhat, count(e.emp_id) as soNguoiNhanVien
from employees e;

--3
select d.dept_name as tenphongban, avg(e.salary) as mucluongtrungbinh
from departments d
join employees e on d.dept_id = e.dept_id
group by d.dept_name
having avg(e.salary) > 15000000;

--4
select p.project_name as tenproject, d.dept_name as tenphongban, e.emp_name as tennhanvien
from projects p
join departments d on p.dept_id = d.dept_id
join employees e on p.dept_id = e.dept_id;

--5
--C1
select e.salary as luong, e.emp_name as tennhanvien, d.dept_name as tenphongban
from employees e
join departments d on e.dept_id = d.dept_id
where (e.dept_id, e.salary) in (
    select e.dept_id, max(e.salary)
    from employees e
    group by e.dept_id
    order by e.dept_id
);

--C2
select emp_name as tennhanvien, dept_name as tenphongban, salary as luong
from (select e.salary, e.emp_name,  d.dept_name, RANK() over (PARTITION BY e.emp_id order by e.salary desc) as rank from employees e  join departments d on d.dept_id = e.dept_id) as ranked_employees
where rank = 1;