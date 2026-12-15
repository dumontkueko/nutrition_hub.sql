
CREATE DATABASE nutrition_hub;

SHOW DATABASES;

USE nutrition_hub;

CREATE TABLE users(
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    email VARCHAR(50) NOT NULL UNIQUE,
    birth_date DATE,
    height_cm DECIMAL(5,2),
    joined_date DATE NOT NULL
);

CREATE TABLE foods(
    food_id INT PRIMARY KEY AUTO_INCREMENT,
    food_name VARCHAR(80) NOT NULL,
    calories_per_100g INT NOT NULL CHECK (calories_per_100g >= 0),
    protein_g DECIMAL(5,2) DEFAULT 0 CHECK (protein_g >= 0),
    carbs_g DECIMAL(5,2) DEFAULT 0 CHECK (carbs_g >= 0),
    fats_g DECIMAL(5,2) DEFAULT 0 CHECK (fats_g >= 0)
);

CREATE TABLE meals(
    meal_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    meal_type VARCHAR(20) NOT NULL,
    CHECK (meal_type IN ('breakfast', 'lunch', 'dinner', 'snacks')),
    meal_date DATE NOT NULL,
    CONSTRAINT fk_meals_users
        FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON DELETE CASCADE
);

CREATE TABLE meal_items(
    meal_item_id INT PRIMARY KEY AUTO_INCREMENT,
    meal_id INT NOT NULL,
    food_id INT NOT NULL,
    quantity_g DECIMAL(6,2) NOT NULL CHECK(quantity_g > 0),
    CONSTRAINT fk_items_meal
        FOREIGN KEY (meal_id) REFERENCES meals(meal_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_items_food
        FOREIGN KEY (food_id) REFERENCES foods(food_id)
        ON DELETE RESTRICT
);

CREATE TABLE weight_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    log_date DATE NOT NULL,
    weight_kg DECIMAL(5,2) NOT NULL CHECK(weight_kg > 0),
    CONSTRAINT fk_weight_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
);

SHOW TABLES;

INSERT INTO users(first_name, email, birth_date, height_cm, joined_date) VALUES
('Cole', 'cole123@example.com', '2007-12-15', 166.00, '2026-12-01'),
('Dobrel', 'dobrelk@example.com', '2003-11-24', 180.00, '2026-11-24'),
('Dumont', 'dumontk@example.com', '2004-12-22', 185.00, '2026-11-11');

INSERT INTO foods(food_name, calories_per_100g, protein_g, carbs_g, fats_g) VALUES
('ground beef, cooked', 137, 21.00, 0.00, 5.00),
('potatoes, boiled', 85, 1.9, 20.1, 0.1),
('Egg, boiled', 155, 12.6, 1.1, 10.6),
('Broccoli, cooked', 35, 2.40, 7.20, 0.40),
('Oats, dry', 386, 16.90, 66.30, 6.90),
('Apples', 52, 0.3, 13.8, 0.2);

INSERT INTO meals (user_id, meal_type, meal_date) VALUES
(1, 'breakfast', '2026-12-02'),
(1, 'lunch', '2026-12-02'),
(2, 'breakfast', '2026-12-02'),
(3, 'dinner', '2026-12-02');

INSERT INTO meal_items (meal_id, food_id, quantity_g) VALUES
(1, 5, 50.00),
(1, 4, 120.00),
(2, 1, 200.00),
(2, 2, 150.00),
(2, 6, 100.00),
(3, 3, 120.00),
(3, 4, 100.00),
(4, 1, 180.00),
(4, 2, 200.00);

INSERT INTO weight_log (user_id, log_date, weight_kg) VALUES
(1, '2026-12-01', 78.40),
(1, '2026-12-02', 78.40),
(2, '2026-12-01', 62.30),
(3, '2026-12-02', 85.00);

SELECT 'users' AS table_name, COUNT(*) AS rows_found
FROM users
UNION ALL
SELECT 'foods', COUNT(*) FROM foods
UNION ALL
SELECT 'meals', COUNT(*) FROM meals
UNION ALL
SELECT 'meal_items', COUNT(*) FROM meal_items
UNION ALL
SELECT 'weight_log', COUNT(*) FROM weight_log;

SELECT first_name, email FROM users;

SELECT food_name, calories_per_100g FROM foods
WHERE calories_per_100g < 100
ORDER BY calories_per_100g ASC;

SELECT food_name, carbs_g FROM foods
ORDER BY carbs_g DESC LIMIT 2;

UPDATE foods SET calories_per_100g = 90
WHERE food_name = 'Apples';

SELECT food_name, calories_per_100g FROM foods
WHERE food_name = 'Apples';

UPDATE weight_log SET weight_kg = 77.90
WHERE user_id = 1 AND log_date = '2026-12-02';

INSERT INTO weight_log (user_id, log_date, weight_kg) VALUES
(1, '2026-12-03', 78.00);

DELETE FROM weight_log
WHERE user_id = 1 AND log_date = '2026-12-03';

SELECT * FROM weight_log;

SELECT meals.meal_id, meals.user_id, users.first_name
FROM meals
INNER JOIN users ON meals.user_id = users.user_id;

SELECT users.user_id, users.first_name, meals.meal_id
FROM users
LEFT JOIN meals ON users.user_id = meals.user_id;

INSERT INTO users(first_name, email, joined_date) VALUES
('Kueko', 'kueko@example.com', '2026-12-11');

SELECT u.first_name, m.meal_id
FROM users u
LEFT JOIN meals m ON u.user_id = m.user_id;

DELETE FROM users WHERE first_name = 'Kueko';

SELECT m.meal_id, u.first_name, m.meal_type,
       f.food_name, mi.quantity_g
FROM meal_items mi
JOIN meals m ON mi.meal_id = m.meal_id
JOIN users u ON m.user_id = u.user_id
JOIN foods f ON mi.food_id = f.food_id
ORDER BY m.meal_id;

SELECT m.meal_id, u.first_name, m.meal_type, f.food_name, mi.quantity_g
FROM meal_items mi
JOIN meals m ON mi.meal_id = m.meal_id
JOIN users u ON m.user_id = u.user_id
JOIN foods f ON mi.food_id = f.food_id
WHERE u.first_name = 'Cole'
ORDER BY m.meal_id;

SELECT COUNT(*) AS total_foods FROM foods;

SELECT SUM(calories_per_100g) AS total_calories FROM foods;

SELECT AVG(calories_per_100g) AS average_calories FROM foods;

SELECT MIN(calories_per_100g) AS lowest_calories FROM foods;

SELECT MAX(calories_per_100g) AS highest_calories FROM foods;

SELECT user_id, COUNT(meal_id) AS total_meals
FROM meals
GROUP BY user_id;

SELECT m.meal_id, u.first_name, m.meal_type,
       SUM(mi.quantity_g / 100 * f.calories_per_100g) AS total_kcal
FROM meal_items mi
JOIN meals m ON mi.meal_id = m.meal_id
JOIN users u ON m.user_id = u.user_id
JOIN foods f ON mi.food_id = f.food_id
GROUP BY m.meal_id, u.first_name, m.meal_type
ORDER BY m.meal_id;

CREATE INDEX idx_meals_user_date ON meals (user_id, meal_date);

CREATE INDEX idx_weight_user_date ON weight_log (user_id, log_date);

SHOW INDEX FROM meals;

SHOW INDEX FROM foods;


EXPLAIN
SELECT * FROM meals
WHERE user_id = 1 AND meal_date = '2026-12-02';
