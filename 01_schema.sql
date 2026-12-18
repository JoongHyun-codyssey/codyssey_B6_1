-- 복싱 체육관 | MySQL 9.0 | 새 환경에서 최초 1회 실행
-- MySQL 전용 구문: 데이터베이스 문자 집합과 정렬 규칙, USE, AUTO_INCREMENT, ENUM, ENGINE
CREATE DATABASE IF NOT EXISTS boxing_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE boxing_db;

-- 회원 정보. deleted_at이 NULL이면 탈퇴하지 않은 회원이다.
CREATE TABLE members (
    id INT AUTO_INCREMENT PRIMARY KEY,
    member_name VARCHAR(100) NOT NULL,
    member_phone VARCHAR(20) NOT NULL,
    member_birth_date DATE NOT NULL,
    member_gender ENUM('M','F') NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at DATETIME DEFAULT NULL,
    CONSTRAINT uq_members_phone UNIQUE (member_phone)
) ENGINE=InnoDB;

-- 회원권 상품과 현재 정가
CREATE TABLE membership_plans (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product VARCHAR(100) NOT NULL UNIQUE,
    duration_months INT NOT NULL CHECK (duration_months > 0),
    price INT NOT NULL CHECK (price >= 0),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 실제 결제 금액과 이용 기간. 만료일 당일부터 이용할 수 없다.
CREATE TABLE registrations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    plan_id INT NOT NULL,
    paid_amount INT NOT NULL CHECK (paid_amount >= 0),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    paid_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_member FOREIGN KEY (member_id) REFERENCES members(id) ON DELETE RESTRICT,
    CONSTRAINT fk_plan FOREIGN KEY (plan_id) REFERENCES membership_plans(id) ON DELETE RESTRICT,
    CONSTRAINT chk_registration_dates CHECK (end_date > start_date)
) ENGINE=InnoDB;

-- 회원별 하루 한 번 출석
CREATE TABLE attendances (
    id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    attendances_date DATE NOT NULL,
    attendances_time TIME NOT NULL,
    CONSTRAINT fk_attendances_member FOREIGN KEY (member_id) REFERENCES members(id) ON DELETE RESTRICT,
    CONSTRAINT uq_member_attendance UNIQUE (member_id, attendances_date)
) ENGINE=InnoDB;
