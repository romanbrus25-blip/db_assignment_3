create table customers (
    customer_id serial primary key,
    full_name varchar(100) not null,
    email varchar(100) unique not null,
    balance numeric(10,2) default 0
);

create table products (
    product_id serial primary key,
    product_name varchar(100) not null,
    price numeric(10,2) not null,
    stock_quantity int not null
);

create table orders (
    order_id serial primary key,
    customer_id int references customers(customer_id),
    order_date timestamp default current_timestamp,
    total_amount numeric(10,2) default 0
);

create table order_items (
    order_item_id serial primary key,
    order_id int references orders(order_id),
    product_id int references products(product_id),
    quantity int not null,
    price numeric(10,2) not null
);

create table order_log (
    log_id serial primary key,
    order_id int,
    customer_id int,
    action varchar(50),
    log_date timestamp default current_timestamp
);

SELECT * FROM products p 
SELECT * FROM order_items

CREATE OR REPLACE FUNCTION calculate_order_total(p_order_id int)
RETURNS NUMERIC AS $$
DECLARE
    total numeric;
BEGIN
    SELECT COALESCE(SUM(quantity * price), 0)
    INTO total
    FROM order_items
    WHERE order_id = p_order_id;

    RETURN total;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE create_order(p_customer_id int)
LANGUAGE plpgsql AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM customers WHERE customer_id = p_customer_id) THEN
        INSERT INTO orders (customer_id, total_amount, order_date)
        VALUES (p_customer_id, 0, NOW());
    END IF;
END;
$$;

CREATE OR REPLACE PROCEDURE add_product_to_order(
    p_order_id int,
    p_product_id int,
    p_quantity int
)
LANGUAGE plpgsql AS $$
DECLARE
    a_price numeric;
    stock int;
BEGIN
    IF p_quantity <= 0 THEN
        RETURN;
    END IF;

    SELECT price, stock_quantity INTO a_price, stock
    FROM products
    WHERE product_id = p_product_id;

    IF stock >= p_quantity THEN
        INSERT INTO order_items (order_id, product_id, quantity, price)
        VALUES (p_order_id, p_product_id, p_quantity, a_price);

        UPDATE products
        SET stock_quantity = stock_quantity - p_quantity
        WHERE product_id = p_product_id;
    END IF;
END;
$$;

