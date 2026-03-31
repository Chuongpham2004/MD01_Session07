create table book
(
    book_id     serial primary key,
    title       varchar(255),
    author      varchar(255),
    genre       varchar(50),
    price       decimal(10, 2),
    description text,
    created_at  timestamp default current_timestamp
);

INSERT INTO book (title, author, genre, price, description)
VALUES ('Clean Code', 'Robert C. Martin', 'Software Engineering', 550000.00,
        'A Handbook of Agile Software Craftsmanship'),
       ('The Pragmatic Programmer', 'Andrew Hunt', 'Software Engineering', 620000.00,
        'Your journey to mastery in software development'),
       ('Design Patterns', 'Erich Gamma', 'Software Engineering', 750000.00,
        'Elements of Reusable Object-Oriented Software'),
       ('Introduction to Algorithms', 'Thomas H. Cormen', 'Computer Science', 950000.00,
        'The standard reference for algorithms globally'),
       ('IoT Fundamentals', 'David Hanes', 'Internet of Things', 890000.00,
        'Networking Technologies and Use Cases for IoT'),
       ('Java: The Complete Reference', 'Herbert Schildt', 'Programming', 720000.00,
        'Comprehensive guide to Java programming'),
       ('Building Microservices', 'Sam Newman', 'Architecture', 680000.00, 'Designing Fine-Grained Systems'),
       ('Refactoring', 'Martin Fowler', 'Software Engineering', 590000.00, 'Improving the Design of Existing Code'),
       ('Database System Concepts', 'Abraham Silberschatz', 'Databases', 820000.00,
        'Core concepts for modern database management'),
       ('Code Complete', 'Steve McConnell', 'Software Engineering', 650000.00,
        'A practical handbook of software construction');

--
create index idx_book_author on book (author);
create index idx_book_genre on book (genre);
create index idx_book_description on book using gin (to_tsvector('english', description));

explain
select *
from book
where author like '%McConnell';
explain
select *
from book
where genre = 'Software Engineering';
explain
select *
from book
where description @@ to_tsquery('english', 'code');



cluster book using idx_book_genre;
explain (analyze, buffers, verbose, costs, timing)
select *
from book
where author like '%McConnell';

INSERT INTO book (title, author, genre, price, description)
SELECT 'Book Title ' || i,
       'Author ' || (i % 100),
       CASE
           WHEN i % 4 = 0 THEN 'Software Engineering'
           WHEN i % 4 = 1 THEN 'Internet of Things'
           WHEN i % 4 = 2 THEN 'Databases'
           ELSE 'Fiction'
           END,
       (random() * 1000000)::DECIMAL(10, 2),
       'Detailed description for book number ' || i || '. This is for testing GIN index and performance.'
FROM generate_series(1, 10000) s(i);

-- Cập nhật lại thống kê để Optimizer biết bảng đã lớn
ANALYZE book;

explain (analyze, buffers, verbose, costs, timing)
select b .*
from book b
where b.author = 'Author 50';

-- cot co cluster, tim trong index nhay thang vao bang
explain (analyze, buffers, verbose, costs, timing)
select *
from book
where genre = 'Software Engineering';

explain (analyze,buffers ,verbose,costs,timing)
select genre
from book
where genre = 'Software Engineering';

--cot ko co index nen scan toan bo bang
explain (analyze, buffers, verbose, costs, timing)
select *
from book
where title like 'Book Title 50';



