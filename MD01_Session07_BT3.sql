-- Tạo bảng bài viết
CREATE TABLE post
(
    post_id    SERIAL PRIMARY KEY,
    user_id    INT NOT NULL,
    content    TEXT,
    tags       TEXT[],
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_public  BOOLEAN   DEFAULT TRUE
);

-- Tạo bảng lượt thích (Bảng trung gian n-n)
CREATE TABLE post_like
(
    user_id  INT NOT NULL,
    post_id  INT NOT NULL,
    liked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, post_id)
);

INSERT INTO post (user_id, content, tags, is_public)
VALUES (1, 'Hôm nay vừa setup xong con ESP32 chạy cực mượt!', ARRAY ['iot', 'esp32', 'hardware'], true),
       (2, 'Làm sao để tối ưu GIN Index cho bảng hàng triệu dòng?', ARRAY ['database', 'postgresql', 'tips'], true),
       (3, 'Java Spring Boot thực sự quá mạnh mẽ cho backend.', ARRAY ['java', 'backend', 'coding'], true),
       (4, 'Meme mới về dân lập trình, xem ngay tại MemePicker.com!', ARRAY ['humor', 'developer', 'web'], true),
       (1, 'Đang nghiên cứu về giao thức Zigbee cho nhà thông minh.', ARRAY ['iot', 'zigbee', 'smart-home'], true),
       (5, 'Thiết kế database cho CineStay tốn nhiều thời gian hơn mình tưởng.', ARRAY ['sql', 'design', 'project'],
        true),
       (2, 'Sự khác biệt giữa View và Materialized View là gì?', ARRAY ['database', 'learning'], false),
       (6, 'Vừa deploy thành công CV website lên domain chuong2004.me!', ARRAY ['web', 'portfolio', 'career'], true),
       (3, 'Học thuật toán bằng Java không khó như bạn nghĩ.', ARRAY ['java', 'algorithms'], true),
       (4, 'Tại sao SQL Server lại chậm khi Page Split xảy ra?', ARRAY ['sqlserver', 'performance'], true);

INSERT INTO post_like (user_id, post_id)
VALUES (1, 2),
       (1, 4),
       (2, 1),
       (2, 3),
       (3, 1),
       (4, 5),
       (5, 6),
       (6, 8),
       (1, 10),
       (2, 9);

--1 Tạo Expression Index sử dụng LOWER(content) để tăng tốc tìm kiếm
CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE INDEX idx_post_content_trgm ON post USING gin (LOWER(content) gin_trgm_ops);
explain analyse select p.content
from post p
where p.content ilike '%c%';

--2
create index idx_post_tags on post using gin (tags);

explain analyze select p.tags
from post p
where p.tags @> ARRAY['iot', 'esp32'];

--3
create index idx_post_recent_public
on post (created_at desc)
where is_public = true;

explain analyze select *
from post
where is_public = true and created_at >= NOW() - INTERVAL '7 days';

--4
create index idx_post_like_user_id on post_like (user_id);

explain analyze select pl.user_id, p.created_at from post_like pl join post p on pl.post_id = p.post_id;