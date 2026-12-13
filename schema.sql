-- =============================================================
-- sports club database — schema.sql
-- База данных «Спортивный клуб» (SQLite / DBeaver)
-- Таблицы: members, trainers, classes, memberships, visits, payments
-- =============================================================

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS visits;
DROP TABLE IF EXISTS memberships;
DROP TABLE IF EXISTS classes;
DROP TABLE IF EXISTS trainers;
DROP TABLE IF EXISTS members;

-- -------------------------------------------------------------
-- 1. members — участники клуба
-- -------------------------------------------------------------
CREATE TABLE members (
    member_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name  TEXT    NOT NULL,
    last_name   TEXT    NOT NULL,
    email       TEXT    NOT NULL UNIQUE,          -- уникальный e-mail участника
    phone       TEXT,
    birth_date  TEXT    NOT NULL,                 -- ISO-дата: YYYY-MM-DD
    gender      TEXT    CHECK (gender IN ('M', 'F', 'other')),
    join_date   TEXT    NOT NULL DEFAULT (date('now')),
    -- CHECK №1: участник должен быть не младше 14 лет
    -- (дата рождения не позже 2012-12-12 — это ровно 14 лет на дату сдачи задания;
    --  в CHECK нельзя писать date('now') — SQLite считает её недетерминированной)
    CHECK (birth_date <= '2012-12-12')
);

-- -------------------------------------------------------------
-- 2. trainers — тренеры
-- -------------------------------------------------------------
CREATE TABLE trainers (
    trainer_id     INTEGER PRIMARY KEY AUTOINCREMENT,
    first_name     TEXT    NOT NULL,
    last_name      TEXT    NOT NULL,
    email          TEXT    NOT NULL UNIQUE,
    phone          TEXT,
    specialization TEXT    NOT NULL,              -- напр. «силовая подготовка»
    hire_date      TEXT    NOT NULL
);

-- -------------------------------------------------------------
-- 3. classes — занятия в расписании (у тренера много занятий)
-- -------------------------------------------------------------
CREATE TABLE classes (
    class_id     INTEGER PRIMARY KEY AUTOINCREMENT,
    name         TEXT    NOT NULL,
    trainer_id   INTEGER NOT NULL REFERENCES trainers (trainer_id),
    room         TEXT    NOT NULL,
    weekday      INTEGER NOT NULL CHECK (weekday BETWEEN 1 AND 7),  -- 1 = Пн ... 7 = Вс
    start_time   TEXT    NOT NULL,                -- HH:MM
    duration_min INTEGER NOT NULL CHECK (duration_min > 0),
    capacity     INTEGER NOT NULL,                -- CHECK №2: мест в группе должно быть > 0
    CHECK (capacity > 0),
    UNIQUE (name, weekday, start_time)            -- одно имя+время не дублируется
);

-- -------------------------------------------------------------
-- 4. memberships — абонементы участников
-- -------------------------------------------------------------
CREATE TABLE memberships (
    membership_id INTEGER PRIMARY KEY AUTOINCREMENT,
    member_id     INTEGER NOT NULL REFERENCES members (member_id),
    plan_name     TEXT    NOT NULL
                    CHECK (plan_name IN ('monthly', 'quarterly', 'yearly', 'single')),
    start_date    TEXT    NOT NULL,
    end_date      TEXT    NOT NULL,
    price         REAL    NOT NULL CHECK (price > 0),
    CHECK (end_date >= start_date)
);

-- -------------------------------------------------------------
-- 5. visits — посещения / записи участников на занятия
-- -------------------------------------------------------------
CREATE TABLE visits (
    visit_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    member_id  INTEGER NOT NULL REFERENCES members (member_id),
    class_id   INTEGER NOT NULL REFERENCES classes (class_id),
    visit_date TEXT    NOT NULL,                   -- ISO-дата
    status     TEXT    NOT NULL DEFAULT 'attended'
                 CHECK (status IN ('booked', 'attended', 'cancelled')),
    UNIQUE (member_id, class_id, visit_date)       -- двойной записи на одно занятие нет
);

-- -------------------------------------------------------------
-- 6. payments — оплаты (за абонементы)
-- -------------------------------------------------------------
CREATE TABLE payments (
    payment_id    INTEGER PRIMARY KEY AUTOINCREMENT,
    member_id     INTEGER NOT NULL REFERENCES members (member_id),
    membership_id INTEGER REFERENCES memberships (membership_id),
    amount        REAL    NOT NULL CHECK (amount > 0),
    pay_method    TEXT    NOT NULL
                    CHECK (pay_method IN ('cash', 'card', 'transfer')),
    paid_at       TEXT    NOT NULL DEFAULT (date('now'))
);

-- -------------------------------------------------------------
-- Индексы (ускорители поиска) — поля, которые используются
-- чаще всего: связи между таблицами + поля фильтрации
-- -------------------------------------------------------------
CREATE INDEX idx_visits_member    ON visits (member_id);
CREATE INDEX idx_visits_class     ON visits (class_id);
CREATE INDEX idx_visits_date      ON visits (visit_date);
CREATE INDEX idx_classes_trainer  ON classes (trainer_id);
CREATE INDEX idx_memberships_plan ON memberships (plan_name);
CREATE INDEX idx_payments_member  ON payments (member_id);
