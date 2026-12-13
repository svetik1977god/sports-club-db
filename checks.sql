-- =============================================================
-- sports club database — checks.sql
-- Проверочные запросы (10 штук). Каждый запускается отдельно.
-- =============================================================

-- -------------------------------------------------------------
-- 1. Кто сейчас имеет активный абонемент
-- -------------------------------------------------------------
SELECT m.member_id,
       m.first_name || ' ' || m.last_name      AS member,
       ms.plan_name,
       ms.start_date,
       ms.end_date,
       ms.price
FROM memberships ms
JOIN members m ON m.member_id = ms.member_id
WHERE date('now') BETWEEN ms.start_date AND ms.end_date
ORDER BY ms.end_date;

-- -------------------------------------------------------------
-- 2. Сколько людей записано на занятия по датам
-- -------------------------------------------------------------
SELECT v.visit_date,
       c.name                          AS class_name,
       c.start_time,
       t.last_name                     AS trainer,
       COUNT(*)                        AS people_booked
FROM visits v
JOIN classes  c ON c.class_id  = v.class_id
JOIN trainers t ON t.trainer_id = c.trainer_id
GROUP BY v.visit_date, c.class_id
ORDER BY v.visit_date, c.start_time;

-- -------------------------------------------------------------
-- 3. Список тренеров и какие у них классы
-- -------------------------------------------------------------
SELECT t.last_name || ' ' || t.first_name   AS trainer,
       t.specialization,
       COALESCE(c.name, '— нет занятий —')   AS class_name,
       COALESCE(c.room, '')                  AS room,
       CASE c.weekday WHEN 1 THEN 'Пн' WHEN 2 THEN 'Вт' WHEN 3 THEN 'Ср'
                      WHEN 4 THEN 'Чт' WHEN 5 THEN 'Пт' WHEN 6 THEN 'Сб'
                      ELSE 'Вс' END          AS weekday,
       c.start_time
FROM trainers t
LEFT JOIN classes c ON c.trainer_id = t.trainer_id
ORDER BY t.last_name, c.weekday, c.start_time;

-- -------------------------------------------------------------
-- 4. Участники, которые давно не посещали клуб (больше 30 дней
--    или вообще не были ни разу)
-- -------------------------------------------------------------
SELECT m.member_id,
       m.first_name || ' ' || m.last_name AS member,
       MAX(v.visit_date)                   AS last_visit,
       CASE WHEN MAX(v.visit_date) IS NULL THEN 'никогда не был'
            ELSE CAST(julianday('now') - julianday(MAX(v.visit_date)) AS INTEGER)
                 || ' дн. назад' END       AS ago
FROM members m
LEFT JOIN visits v ON v.member_id = m.member_id
                     AND v.status <> 'cancelled'
GROUP BY m.member_id
HAVING MAX(v.visit_date) IS NULL
    OR MAX(v.visit_date) < date('now', '-30 days')
ORDER BY last_visit NULLS FIRST;

-- -------------------------------------------------------------
-- 5. Топ-3 самых популярных занятий (по числу посещений)
-- -------------------------------------------------------------
SELECT c.name                AS class_name,
       t.last_name           AS trainer,
       COUNT(v.visit_id)     AS visits_count
FROM classes c
JOIN trainers t ON t.trainer_id = c.trainer_id
LEFT JOIN visits v ON v.class_id = c.class_id AND v.status = 'attended'
GROUP BY c.class_id
ORDER BY visits_count DESC
LIMIT 3;

-- -------------------------------------------------------------
-- 6. Сколько клуб заработал по видам абонементов
-- -------------------------------------------------------------
SELECT ms.plan_name,
       COUNT(p.payment_id)      AS payments_count,
       SUM(p.amount)            AS total_income,
       ROUND(AVG(p.amount), 2)  AS avg_payment
FROM memberships ms
LEFT JOIN payments p ON p.membership_id = ms.membership_id
GROUP BY ms.plan_name
ORDER BY total_income DESC;

-- -------------------------------------------------------------
-- 7. Конфликты в расписании: у одного человека пересекаются
--    занятия в один и тот же день
-- -------------------------------------------------------------
SELECT m.first_name || ' ' || m.last_name AS member,
       v1.visit_date,
       c1.name           AS class_1,
       c1.start_time     AS start_1,
       time(c1.start_time, '+' || c1.duration_min || ' minutes') AS end_1,
       c2.name           AS class_2,
       c2.start_time     AS start_2,
       time(c2.start_time, '+' || c2.duration_min || ' minutes') AS end_2
FROM visits v1
JOIN visits v2 ON v2.member_id = v1.member_id
               AND v2.visit_date = v1.visit_date
               AND v2.class_id > v1.class_id
JOIN classes  c1 ON c1.class_id = v1.class_id
JOIN classes  c2 ON c2.class_id = v2.class_id
JOIN members  m  ON m.member_id = v1.member_id
WHERE time(c1.start_time, '+' || c1.duration_min || ' minutes') > c2.start_time
  AND time(c2.start_time, '+' || c2.duration_min || ' minutes') > c1.start_time
ORDER BY v1.visit_date, member;

-- -------------------------------------------------------------
-- 8. Загрузка групп: сколько людей записано и сколько мест осталось
-- -------------------------------------------------------------
SELECT c.name                       AS class_name,
       t.last_name                  AS trainer,
       c.capacity,
       COUNT(v.visit_id)            AS booked,
       c.capacity - COUNT(v.visit_id) AS free_seats
FROM classes c
JOIN trainers t ON t.trainer_id = c.trainer_id
LEFT JOIN visits v ON v.class_id = c.class_id AND v.status <> 'cancelled'
GROUP BY c.class_id
ORDER BY free_seats;

-- -------------------------------------------------------------
-- 9. Участники БЕЗ активного абонемента (им нужно продлить)
-- -------------------------------------------------------------
SELECT m.member_id,
       m.first_name || ' ' || m.last_name AS member,
       m.email,
       COALESCE(MAX(ms.end_date), 'абонемента не было') AS last_membership_end
FROM members m
LEFT JOIN memberships ms ON ms.member_id = m.member_id
LEFT JOIN memberships act ON act.member_id = m.member_id
                         AND date('now') BETWEEN act.start_date AND act.end_date
GROUP BY m.member_id
HAVING COUNT(act.membership_id) = 0
ORDER BY last_membership_end;

-- -------------------------------------------------------------
-- 10. Дополнительно: активность каждого участника
--     (сколько раз приходил и когда был последний раз)
-- -------------------------------------------------------------
SELECT m.member_id,
       m.first_name || ' ' || m.last_name AS member,
       COUNT(v.visit_id)                   AS visits_total,
       MAX(v.visit_date)                   AS last_visit,
       SUM(CASE WHEN v.status = 'attended' THEN 1 ELSE 0 END) AS attended
FROM members m
LEFT JOIN visits v ON v.member_id = m.member_id
GROUP BY m.member_id
ORDER BY visits_total DESC, member;
