-- =============================================================
-- sports club database — seed.sql
-- Тестовые данные: 10 участников, 4 тренера, 5 занятий,
-- 10 абонементов, 9 оплат, 10 посещений = 48 строк
-- Даты считаются относительно сегодняшнего дня (date('now')),
-- поэтому данные всегда «свежие» и запросы работают в любой день.
-- =============================================================

PRAGMA foreign_keys = ON;

-- ------------------------- members ---------------------------
INSERT INTO members (first_name, last_name, email, phone, birth_date, gender, join_date) VALUES
 ('Алексей',   'Смирнов',  'alex.smirnov@mail.ru',     '+7 916 111-22-33', '1995-03-12', 'M', date('now','-400 days')),
 ('Мария',     'Иванова',  'maria.ivanova@gmail.com',  '+7 903 444-55-66', '1998-07-25', 'F', date('now','-320 days')),
 ('Дмитрий',   'Соколов',  'd.sokolov@yandex.ru',      '+7 921 777-88-99', '1990-11-02', 'M', date('now','-260 days')),
 ('Елена',     'Козлова',  'elena.kozlova@mail.ru',    '+7 916 250-10-15', '2001-05-19', 'F', date('now','-210 days')),
 ('Павел',     'Морозов',  'pavel.morozov@outlook.com','+7 985 320-40-60', '1987-09-30', 'M', date('now','-180 days')),
 ('Анна',      'Волкова',  'anna.volkova@gmail.com',   '+7 926 111-90-90', '1994-12-08', 'F', date('now','-150 days')),
 ('Сергей',    'Лебедев',  's.lebedev@mail.ru',        '+7 917 515-25-35', '1999-02-14', 'M', date('now','-120 days')),
 ('Ольга',     'Новикова', 'olga.novikova@yandex.ru',  '+7 909 606-07-08', '1996-06-21', 'F', date('now','-90 days')),
 ('Никита',    'Попов',    'nikita.popov@gmail.com',   '+7 968 808-09-10', '2003-04-03', 'M', date('now','-30 days')),
 ('Кристина',  'Егорова',  'k.egorova@mail.ru',        '+7 999 100-20-30', '2011-10-05', 'F', date('now','-60 days'));

-- ------------------------- trainers --------------------------
INSERT INTO trainers (first_name, last_name, email, phone, specialization, hire_date) VALUES
 ('Игорь',    'Петров',   'igor.petrov@fitclub.ru',    '+7 916 000-11-22', 'силовая подготовка', date('now','-900 days')),
 ('Светлана', 'Смирнова', 's.smirnova@fitclub.ru',     '+7 903 000-33-44', 'йога и растяжка',    date('now','-750 days')),
 ('Андрей',   'Волков',   'a.volkov@fitclub.ru',       '+7 921 000-55-66', 'бокс',               date('now','-500 days')),
 ('Наталья',  'Кузнецова','n.kuznetsova@fitclub.ru',   '+7 985 000-77-88', 'кардио и танцы',     date('now','-300 days'));

-- ------------------------- classes ---------------------------
-- weekday: 1 = Пн, 2 = Вт, 3 = Ср, 5 = Пт
-- Конфликт в расписании: «Силовая тренировка» Пн 18:00–19:00 и
-- «Кардио-интервалы» Пн 18:30–19:15 пересекаются по времени.
INSERT INTO classes (name, trainer_id, room, weekday, start_time, duration_min, capacity) VALUES
 ('Силовая тренировка',   1, 'Зал A', 1, '18:00', 60, 12),
 ('Йога',                 2, 'Зал B', 3, '19:30', 75, 15),
 ('Бокс для начинающих',  3, 'Ринг',  2, '20:00', 60, 10),
 ('Кардио-интервалы',     4, 'Зал B', 1, '18:30', 45, 20),
 ('Растяжка',             2, 'Зал A', 5, '18:30', 45, 18);

-- ---------------------- memberships --------------------------
INSERT INTO memberships (member_id, plan_name, start_date, end_date, price) VALUES
 (1,  'yearly',    date('now','-400 days'), date('now','-35 days'),  22000),  -- просрочен
 (2,  'quarterly', date('now','-60 days'),  date('now','+30 days'),   6500),  -- активен
 (3,  'monthly',   date('now','-10 days'),  date('now','+20 days'),   2500),  -- активен
 (4,  'yearly',    date('now','-200 days'), date('now','+165 days'), 22000),  -- активен
 (5,  'quarterly', date('now','-100 days'), date('now','-10 days'),   6500),  -- просрочен
 (6,  'monthly',   date('now','-3 days'),   date('now','+27 days'),   2500),  -- активен
 (7,  'single',    date('now','-5 days'),   date('now','-5 days'),     500),  -- разовое занятие
 (8,  'quarterly', date('now','-25 days'),  date('now','+65 days'),   6500),  -- активен
 (9,  'yearly',    date('now','-1 day'),    date('now','+364 days'), 22000),  -- активен
 (10, 'monthly',   date('now','-45 days'),  date('now','-15 days'),   2500);  -- просрочен

-- ----------------------- payments ----------------------------
INSERT INTO payments (member_id, membership_id, amount, pay_method, paid_at) VALUES
 (1,  1, 22000, 'transfer', date('now','-400 days')),
 (2,  2,  6500, 'card',     date('now','-60 days')),
 (3,  3,  2500, 'cash',     date('now','-10 days')),
 (4,  4, 22000, 'transfer', date('now','-200 days')),
 (5,  5,  6500, 'card',     date('now','-100 days')),
 (6,  6,  2500, 'card',     date('now','-3 days')),
 (7,  7,   500, 'cash',     date('now','-5 days')),
 (8,  8,  6500, 'transfer', date('now','-25 days')),
 (9,  9, 22000, 'card',     date('now','-1 day')),
 (10, 10, 2500, 'cash',     date('now','-45 days'));

-- ------------------------ visits -----------------------------
-- Даты привязаны к дню недели соответствующего занятия
-- (самое близкое прошлое/наступившее выполнение этого дня недели).
INSERT INTO visits (member_id, class_id, visit_date, status) VALUES
 (3, 1, date('now','weekday 1','-7 days'),  'attended'),  -- конфликт: записан и в №1, и в №4
 (3, 4, date('now','weekday 1','-7 days'),  'booked'),    -- тот же понедельник, 18:30–19:15
 (2, 2, date('now','weekday 3','-7 days'),  'attended'),
 (4, 1, date('now','weekday 1','-14 days'), 'attended'),
 (6, 3, date('now','weekday 2','-7 days'),  'attended'),
 (8, 5, date('now','weekday 5','-7 days'),  'attended'),
 (9, 4, date('now','weekday 1','-7 days'),  'booked'),
 (1, 1, date('now','weekday 1','-49 days'), 'attended'),  -- давно не был в клубе
 (5, 3, date('now','weekday 2','-35 days'), 'attended'),  -- давно не был в клубе
 (7, 2, date('now','weekday 3','-14 days'), 'attended');
