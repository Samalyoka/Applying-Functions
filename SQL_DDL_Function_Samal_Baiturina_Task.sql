/* Task: Applying Functions
   Author: Samal Baiturina
*/

-- 1. View for sales revenue by category for the current quarter
CREATE OR REPLACE VIEW sales_revenue_by_category_qtr AS
SELECT 
    c.name AS category_name,
    SUM(p.amount) AS total_revenue
FROM category c
JOIN film_category fc ON c.category_id = fc.category_id
JOIN inventory i ON fc.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
JOIN payment p ON r.rental_id = p.rental_id
WHERE 
    EXTRACT(QUARTER FROM p.payment_date) = EXTRACT(QUARTER FROM CURRENT_DATE)
    AND EXTRACT(YEAR FROM p.payment_date) = EXTRACT(YEAR FROM CURRENT_DATE)
GROUP BY c.name
HAVING SUM(p.amount) > 0;

-- 2. Query language function for revenue by specific quarter
CREATE OR REPLACE FUNCTION get_sales_revenue_by_category_qtr(quarter_val INT)
RETURNS TABLE (category_name TEXT, total_revenue NUMERIC) AS $$
    SELECT 
        c.name AS category_name,
        SUM(p.amount) AS total_revenue
    FROM category c
    JOIN film_category fc ON c.category_id = fc.category_id
    JOIN inventory i ON fc.film_id = i.film_id
    JOIN rental r ON i.inventory_id = r.inventory_id
    JOIN payment p ON r.rental_id = p.rental_id
    WHERE EXTRACT(QUARTER FROM p.payment_date) = quarter_val
    GROUP BY c.name
    HAVING SUM(p.amount) > 0;
$$ LANGUAGE sql;

-- 3. Procedure language function to insert a new movie
-- Ensure Klingon exists first
INSERT INTO language (name)
SELECT 'Klingon'
WHERE NOT EXISTS (SELECT 1 FROM language WHERE name = 'Klingon');

CREATE OR REPLACE FUNCTION new_movie(movie_title TEXT)
RETURNS VOID AS $$
DECLARE
    lang_id INT;
    new_id INT;
BEGIN
    SELECT language_id INTO lang_id FROM language WHERE name = 'Klingon';
    SELECT COALESCE(MAX(film_id), 0) + 1 INTO new_id FROM film;

    INSERT INTO film (film_id, title, language_id, rental_rate, rental_duration, replacement_cost, release_year)
    VALUES (new_id, movie_title, lang_id, 4.99, 3, 19.99, EXTRACT(YEAR FROM CURRENT_DATE));
END;
$$ LANGUAGE plpgsql;