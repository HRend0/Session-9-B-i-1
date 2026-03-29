create schema ss9b1;
create table ss9b1.orders (
order_id serial primary key,
customer_id int,
order_date date,
total_amount decimal(10,2)
);

insert into ss9b1.orders (customer_id, order_date, total_amount)
select 
(random() * 10000)::int, 
now() - (random() * interval '365 days'),
(random() * 5000)::decimal(10,2)
from generate_series(1, 1000000) as i;

explain analyze
select * from ss9b1.orders where customer_id = 555;
create index idx_orders_customer_id on ss9b1.orders using btree (customer_id);
explain analyze
select * from ss9b1.orders where customer_id = 555;

/*
- trước khi tạo index: 
  máy phải thực hiện "sequential scan" (quét tuần tự). 
  execution time thường rơi vào khoảng vài chục đến hàng trăm ms (tùy cấu hình máy) 
  vì phải kiểm tra từng dòng một trong tổng số 1 triệu dòng.

- sau khi tạo index: 
  máy thực hiện "index scan". 
  b-tree giúp tìm kiếm theo cấu trúc cây phân nhánh (độ phức tạp log n).
  execution time sẽ giảm xuống cực thấp, thường chỉ còn dưới 1ms hoặc xấp xỉ 0ms.
*/