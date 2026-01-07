-- khởi tạo cơ sở dữ liệu
create database sales_management;
use sales_management;

-- 1. tạo bảng và cấu trúc dữ liệu

-- bảng danh mục sản phẩm
create table categories (
    category_id int primary key auto_increment,
    category_name varchar(255) not null unique
);

-- bảng khách hàng
create table customers (
    customer_id int primary key auto_increment,
    customer_name varchar(100) not null,
    email varchar(100) not null unique,
    phone varchar(10) not null unique
);

-- bảng sản phẩm
create table products (
    product_id int primary key auto_increment,
    product_name varchar(255) not null unique,
    price decimal(10,2) not null check (price > 0),
    category_id int not null,
    foreign key (category_id) references categories(category_id)
);

-- bảng đơn hàng
create table orders (
    order_id int primary key auto_increment,
    customer_id int not null,
    order_date datetime default current_timestamp,
    status enum('pending', 'completed', 'cancel') default 'pending',
    foreign key (customer_id) references customers(customer_id)
);

-- bảng chi tiết đơn hàng
create table order_items (
    order_item_id int primary key auto_increment,
    order_id int,
    product_id int,
    quantity int not null check (quantity > 0),
    foreign key (order_id) references orders(order_id),
    foreign key (product_id) references products(product_id)
);

-- ---------------------------------------------------------
-- phần a – truy vấn dữ liệu cơ bản

-- 1. lấy danh sách tất cả danh mục sản phẩm
select * from categories;

-- 2. lấy danh sách đơn hàng có trạng thái là completed
select * from orders where status = 'completed';

-- 3. lấy danh sách sản phẩm và sắp xếp theo giá giảm dần
select * from products order by price desc;

-- 4. lấy 5 sản phẩm có giá cao nhất, bỏ qua 2 sản phẩm đầu tiên
select * from products order by price desc limit 5 offset 2;

-- ---------------------------------------------------------
-- phần b – truy vấn nâng cao

-- 1. lấy danh sách sản phẩm kèm tên danh mục
select p.*, c.category_name 
from products p
join categories c on p.category_id = c.category_id;

-- 2. lấy danh sách đơn hàng gồm: order_id, order_date, customer_name, status
select o.order_id, o.order_date, cu.customer_name, o.status
from orders o
join customers cu on o.customer_id = cu.customer_id;

-- 3. tính tổng số lượng sản phẩm trong từng đơn hàng
select order_id, sum(quantity) as total_quantity
from order_items
group by order_id;

-- 4. thống kê số đơn hàng của mỗi khách hàng
select cu.customer_name, count(o.order_id) as total_orders
from customers cu
left join orders o on cu.customer_id = o.customer_id
group by cu.customer_id, cu.customer_name;

-- 5. lấy danh sách khách hàng có tổng số đơn hàng ≥ 2
select cu.customer_name, count(o.order_id) as total_orders
from customers cu
join orders o on cu.customer_id = o.customer_id
group by cu.customer_id, cu.customer_name
having count(o.order_id) >= 2;

-- 6. thống kê giá trung bình, thấp nhất và cao nhất của sản phẩm theo danh mục
select c.category_name, 
       avg(p.price) as avg_price, 
       min(p.price) as min_price, 
       max(p.price) as max_price
from categories c
join products p on c.category_id = p.category_id
group by c.category_id, c.category_name;

-- ---------------------------------------------------------
-- phần c – truy vấn lồng (subquery)

-- 1. lấy danh sách sản phẩm có giá cao hơn giá trung bình của tất cả sản phẩm
select * from products 
where price > (select avg(price) from products);

-- 2. lấy danh sách khách hàng đã từng đặt ít nhất một đơn hàng
select * from customers 
where customer_id in (select distinct customer_id from orders);

-- 3. lấy đơn hàng có tổng số lượng sản phẩm lớn nhất
select order_id from order_items
group by order_id
having sum(quantity) = (
    select max(total_qty) 
    from (select sum(quantity) as total_qty from order_items group by order_id) as sub
);

-- 4. lấy tên khách hàng đã mua sản phẩm thuộc danh mục có giá trung bình cao nhất
select distinct cu.customer_name
from customers cu
join orders o on cu.customer_id = o.customer_id
join order_items oi on o.order_id = oi.order_id
join products p on oi.product_id = p.product_id
where p.category_id = (
    select category_id from products 
    group by category_id 
    order by avg(price) desc 
    limit 1
);

-- 5. từ bảng tạm (subquery), thống kê tổng số lượng sản phẩm đã mua của từng khách hàng
select temp.customer_name, sum(temp.total_qty) as grand_total
from (
    select cu.customer_name, oi.quantity as total_qty
    from customers cu
    join orders o on cu.customer_id = o.customer_id
    join order_items oi on o.order_id = oi.order_id
) as temp
group by temp.customer_name;

-- 6. viết lại truy vấn lấy sản phẩm có giá cao nhất (đảm bảo subquery trả về 1 giá trị)
select * from products 
where price = (select max(price) from products);