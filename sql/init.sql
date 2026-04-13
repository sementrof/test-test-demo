CREATE TABLE IF NOT EXISTS partners (
    id SERIAL PRIMARY KEY,
    partner_type VARCHAR(50) NOT NULL,
    name VARCHAR(255) NOT NULL,
    director_name VARCHAR(255) NOT NULL,
    email VARCHAR(255),
    phone VARCHAR(50),
    legal_address TEXT,
    inn VARCHAR(12) NOT NULL,
    rating INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS product_types (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    coefficient NUMERIC(6,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS products (
    id SERIAL PRIMARY KEY,
    product_type_id INTEGER NOT NULL REFERENCES product_types(id),
    name VARCHAR(255) NOT NULL,
    article BIGINT NOT NULL,
    min_price NUMERIC(10,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS material_types (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    defect_percent NUMERIC(7,5) NOT NULL
);

CREATE TABLE IF NOT EXISTS partner_sales (
    id SERIAL PRIMARY KEY,
    partner_id INTEGER NOT NULL REFERENCES partners(id),
    product_id INTEGER NOT NULL REFERENCES products(id),
    quantity INTEGER NOT NULL,
    sale_date DATE NOT NULL
);

-- CREATE TABLE IF NOT EXISTS materials (
--     id SERIAL PRIMARY KEY,
--     name VARCHAR(255) NOT NULL,
--     material_type_id INTEGER REFERENCES material_types(id)
-- );
--
-- CREATE TABLE IF NOT EXISTS material_movements (
--     id SERIAL PRIMARY KEY,
--     material_id INTEGER NOT NULL REFERENCES materials(id),
--     movement_type VARCHAR(30) NOT NULL,
--     quantity NUMERIC(10,2) NOT NULL,
--     created_at TIMESTAMP NOT NULL DEFAULT NOW(),
--     comment TEXT
-- );
--
-- CREATE TABLE IF NOT EXISTS product_movements (
--     id SERIAL PRIMARY KEY,
--     product_id INTEGER NOT NULL REFERENCES products(id),
--     movement_type VARCHAR(30) NOT NULL,
--     quantity NUMERIC(10,2) NOT NULL,
--     created_at TIMESTAMP NOT NULL DEFAULT NOW(),
--     comment TEXT
-- );

INSERT INTO partners (id, partner_type, name, director_name, email, phone, legal_address, inn, rating) VALUES
(1, 'ЗАО', 'База Строитель', 'Иванова Александра Ивановна', 'aleksandraivanova@ml.ru', '493 123 45 67', '652050, Кемеровская область, город Юрга, ул. Лесная, 15', '2222455179', 7),
(2, 'ООО', 'Паркет 29', 'Петров Василий Петрович', 'vppetrov@vl.ru', '987 123 56 78', '164500, Архангельская область, город Северодвинск, ул. Строителей, 18', '3333888520', 7),
(3, 'ПАО', 'Стройсервис', 'Соловьев Андрей Николаевич', 'ansolovev@st.ru', '812 223 32 00', '188910, Ленинградская область, город Приморск, ул. Парковая, 21', '4440391035', 7),
(4, 'ОАО', 'Ремонт и отделка', 'Воробьева Екатерина Валерьевна', 'ekaterina.vorobeva@ml.ru', '444 222 33 11', '143960, Московская область, город Реутов, ул. Свободы, 51', '1111520857', 5);

INSERT INTO product_types (id, name, coefficient) VALUES
(1, 'Ламинат', 2.35),
(2, 'Массивная доска', 5.15),
(3, 'Паркетная доска', 4.34),
(4, 'Пробковое покрытие', 1.50);

INSERT INTO products (id, product_type_id, name, article, min_price) VALUES
(1, 3, 'Паркетная доска Ясень темный однополосная 14 мм', 8758385, 4456.90),
(2, 3, 'Инженерная доска Дуб Французская елка однополосная 12 мм', 8858958, 7330.99),
(3, 1, 'Ламинат Дуб дымчато-белый 33 класс 12 мм', 7750282, 1799.33),
(4, 1, 'Ламинат Дуб серый 32 класс 8 мм с фаской', 7028748, 3890.41);

INSERT INTO material_types (id, name, defect_percent) VALUES
(1, 'Тип материала 1', 0.001),
(2, 'Тип материала 2', 0.0095),
(3, 'Тип материала 3', 0.0028),
(4, 'Тип материала 4', 0.0055);

-- INSERT INTO materials (id, name, material_type_id) VALUES
-- (1, 'Материал A', 1),
-- (2, 'Материал B', 2),
-- (3, 'Материал C', 3);

INSERT INTO partner_sales (id, partner_id, product_id, quantity, sale_date) VALUES
(1, 1, 1, 15500, '2023-03-23'),
(2, 1, 3, 12350, '2023-12-18'),
(3, 1, 4, 37400, '2024-06-07'),
(4, 2, 2, 35000, '2022-12-02');

SELECT setval('partners_id_seq', COALESCE((SELECT MAX(id) FROM partners), 1), true);
SELECT setval('product_types_id_seq', COALESCE((SELECT MAX(id) FROM product_types), 1), true);
SELECT setval('products_id_seq', COALESCE((SELECT MAX(id) FROM products), 1), true);
SELECT setval('material_types_id_seq', COALESCE((SELECT MAX(id) FROM material_types), 1), true);
SELECT setval('partner_sales_id_seq', COALESCE((SELECT MAX(id) FROM partner_sales), 1), true);
-- SELECT setval('materials_id_seq', COALESCE((SELECT MAX(id) FROM materials), 1), true);
-- SELECT setval('material_movements_id_seq', COALESCE((SELECT MAX(id) FROM material_movements), 1), true);
-- SELECT setval('product_movements_id_seq', COALESCE((SELECT MAX(id) FROM product_movements), 1), true);
