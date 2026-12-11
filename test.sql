-- =============================================================================
-- Database Systems Project - Phase 1 (Test Dataset, Constraint Tests & Queries)
-- Service: Divar (Classified Ads Platform)
-- Authors: Amirhossein Shoorizadeh & Hamed Mirdehghan
-- Instructor: Dr. Panahi | AUT Fall 1405
-- Target DBMS: PostgreSQL 15+
-- =============================================================================
-- Usage: Run AFTER schema.sql on an empty database:
--   psql -d divar_db -f schema.sql
--   psql -d divar_db -f test.sql
-- Note: Negative constraint tests are enclosed in DO $$ ... EXCEPTION ... $$
-- blocks so intentional errors are verified and logged without aborting execution.
-- =============================================================================

-- =============================================================================
-- PART 1: SEED SMALL SYNTHETIC TEST DATASET
-- =============================================================================

INSERT INTO app_user (user_id, phone, name, email, registered_at, status) VALUES
    (1, '09121112233', 'علی رضایی',        'ali.rezaei@example.com',    '2026-09-01 10:00:00+03:30', 'active'),
    (2, '09123334455', 'مریم کریمی',       'maryam.karimi@example.com', '2026-09-05 14:20:00+03:30', 'active'),
    (3, '09357778899', 'سارا محمدی',       NULL,                        '2026-09-10 09:15:00+03:30', 'active'),
    (4, '09120001122', 'مسکن آسمان',       'aseman.realty@example.com', '2026-08-20 11:00:00+03:30', 'active'),
    (5, '09129998877', 'فروشگاه موبایل پایتخت', 'paytakht.mob@example.com', '2026-08-25 16:40:00+03:30', 'active'),
    (6, '09101002001', 'امیرحسین شوری‌زاده', 'a.shoorizadeh@aut.ac.ir',  '2026-08-01 08:00:00+03:30', 'active'),
    (7, '09101002002', 'حامد میردهقان',    'h.mirdehghan@aut.ac.ir',    '2026-08-01 08:05:00+03:30', 'active');

INSERT INTO business_user (user_id, business_name, license_no, is_verified) VALUES
    (4, 'املاک آسمان سعادت‌آباد', 'REL-1405-8821', TRUE),
    (5, 'موبایل پایتخت ونک',      'MOB-1405-3349', TRUE);

INSERT INTO moderator (user_id, staff_code, level) VALUES
    (6, 'MOD-101', 4),
    (7, 'MOD-102', 3);

INSERT INTO province (province_id, name) VALUES
    (1, 'تهران'),
    (2, 'خراسان رضوی'),
    (3, 'اصفهان');

INSERT INTO city (city_id, province_id, name) VALUES
    (1, 1, 'تهران'),
    (2, 1, 'شهریار'),
    (3, 2, 'مشهد'),
    (4, 3, 'اصفهان');

-- Weak entity `neighborhood`: partial key `neighborhood_no` repeats across cities
INSERT INTO neighborhood (city_id, neighborhood_no, name) VALUES
    (1, 1, 'سعادت‌آباد'),
    (1, 2, 'پونک'),
    (1, 3, 'ونک'),
    (3, 1, 'وکیل‌آباد'),
    (3, 2, 'احمدآباد'),
    (4, 1, 'مرداویج');

-- Hierarchical category tree
INSERT INTO category (category_id, parent_category_id, name) VALUES
    (1, NULL, 'املاک'),
    (2, 1,    'فروش مسکونی'),
    (3, 2,    'آپارتمان'),
    (4, 1,    'اجاره مسکونی'),
    (5, NULL, 'وسایل نقلیه'),
    (6, 5,    'خودرو سواری'),
    (7, NULL, 'کالای دیجیتال'),
    (8, 7,    'موبایل و تبلت');

INSERT INTO attribute_def (attribute_id, category_id, name, data_type, is_filterable) VALUES
    (1, 3, 'متراژ (متر مربع)', 'int',     TRUE),
    (2, 3, 'تعداد اتاق',        'int',     TRUE),
    (3, 3, 'سال ساخت',          'int',     TRUE),
    (4, 3, 'آسانسور',           'boolean', TRUE),
    (5, 6, 'کارکرد (کیلومتر)',  'int',     TRUE),
    (6, 6, 'رنگ',               'enum',    TRUE),
    (7, 8, 'حافظه داخلی (GB)',  'int',     TRUE),
    (8, 8, 'وضعیت',             'enum',    TRUE);

INSERT INTO ad (
    ad_id, user_id, category_id, city_id, neighborhood_no,
    title, description, price, price_type, status,
    created_at, expires_at, last_ladder_at
) VALUES
    (1, 4, 3, 1, 1,
     'آپارتمان ۱۱۰ متری نوساز سعادت‌آباد',
     'دو خواب، نورگیر عالی، فول امکانات همراه با پارکینگ و انباری.',
     12500000000, 'fixed', 'active',
     '2026-12-01 10:00:00+03:30', '2027-01-01 10:00:00+03:30', '2026-12-10 18:00:00+03:30'),

    (2, 1, 3, 1, 2,
     'فروش واحد ۹۵ متری دو خواب پونک',
     'طبقه سوم، دسترسی عالی به بزرگراه اشرفی اصفهانی، سند تک‌برگ.',
     8700000000, 'negotiable', 'active',
     '2026-12-03 12:30:00+03:30', '2027-01-03 12:30:00+03:30', '2026-12-09 14:00:00+03:30'),

    (3, 4, 3, 1, 1,
     'واحد ۱۲۵ متری سه خواب علامه شمالی',
     'بازسازی کامل، لابی من، بالکن بزرگ و ویو باز.',
     14800000000, 'fixed', 'active',
     '2026-12-05 09:00:00+03:30', '2027-01-05 09:00:00+03:30', '2026-12-05 09:00:00+03:30'),

    (4, 2, 6, 3, 1,
     'پژو ۲۰۷ اتوماتیک مدل ۱۴۰۲ سفید',
     'بدون رنگ و خط و خش، سرویس‌ها در نمایندگی انجام شده است.',
     980000000, 'fixed', 'active',
     '2026-12-04 15:00:00+03:30', '2027-01-04 15:00:00+03:30', '2026-12-11 09:00:00+03:30'),

    (5, 5, 8, 1, 3,
     'آیفون ۱۵ پرو ۲۵۶ گیگ پارت نامبر ZAA',
     'پلمپ با گارانتی ۱۸ ماهه شرکتی و فاکتور رسمی فروشگاه.',
     68500000, 'fixed', 'active',
     '2026-12-06 11:20:00+03:30', '2027-01-06 11:20:00+03:30', '2026-12-11 11:30:00+03:30'),

    (6, 3, 8, 4, 1,
     'سامسونگ S24 Ultra در حد نو',
     'کارکرد ۲ ماه، بدون کوچک‌ترین خط و خش، معاوضه هم انجام می‌شود.',
     54000000, 'exchange', 'sold',
     '2026-11-20 17:00:00+03:30', '2026-12-20 17:00:00+03:30', '2026-11-20 17:00:00+03:30'),

    (7, 2, 3, 2, NULL,
     'آپارتمان ۸۰ متری فاز ۱ شهریار',
     'بدون نیاز به محله مشخص، بسیار تمیز و آماده سکونت.',
     3200000000, 'negotiable', 'active',
     '2026-12-07 13:00:00+03:30', '2027-01-07 13:00:00+03:30', '2026-12-07 13:00:00+03:30'),

    (8, 3, 8, 1, 2,
     'گوشی پرچمدار زیر قیمت فوری (مشکوک)',
     'قیمت غیرعادی جهت تست گزارش تخلف.',
     1000000, 'fixed', 'active',
     '2026-12-08 16:00:00+03:30', '2027-01-08 16:00:00+03:30', '2026-12-08 16:00:00+03:30');

INSERT INTO ad_attribute (ad_id, attribute_id, value) VALUES
    (1, 1, '110'), (1, 2, '2'), (1, 3, '1404'), (1, 4, 'true'),
    (2, 1, '95'),  (2, 2, '2'), (2, 3, '1398'), (2, 4, 'true'),
    (3, 1, '125'), (3, 2, '3'), (3, 3, '1400'), (3, 4, 'true'),
    (4, 5, '24000'), (4, 6, 'سفید'),
    (5, 7, '256'), (5, 8, 'نو'),
    (6, 7, '512'), (6, 8, 'در حد نو'),
    (7, 1, '80'),  (7, 2, '2'), (7, 3, '1396'), (7, 4, 'false');

INSERT INTO ad_image (ad_id, image_no, url, is_cover) VALUES
    (1, 1, 'https://cdn.divar.ir/ads/1/cover.jpg', TRUE),
    (1, 2, 'https://cdn.divar.ir/ads/1/kitchen.jpg', FALSE),
    (2, 1, 'https://cdn.divar.ir/ads/2/cover.jpg', TRUE),
    (4, 1, 'https://cdn.divar.ir/ads/4/car1.jpg', TRUE),
    (5, 1, 'https://cdn.divar.ir/ads/5/iphone.jpg', TRUE);

INSERT INTO service_plan (plan_id, name, type, price, duration_days) VALUES
    (1, 'نردبان فوری',        'ladder',   95000,  0),
    (2, 'برچسب فوری ۷ روزه',  'urgent',   140000, 7),
    (3, 'بسته نردبان و فوری', 'bundle',   210000, 7);

INSERT INTO ad_promotion (
    promotion_id, ad_id, plan_id, amount_paid, payment_status,
    gateway_ref, paid_at, starts_at, ends_at
) VALUES
    (1, 1, 1, 95000,  'paid',   'SHAPARAK-990011', '2026-12-10 18:00:00+03:30', '2026-12-10 18:00:00+03:30', '2026-12-10 18:00:00+03:30'),
    (2, 4, 3, 210000, 'paid',   'SHAPARAK-990012', '2026-12-11 09:00:00+03:30', '2026-12-11 09:00:00+03:30', '2026-12-18 09:00:00+03:30'),
    (3, 5, 2, 140000, 'paid',   'SHAPARAK-990013', '2026-12-11 11:30:00+03:30', '2026-12-11 11:30:00+03:30', '2026-12-18 11:30:00+03:30'),
    (4, 2, 1, 95000,  'failed', 'SHAPARAK-990014', NULL, NULL, NULL);

INSERT INTO bookmark (user_id, ad_id, bookmarked_at, note) VALUES
    (1, 1, '2026-12-10 20:00:00+03:30', 'بازدید جمعه ساعت ۱۱'),
    (1, 4, '2026-12-11 10:15:00+03:30', 'استعلام قیمت بازار'),
    (2, 1, '2026-12-10 21:00:00+03:30', 'گزینه اول منطقه ۲'),
    (3, 1, '2026-12-11 08:30:00+03:30', NULL),
    (3, 5, '2026-12-11 12:00:00+03:30', 'تماس با فروشگاه');

INSERT INTO conversation (conversation_id, ad_id, starter_user_id, started_at) VALUES
    (1, 1, 1, '2026-12-10 20:10:00+03:30'),
    (2, 2, 3, '2026-12-09 18:00:00+03:30'),
    (3, 5, 1, '2026-12-11 12:10:00+03:30');

INSERT INTO message (conversation_id, message_no, sender_id, body, sent_at, read_at) VALUES
    (1, 1, 1, 'سلام، امکان بازدید فردا عصر هست؟', '2026-12-10 20:10:00+03:30', '2026-12-10 20:15:00+03:30'),
    (1, 2, 4, 'سلام، بله ساعت ۱۷ در خدمتیم.',      '2026-12-10 20:16:00+03:30', NULL),
    (1, 3, 4, 'لوکیشن دقیق را در چت ارسال می‌کنم.', '2026-12-10 20:17:00+03:30', NULL),
    (2, 1, 3, 'سلام، قیمت آخر واحد پونک چند است؟',  '2026-12-09 18:00:00+03:30', '2026-12-09 18:10:00+03:30'),
    (2, 2, 1, 'پای معامله تخفیف جزئی دارد.',       '2026-12-09 18:12:00+03:30', NULL),
    (3, 1, 1, 'سلام، رنگ مشکی موجود دارید؟',         '2026-12-11 12:10:00+03:30', NULL);

INSERT INTO report (user_id, ad_id, reason, description, reported_at) VALUES
    (1, 8, 'wrong_price', 'قیمت درج شده بسیار غیرواقعی است.', '2026-12-09 10:00:00+03:30'),
    (2, 8, 'fraud',       'درخواست بیعانه پیش از ارسال کالا.',  '2026-12-09 11:30:00+03:30'),
    (2, 5, 'spam',        'آگهی تکراری به نظر می‌رسد.',         '2026-12-11 12:00:00+03:30');

INSERT INTO report_review (
    review_id, reported_user_id, ad_id, moderator_id, decision, moderator_note, reviewed_at
) VALUES
    (1, 2, 5, 6, 'approved_ad', 'مدارک فروشگاه بررسی و اصالت آگهی تأیید شد.', '2026-12-11 12:30:00+03:30');

-- Sync identity sequences after explicit primary key seeding
SELECT setval(pg_get_serial_sequence('app_user', 'user_id'), COALESCE((SELECT MAX(user_id) FROM app_user), 1));
SELECT setval(pg_get_serial_sequence('province', 'province_id'), COALESCE((SELECT MAX(province_id) FROM province), 1));
SELECT setval(pg_get_serial_sequence('city', 'city_id'), COALESCE((SELECT MAX(city_id) FROM city), 1));
SELECT setval(pg_get_serial_sequence('category', 'category_id'), COALESCE((SELECT MAX(category_id) FROM category), 1));
SELECT setval(pg_get_serial_sequence('attribute_def', 'attribute_id'), COALESCE((SELECT MAX(attribute_id) FROM attribute_def), 1));
SELECT setval(pg_get_serial_sequence('ad', 'ad_id'), COALESCE((SELECT MAX(ad_id) FROM ad), 1));
SELECT setval(pg_get_serial_sequence('service_plan', 'plan_id'), COALESCE((SELECT MAX(plan_id) FROM service_plan), 1));
SELECT setval(pg_get_serial_sequence('ad_promotion', 'promotion_id'), COALESCE((SELECT MAX(promotion_id) FROM ad_promotion), 1));
SELECT setval(pg_get_serial_sequence('conversation', 'conversation_id'), COALESCE((SELECT MAX(conversation_id) FROM conversation), 1));
SELECT setval(pg_get_serial_sequence('report_review', 'review_id'), COALESCE((SELECT MAX(review_id) FROM report_review), 1));


-- =============================================================================
-- PART 2: CONSTRAINT VALIDATION (POSITIVE ACCEPTANCE & NEGATIVE REJECTION TESTS)
-- =============================================================================

-- [POSITIVE TEST] Valid free ad without neighborhood_no is accepted cleanly:
INSERT INTO ad (user_id, category_id, city_id, neighborhood_no, title, description, price, price_type, status, expires_at)
VALUES (1, 8, 2, NULL, 'قاب گوشی رایگان شهریار', 'در حد نو و قابل استفاده', NULL, 'free', 'active', NOW() + INTERVAL '15 days');

-- [NEGATIVE TESTS] Each block intentionally violates a specific integrity constraint
-- and catches the expected PostgreSQL error so remaining tests continue uninterrupted.

-- Test N1 (Domain / CHECK): Negative ad price must be rejected (ck_ad_price_nonneg)
DO $$
BEGIN
    INSERT INTO ad (user_id, category_id, city_id, title, description, price, price_type, expires_at)
    VALUES (1, 3, 1, 'آگهی با قیمت منفی', 'تست قیمت نامعتبر', -500000, 'negotiable', NOW() + INTERVAL '10 days');
    RAISE EXCEPTION 'TEST_N1_FAILED: Negative price was unexpectedly accepted!';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE '[PASS N1] Negative price rejected as expected: %', SQLERRM;
END $$;

-- Test N2 (Domain / CHECK): Fixed-price ad with NULL price must be rejected (ck_ad_price_consistency)
DO $$
BEGIN
    INSERT INTO ad (user_id, category_id, city_id, title, description, price, price_type, expires_at)
    VALUES (1, 3, 1, 'آگهی مقطوع بدون مبلغ', 'تست ناسازگاری نوع قیمت', NULL, 'fixed', NOW() + INTERVAL '10 days');
    RAISE EXCEPTION 'TEST_N2_FAILED: Fixed price with NULL amount was accepted!';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE '[PASS N2] Fixed price with NULL amount rejected: %', SQLERRM;
END $$;

-- Test N3 (Referential Integrity - Composite FK): Ad in Mashhad (city_id=3) referencing
-- neighborhood_no=3 (which only exists in Tehran city_id=1) must be rejected (fk_ad_neighborhood)
DO $$
BEGIN
    INSERT INTO ad (user_id, category_id, city_id, neighborhood_no, title, description, price, price_type, expires_at)
    VALUES (2, 3, 3, 3, 'تست محله نامتطابق با شهر', 'محله متعلق به شهر دیگر است', 5000000000, 'fixed', NOW() + INTERVAL '10 days');
    RAISE EXCEPTION 'TEST_N3_FAILED: Mismatched (city_id, neighborhood_no) was accepted!';
EXCEPTION WHEN foreign_key_violation THEN
    RAISE NOTICE '[PASS N3] Mismatched city/neighborhood composite FK rejected: %', SQLERRM;
END $$;

-- Test N4 (Unique Partial Index): Ad cannot have two cover images (uq_ad_single_cover)
DO $$
BEGIN
    INSERT INTO ad_image (ad_id, image_no, url, is_cover)
    VALUES (1, 3, 'https://cdn.divar.ir/ads/1/second_cover.jpg', TRUE);
    RAISE EXCEPTION 'TEST_N4_FAILED: Second cover image for the same ad was accepted!';
EXCEPTION WHEN unique_violation THEN
    RAISE NOTICE '[PASS N4] Multiple cover images for one ad rejected: %', SQLERRM;
END $$;

-- Test N5 (Candidate Key & Format CHECK): Duplicate phone or invalid phone format rejected
DO $$
BEGIN
    INSERT INTO app_user (phone, name) VALUES ('09121112233', 'کاربر تکراری');
    RAISE EXCEPTION 'TEST_N5a_FAILED: Duplicate phone number was accepted!';
EXCEPTION WHEN unique_violation THEN
    RAISE NOTICE '[PASS N5a] Duplicate phone candidate key rejected: %', SQLERRM;
END $$;

DO $$
BEGIN
    INSERT INTO app_user (phone, name) VALUES ('12345', 'شماره نامعتبر');
    RAISE EXCEPTION 'TEST_N5b_FAILED: Invalid phone format was accepted!';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE '[PASS N5b] Invalid Iranian phone format rejected: %', SQLERRM;
END $$;

-- Test N6 (Weak Entity / Temporal CHECK): Message read_at earlier than sent_at must fail
DO $$
BEGIN
    INSERT INTO message (conversation_id, message_no, sender_id, body, sent_at, read_at)
    VALUES (1, 99, 1, 'پیام با زمان خواندن نامعتبر', '2026-12-11 12:00:00+03:30', '2026-12-11 11:00:00+03:30');
    RAISE EXCEPTION 'TEST_N6_FAILED: read_at < sent_at was accepted!';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE '[PASS N6] read_at earlier than sent_at rejected: %', SQLERRM;
END $$;

-- Test N7 (Referential Integrity on Aggregation): Review for non-existent report rejected
DO $$
BEGIN
    INSERT INTO report_review (reported_user_id, ad_id, moderator_id, decision)
    VALUES (1, 9999, 6, 'dismissed');
    RAISE EXCEPTION 'TEST_N7_FAILED: Review for non-existent report was accepted!';
EXCEPTION WHEN foreign_key_violation THEN
    RAISE NOTICE '[PASS N7] Review referencing non-existent report rejected: %', SQLERRM;
END $$;

-- Test N8 (Business Rule CHECK on Payment): Paid promotion without gateway_ref rejected
DO $$
BEGIN
    INSERT INTO ad_promotion (ad_id, plan_id, amount_paid, payment_status, gateway_ref, paid_at, starts_at)
    VALUES (1, 1, 95000, 'paid', NULL, NOW(), NOW());
    RAISE EXCEPTION 'TEST_N8_FAILED: Paid promotion without gateway_ref was accepted!';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE '[PASS N8] Paid promotion without gateway_ref rejected: %', SQLERRM;
END $$;


-- =============================================================================
-- PART 3: REPRESENTATIVE VALIDATION QUERIES FOR ALL SELECTED CAPABILITIES
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Query 1 (Capability 1: Ad Publishing & Full Ad Detail View)
-- Goal: Retrieve all active ads with seller profile (including verified shop badge),
--       category, city/province/neighborhood, cover image URL, and aggregated EAV
--       attributes, sorted by latest ladder timestamp.
-- -----------------------------------------------------------------------------
SELECT
    a.ad_id,
    a.title,
    a.price,
    a.price_type,
    c.name                                         AS category_name,
    p.name                                         AS province_name,
    ci.name                                        AS city_name,
    COALESCE(n.name, 'کل شهر')                      AS neighborhood_name,
    u.name                                         AS seller_name,
    COALESCE(bu.business_name, 'فروشنده شخصی')      AS account_type,
    COALESCE(bu.is_verified, FALSE)                AS is_verified_business,
    img.url                                        AS cover_image_url,
    COALESCE(
        STRING_AGG(ad_def.name || ': ' || aa.value, ' | ' ORDER BY ad_def.attribute_id),
        'بدون ویژگی'
    )                                              AS attributes_summary,
    a.last_ladder_at
FROM ad a
JOIN app_user u              ON u.user_id = a.user_id
LEFT JOIN business_user bu   ON bu.user_id = u.user_id
JOIN category c              ON c.category_id = a.category_id
JOIN city ci                 ON ci.city_id = a.city_id
JOIN province p              ON p.province_id = ci.province_id
LEFT JOIN neighborhood n     ON n.city_id = a.city_id AND n.neighborhood_no = a.neighborhood_no
LEFT JOIN ad_image img       ON img.ad_id = a.ad_id AND img.is_cover = TRUE
LEFT JOIN ad_attribute aa    ON aa.ad_id = a.ad_id
LEFT JOIN attribute_def ad_def ON ad_def.attribute_id = aa.attribute_id
WHERE a.status = 'active'
GROUP BY
    a.ad_id, a.title, a.price, a.price_type, c.name,
    p.name, ci.name, n.name, u.name, bu.business_name, bu.is_verified,
    img.url, a.last_ladder_at
ORDER BY a.last_ladder_at DESC;

-- -----------------------------------------------------------------------------
-- Query 2A (Capability 2: Dynamic Recursive Category & EAV Attribute Search)
-- Goal: Search active ads in Tehran inside the 'املاک' category tree (recursive CTE)
--       matching dynamic filterable attributes (Area >= 90 sqm AND Rooms = 2) and
--       price between 5B and 15B Toman, ordered by ladder recency.
-- -----------------------------------------------------------------------------
WITH RECURSIVE cat_tree AS (
    SELECT category_id, name
    FROM category
    WHERE name = 'املاک'
    UNION ALL
    SELECT c.category_id, c.name
    FROM category c
    JOIN cat_tree ct ON c.parent_category_id = ct.category_id
)
SELECT
    a.ad_id,
    a.title,
    a.price,
    n.name AS neighborhood_name,
    MAX(CASE WHEN df.name = 'متراژ (متر مربع)' THEN aa.value::INT END) AS area_sqm,
    MAX(CASE WHEN df.name = 'تعداد اتاق' THEN aa.value::INT END)        AS rooms,
    a.last_ladder_at
FROM ad a
JOIN cat_tree ct       ON ct.category_id = a.category_id
JOIN city ci           ON ci.city_id = a.city_id
LEFT JOIN neighborhood n ON n.city_id = a.city_id AND n.neighborhood_no = a.neighborhood_no
JOIN ad_attribute aa   ON aa.ad_id = a.ad_id
JOIN attribute_def df  ON df.attribute_id = aa.attribute_id AND df.is_filterable = TRUE
WHERE a.status = 'active'
  AND ci.name = 'تهران'
  AND a.price BETWEEN 5000000000 AND 15000000000
GROUP BY a.ad_id, a.title, a.price, n.name, a.last_ladder_at
HAVING MAX(CASE WHEN df.name = 'متراژ (متر مربع)' THEN aa.value::INT END) >= 90
   AND MAX(CASE WHEN df.name = 'تعداد اتاق' THEN aa.value::INT END) = 2
ORDER BY a.last_ladder_at DESC;

-- -----------------------------------------------------------------------------
-- Query 2B (Capability 2 Analytics: Neighborhood Supply & Price Statistics)
-- Goal: Aggregate active fixed/negotiable ads in Tehran by neighborhood with
--       listing count, average, minimum, and maximum price.
-- -----------------------------------------------------------------------------
SELECT
    n.name                           AS neighborhood_name,
    COUNT(a.ad_id)                   AS active_ads_count,
    ROUND(AVG(a.price))::BIGINT      AS avg_price,
    MIN(a.price)                     AS min_price,
    MAX(a.price)                     AS max_price
FROM ad a
JOIN city ci        ON ci.city_id = a.city_id
JOIN neighborhood n ON n.city_id = a.city_id AND n.neighborhood_no = a.neighborhood_no
WHERE ci.name = 'تهران'
  AND a.status = 'active'
  AND a.price IS NOT NULL
GROUP BY n.neighborhood_no, n.name
HAVING COUNT(a.ad_id) >= 1
ORDER BY active_ads_count DESC, avg_price DESC;

-- -----------------------------------------------------------------------------
-- Query 3 (Capability 3: User Bookmarks Feed & Ad Popularity Ranking)
-- Goal: Retrieve bookmarked ads for user_id=1 along with current status, note,
--       and total platform-wide bookmark count per ad for popularity ranking.
-- -----------------------------------------------------------------------------
SELECT
    b.user_id,
    a.ad_id,
    a.title,
    a.price,
    a.status                             AS current_ad_status,
    c.name                               AS category_name,
    ci.name                              AS city_name,
    b.note                               AS personal_note,
    b.bookmarked_at,
    (SELECT COUNT(*) FROM bookmark b2 WHERE b2.ad_id = a.ad_id) AS total_bookmarks_on_ad
FROM bookmark b
JOIN ad a        ON a.ad_id = b.ad_id
JOIN category c  ON c.category_id = a.category_id
JOIN city ci     ON ci.city_id = a.city_id
WHERE b.user_id = 1
ORDER BY b.bookmarked_at DESC;

-- -----------------------------------------------------------------------------
-- Query 4 (Capability 4: Buyer-Seller Chat Inbox & Unread Message Counter)
-- Goal: List all conversations where user_id=1 participates (as buyer OR seller),
--       showing counterparty name, unread messages count, and latest message preview.
-- -----------------------------------------------------------------------------
WITH conv_stats AS (
    SELECT
        conv.conversation_id,
        conv.ad_id,
        a.title                                                                 AS ad_title,
        CASE
            WHEN conv.starter_user_id = 1 THEN seller.name
            ELSE starter.name
        END                                                                     AS counterparty_name,
        CASE
            WHEN conv.starter_user_id = 1 THEN 'خریدار'
            ELSE 'فروشنده'
        END                                                                     AS my_role,
        COUNT(m.message_no)                                                     AS total_messages,
        COUNT(m.message_no) FILTER (WHERE m.sender_id <> 1 AND m.read_at IS NULL) AS unread_count,
        MAX(m.message_no)                                                       AS last_msg_no,
        MAX(m.sent_at)                                                          AS last_message_at
    FROM conversation conv
    JOIN ad a             ON a.ad_id = conv.ad_id
    JOIN app_user starter ON starter.user_id = conv.starter_user_id
    JOIN app_user seller  ON seller.user_id = a.user_id
    LEFT JOIN message m   ON m.conversation_id = conv.conversation_id
    WHERE conv.starter_user_id = 1 OR a.user_id = 1
    GROUP BY conv.conversation_id, conv.ad_id, a.title, conv.starter_user_id, seller.name, starter.name
)
SELECT
    cs.conversation_id,
    cs.ad_title,
    cs.my_role,
    cs.counterparty_name,
    cs.total_messages,
    cs.unread_count,
    last_m.body AS last_message_preview,
    cs.last_message_at
FROM conv_stats cs
LEFT JOIN message last_m
       ON last_m.conversation_id = cs.conversation_id
      AND last_m.message_no = cs.last_msg_no
ORDER BY cs.last_message_at DESC NULLS LAST;

-- -----------------------------------------------------------------------------
-- Query 5 (Capability 5: Ad Promotion & Service Plan Revenue Report)
-- Goal: Summarize paid vs failed promotion orders, total revenue, and average
--       paid price across each service plan.
-- -----------------------------------------------------------------------------
SELECT
    sp.plan_id,
    sp.name                                                                 AS plan_name,
    sp.type                                                                 AS plan_type,
    sp.price                                                                AS catalog_price,
    COUNT(ap.promotion_id)                                                  AS total_attempts,
    COUNT(ap.promotion_id) FILTER (WHERE ap.payment_status = 'paid')        AS paid_orders,
    COALESCE(SUM(ap.amount_paid) FILTER (WHERE ap.payment_status = 'paid'), 0) AS total_revenue,
    COALESCE(ROUND(AVG(ap.amount_paid) FILTER (WHERE ap.payment_status = 'paid'))::BIGINT, 0) AS avg_paid_amount
FROM service_plan sp
LEFT JOIN ad_promotion ap ON ap.plan_id = sp.plan_id
GROUP BY sp.plan_id, sp.name, sp.type, sp.price
ORDER BY total_revenue DESC, paid_orders DESC;

-- -----------------------------------------------------------------------------
-- Query 6 (Capability 6: Abuse Reporting & Moderation Queue / Workload)
-- Goal: Prioritize reported ads by number of unreviewed reports, showing reasons
--       aggregated, review status, and assigned moderator decision if reviewed.
-- -----------------------------------------------------------------------------
SELECT
    a.ad_id,
    a.title                                                             AS ad_title,
    seller.name                                                         AS ad_owner,
    COUNT(r.user_id)                                                    AS total_reports,
    COUNT(r.user_id) FILTER (WHERE rr.review_id IS NULL)                AS pending_reviews,
    STRING_AGG(DISTINCT r.reason, ', ' ORDER BY r.reason)               AS reported_reasons,
    MAX(r.reported_at)                                                  AS latest_report_at,
    COALESCE(MAX(rr.decision), 'pending_review')                        AS latest_decision,
    MAX(mod_u.name)                                                     AS reviewed_by_moderator
FROM report r
JOIN ad a                  ON a.ad_id = r.ad_id
JOIN app_user seller       ON seller.user_id = a.user_id
LEFT JOIN report_review rr ON rr.reported_user_id = r.user_id AND rr.ad_id = r.ad_id
LEFT JOIN app_user mod_u   ON mod_u.user_id = rr.moderator_id
GROUP BY a.ad_id, a.title, seller.name
ORDER BY pending_reviews DESC, total_reports DESC, latest_report_at DESC;
