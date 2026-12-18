# 복싱 체육관 SQL 구문 모음

**MySQL 9.0.1** · [스키마](01_schema.sql) → [샘플 데이터](02_seed.sql) → [핵심 쿼리](03_queries.sql) · [실행 결과와 해설](README.md#핵심-쿼리와-결과)

| 바로가기 | 주요 구문 | 범위 |
|---|---|---|
| [테이블 생성](#테이블-생성) | `CREATE DATABASE` · `CREATE TABLE` · `PRIMARY KEY` · `FOREIGN KEY` | 4개 테이블 |
| [데이터 입력](#데이터-입력) | `INSERT INTO` · `VALUES` · `COMMIT` | 100행 |
| [기본 조회](#기본-조회) | `SELECT` · `WHERE` · `ORDER BY` · `LIMIT` · `LIKE` · `BETWEEN` | Q01–Q04 |
| [조인](#조인) | `INNER JOIN` · `LEFT JOIN` · `IS NULL` · `DISTINCT` | Q05–Q08 |
| [집계](#집계) | `GROUP BY` · `COUNT` · `SUM` · `AVG` · `CASE` · `HAVING` | Q09–Q11 |
| [서브쿼리](#서브쿼리) | `WHERE` 안에서 `SELECT AVG(...)` 사용 | Q12 |
| [수정과 삭제](#수정과-삭제) | `START TRANSACTION` · `UPDATE` · `DELETE` · `ROLLBACK` | Q13–Q14 |
| [인덱스](#인덱스) | `CREATE INDEX` · `SHOW INDEX` · `EXPLAIN ANALYZE` | Q15 |

이미 샘플을 넣었다면 [기본 조회](#기본-조회)부터 시작한다. 쿼리별 결과는 [샘플 데이터](02_seed.sql) 기준이며, 금액 단위는 원이다.

## 테이블 생성

처음 한 번만 실행한다. 회원과 상품 테이블을 먼저 만든다. 등록은 두 테이블을 모두 참조하고, 출석은 회원 테이블만 참조한다. [ERD 보기](ERD.png)

```sql
CREATE DATABASE IF NOT EXISTS boxing_db CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE boxing_db;
```

<details>
<summary>members · 회원 테이블 생성</summary>

`PRIMARY KEY`로 회원을 구분한다. `NOT NULL`은 필수 입력을, `UNIQUE`는 전화번호 중복 방지를 담당한다.

```sql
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
```

</details>

<details>
<summary>membership_plans · 회원권 상품 테이블 생성</summary>

`CHECK`로 이용 기간은 양수, 정가는 0 이상으로 제한한다.

```sql
CREATE TABLE membership_plans (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product VARCHAR(100) NOT NULL UNIQUE,
    duration_months INT NOT NULL CHECK (duration_months > 0),
    price INT NOT NULL CHECK (price >= 0),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
```

</details>

<details>
<summary>registrations · 회원권 등록 테이블 생성</summary>

`FOREIGN KEY`로 회원과 상품을 연결한다. `ON DELETE RESTRICT`로 등록 기록이 참조하는 회원이나 상품의 삭제를 막는다.

```sql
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
```

</details>

<details>
<summary>attendances · 출석 테이블 생성</summary>

`UNIQUE (member_id, attendances_date)`로 같은 회원이 같은 날 두 번 출석하는 것을 막는다.

```sql
CREATE TABLE attendances (
    id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    attendances_date DATE NOT NULL,
    attendances_time TIME NOT NULL,
    CONSTRAINT fk_attendances_member FOREIGN KEY (member_id) REFERENCES members(id) ON DELETE RESTRICT,
    CONSTRAINT uq_member_attendance UNIQUE (member_id, attendances_date)
) ENGINE=InnoDB;
```

</details>

## 데이터 입력

`INSERT INTO`에 열 이름을 적고 `VALUES`에 같은 순서로 값을 넣는다. 괄호 한 쌍이 한 행이며, 여러 행은 쉼표로 구분한다.

| 입력 순서 | 테이블 | 행 수 |
|---|---|---:|
| 1 | `members` | 15 |
| 2 | `membership_plans` | 10 |
| 3 | `registrations` | 25 |
| 4 | `attendances` | 50 |

<details>
<summary>샘플 100행 입력 SQL 전체 보기</summary>

빈 테이블에서 한 번만 실행한다. 네 개의 `INSERT`가 모두 성공하면 `COMMIT`으로 저장한다.

```sql
-- 복싱 체육관 | 가상 데이터 100행 | 빈 테이블에 한 번만 실행
-- MySQL 전용 USE로 대상 DB 선택. 회원과 상품 ID는 관계를 재현하도록 명시한다.
USE boxing_db;
START TRANSACTION;

-- members 15행
INSERT INTO members (id, member_name, member_phone, member_birth_date, member_gender, created_at)
VALUES
    (1, '강지훈', '010-0000-0001', '1993-06-14', 'M', '2026-01-03 10:30:00'),
    (2, '이서연', '010-0000-0002', '2000-11-27', 'F', '2026-01-04 10:30:00'),
    (3, '박민수', '010-0000-0003', '1988-04-12', 'M', '2026-01-05 10:30:00'),
    (4, '최유진', '010-0000-0004', '1995-09-25', 'F', '2026-01-06 10:30:00'),
    (5, '윤도현', '010-0000-0005', '2002-02-10', 'M', '2026-01-07 10:30:00'),
    (6, '한수빈', '010-0000-0006', '1990-07-23', 'F', '2026-02-08 10:30:00'),
    (7, '정현우', '010-0000-0007', '1997-12-08', 'M', '2026-02-09 10:30:00'),
    (8, '오지민', '010-0000-0008', '2004-05-21', 'F', '2026-02-10 10:30:00'),
    (9, '김태윤', '010-0000-0009', '1992-10-06', 'M', '2026-02-11 10:30:00'),
    (10, '배소영', '010-0000-0010', '1999-03-19', 'F', '2026-02-12 10:30:00'),
    (11, '임준호', '010-0000-0011', '1987-08-04', 'M', '2026-02-13 10:30:00'),
    (12, '문채원', '010-0000-0012', '1994-01-17', 'F', '2026-03-14 10:30:00'),
    (13, '신지호', '010-0000-0013', '2001-06-02', 'M', '2026-03-15 10:30:00'),
    (14, '이서연', '010-0000-0014', '1989-11-15', 'F', '2026-03-16 10:30:00'),
    (15, '조민재', '010-0000-0015', '1996-04-28', 'M', '2026-03-17 10:30:00');

-- membership_plans 10행
INSERT INTO membership_plans (id, product, duration_months, price, created_at)
VALUES
    (1, '일반 1개월권', 1, 150000, '2025-12-01 09:00:00'),
    (2, '일반 3개월권', 3, 400000, '2025-12-01 09:00:00'),
    (3, '일반 6개월권', 6, 750000, '2025-12-01 09:00:00'),
    (4, '일반 12개월권', 12, 1400000, '2025-12-01 09:00:00'),
    (5, '평일 오전 1개월권', 1, 120000, '2025-12-01 09:00:00'),
    (6, '평일 오전 3개월권', 3, 320000, '2025-12-01 09:00:00'),
    (7, '평일 오전 6개월권', 6, 600000, '2025-12-01 09:00:00'),
    (8, '주말 1개월권', 1, 90000, '2025-12-01 09:00:00'),
    (9, '주말 3개월권', 3, 240000, '2025-12-01 09:00:00'),
    (10, '주말 6개월권', 6, 450000, '2025-12-01 09:00:00');

-- registrations 25행
INSERT INTO registrations (member_id, plan_id, paid_amount, start_date, end_date, paid_at)
VALUES
    (1, 2, 400000, '2026-08-01', '2026-11-01', '2026-07-31 17:30:00'),
    (1, 1, 150000, '2026-11-01', '2026-12-01', '2026-10-31 17:30:00'),
    (2, 3, 750000, '2026-05-02', '2026-11-02', '2026-05-01 17:30:00'),
    (2, 2, 400000, '2026-11-02', '2027-02-02', '2026-11-01 17:30:00'),
    (3, 1, 150000, '2026-10-03', '2026-11-03', '2026-10-02 17:30:00'),
    (3, 3, 740000, '2026-11-03', '2027-05-03', '2026-11-02 17:30:00'),
    (4, 5, 120000, '2026-10-04', '2026-11-04', '2026-10-03 17:30:00'),
    (4, 6, 320000, '2026-11-04', '2027-02-04', '2026-11-03 17:30:00'),
    (5, 6, 320000, '2026-08-05', '2026-11-05', '2026-08-04 17:30:00'),
    (5, 5, 120000, '2026-11-05', '2026-12-05', '2026-11-04 17:30:00'),
    (6, 2, 400000, '2026-08-06', '2026-11-06', '2026-08-05 17:30:00'),
    (6, 1, 140000, '2026-11-06', '2026-12-06', '2026-11-05 17:30:00'),
    (7, 8, 90000, '2026-10-07', '2026-11-07', '2026-10-06 17:30:00'),
    (7, 9, 240000, '2026-11-07', '2027-02-07', '2026-11-06 17:30:00'),
    (8, 9, 240000, '2026-08-08', '2026-11-08', '2026-08-07 17:30:00'),
    (8, 8, 90000, '2026-11-08', '2026-12-08', '2026-11-07 17:30:00'),
    (9, 7, 600000, '2026-05-09', '2026-11-09', '2026-05-08 17:30:00'),
    (9, 7, 590000, '2026-11-09', '2027-05-09', '2026-11-08 17:30:00'),
    (10, 3, 750000, '2026-05-10', '2026-11-10', '2026-05-09 17:30:00'),
    (10, 2, 400000, '2026-11-10', '2027-02-10', '2026-11-09 17:30:00'),
    (11, 2, 400000, '2026-08-11', '2026-11-11', '2026-08-10 17:30:00'),
    (11, 3, 750000, '2026-11-11', '2027-05-11', '2026-11-10 17:30:00'),
    (12, 1, 150000, '2026-10-12', '2026-11-12', '2026-10-11 17:30:00'),
    (12, 1, 140000, '2026-11-12', '2026-12-12', '2026-11-11 17:30:00'),
    (13, 4, 1400000, '2026-05-13', '2027-05-13', '2026-05-12 17:30:00');

-- attendances 50행
INSERT INTO attendances (member_id, attendances_date, attendances_time)
VALUES
    (1, '2026-11-10', '19:10:00'),
    (1, '2026-11-12', '19:15:00'),
    (1, '2026-11-16', '19:20:00'),
    (1, '2026-11-18', '19:25:00'),
    (1, '2026-11-20', '19:30:00'),
    (1, '2026-11-24', '19:35:00'),
    (1, '2026-11-26', '19:40:00'),
    (1, '2026-11-30', '19:45:00'),
    (2, '2026-12-08', '20:15:00'),
    (2, '2026-12-09', '20:20:00'),
    (2, '2026-12-10', '20:25:00'),
    (2, '2026-12-11', '20:30:00'),
    (2, '2026-12-14', '20:35:00'),
    (2, '2026-12-15', '20:40:00'),
    (2, '2026-12-16', '20:45:00'),
    (3, '2026-12-02', '18:20:00'),
    (3, '2026-12-04', '18:25:00'),
    (3, '2026-12-08', '18:30:00'),
    (3, '2026-12-10', '18:35:00'),
    (3, '2026-12-14', '18:40:00'),
    (3, '2026-12-16', '18:45:00'),
    (4, '2026-12-09', '10:25:00'),
    (4, '2026-12-10', '10:30:00'),
    (4, '2026-12-11', '10:35:00'),
    (4, '2026-12-14', '10:40:00'),
    (4, '2026-12-15', '10:45:00'),
    (4, '2026-12-16', '10:50:00'),
    (5, '2026-11-18', '10:30:00'),
    (5, '2026-11-20', '10:35:00'),
    (5, '2026-11-24', '10:40:00'),
    (5, '2026-11-26', '10:45:00'),
    (5, '2026-11-30', '10:50:00'),
    (6, '2026-11-25', '18:35:00'),
    (6, '2026-11-26', '18:40:00'),
    (6, '2026-11-27', '18:45:00'),
    (6, '2026-11-30', '18:50:00'),
    (7, '2026-12-05', '10:40:00'),
    (7, '2026-12-06', '10:45:00'),
    (7, '2026-12-12', '10:50:00'),
    (7, '2026-12-13', '10:55:00'),
    (8, '2026-11-22', '10:45:00'),
    (8, '2026-11-28', '10:50:00'),
    (8, '2026-11-29', '10:55:00'),
    (9, '2026-12-10', '10:50:00'),
    (9, '2026-12-14', '10:55:00'),
    (9, '2026-12-16', '10:00:00'),
    (10, '2026-12-15', '19:55:00'),
    (10, '2026-12-16', '19:00:00'),
    (11, '2026-12-16', '20:00:00'),
    (12, '2026-11-30', '18:05:00');

COMMIT;
```

</details>

### 테이블별 행 수 확인

```sql
SELECT (SELECT COUNT(*) FROM members) AS members_count,
       (SELECT COUNT(*) FROM membership_plans) AS plans_count,
       (SELECT COUNT(*) FROM registrations) AS registrations_count,
       (SELECT COUNT(*) FROM attendances) AS attendances_count;
```

## 기본 조회

새 SQL 편집기를 열었다면 먼저 사용할 데이터베이스를 선택한다.

```sql
USE boxing_db;
```

<details>
<summary>SELECT 기본형 · 전체 열, 특정 열, 조건에 맞는 행 조회</summary>

```sql
-- 전체 열
SELECT * FROM members;

-- 이름과 전화번호만 조회
SELECT member_name, member_phone FROM members;

-- 조건에 맞는 회원만 조회
SELECT member_name FROM members WHERE member_gender = 'M';
```

</details>

### Q01 남성 회원 중 나이가 많은 5명

`WHERE`로 남성 회원을 고르고, 생년월일을 `ASC`(오름차순)로 정렬한 뒤 `LIMIT 5`로 다섯 명만 가져온다.

```sql
SELECT member_name, member_phone, member_birth_date
FROM members
WHERE member_gender = 'M'
ORDER BY member_birth_date ASC, id ASC
LIMIT 5;
```

**5명 중 첫 번째는 1987년생 임준호** · [결과 TXT](results/Q01.txt) · [실행 화면](results/screenshots/Q01.png)

### Q02 기간과 가격을 모두 만족하는 회원권

`AND` 양쪽 조건이 모두 참인 상품을 고른다. `>=`와 `<=`는 기준값인 3개월과 50만 원도 포함한다.

```sql
SELECT mp.product, mp.duration_months, mp.price
FROM membership_plans mp
WHERE mp.duration_months >= 3 AND mp.price <= 500000
ORDER BY mp.price ASC, mp.id ASC;
```

**4개 상품 중 최저가는 주말 3개월권 24만 원** · [결과 TXT](results/Q02.txt) · [실행 화면](results/screenshots/Q02.png)

### Q03 이름에 ‘민’이 들어간 회원

`LIKE`에서 `%`는 글자 수에 제한이 없고 `_`는 한 글자를 뜻한다. `'%민%'`은 위치에 관계없이 ‘민’을 찾는다.

```sql
SELECT
    m.id AS 회원번호,
    m.member_name AS 회원이름,
    m.member_birth_date AS 생년월일
FROM members m
WHERE m.member_name LIKE '%민%'
ORDER BY m.member_birth_date DESC, m.id ASC;
```

**오지민, 조민재, 박민수 3명** · [결과 TXT](results/Q03.txt) · [실행 화면](results/screenshots/Q03.png)

### Q04 2026년 11월에 이용을 시작한 등록 내역

`BETWEEN`은 양 끝 날짜를 포함한다. `ORDER BY`에 여러 열을 쓰면 앞의 값이 같을 때 다음 열로 순서를 정한다.

```sql
SELECT
    r.id AS 등록번호,
    r.member_id AS 회원번호,
    r.plan_id AS 상품번호,
    r.paid_amount AS 결제금액,
    r.start_date AS 시작일,
    r.end_date AS 만료일
FROM registrations r
WHERE r.start_date BETWEEN '2026-11-01' AND '2026-11-30'
ORDER BY r.paid_amount DESC, r.start_date ASC, r.id ASC;
```

**등록 25건 중 12건** · [결과 TXT](results/Q04.txt) · [실행 화면](results/screenshots/Q04.png)

[목차로 돌아가기](#복싱-체육관-sql-구문-모음)

## 조인

이후 쿼리에서 `m`은 회원, `r`은 등록, `mp`는 회원권 상품, `a`는 출석 테이블의 별칭이다. 예를 들어 `m.id = r.member_id`는 회원번호로 두 테이블을 연결하는 조건이다.

### Q05 회원과 결제 내역 연결

`INNER JOIN`은 `ON` 조건에 맞는 행만 연결한다. 한 회원이 두 번 결제하면 두 행이 나온다.

```sql
SELECT
    m.id AS 회원번호,
    m.member_name AS 회원이름,
    m.member_phone AS 전화번호,
    r.paid_amount AS 실제결제금액,
    r.paid_at AS 결제일시
FROM members m
INNER JOIN registrations r
    ON m.id = r.member_id
ORDER BY r.paid_at DESC, r.id DESC;
```

**구매 회원 13명의 결제 25건** · [결과 TXT](results/Q05.txt) · [실행 화면](results/screenshots/Q05.png)

### Q06 세 테이블을 연결해 정가와 결제액 비교

등록 기록의 `member_id`로 회원을, `plan_id`로 상품을 찾는다. `AS`로 계산 결과에 이름을 붙여 정렬에 사용한다.

```sql
SELECT
    m.id AS 회원번호,
    m.member_name AS 회원이름,
    mp.product AS 상품명,
    mp.duration_months AS 이용개월,
    mp.price AS 정가,
    r.paid_amount AS 결제금액,
    mp.price - r.paid_amount AS 할인금액,
    r.paid_at AS 결제일,
    r.start_date AS 시작일,
    r.end_date AS 만료일
FROM members m
INNER JOIN registrations r
    ON m.id = r.member_id
INNER JOIN membership_plans mp
    ON r.plan_id = mp.id
ORDER BY 할인금액 DESC, r.paid_at DESC, r.id DESC;
```

**정가와 실결제액의 최대 차액은 1만 원** · [결과 TXT](results/Q06.txt) · [실행 화면](results/screenshots/Q06.png)

### Q07 구매 기록이 없는 회원

`LEFT JOIN`으로 모든 회원을 남긴다. 연결된 등록이 없을 때만 `r.id`가 `NULL`이므로 `IS NULL`로 찾을 수 있다.

```sql
SELECT
    m.id AS 회원번호,
    m.member_name AS 회원이름,
    m.member_phone AS 전화번호,
    m.created_at AS 회원가입일
FROM members m
LEFT JOIN registrations r
    ON m.id = r.member_id
WHERE r.id IS NULL
ORDER BY m.created_at DESC, m.id DESC;
```

**15번 조민재, 14번 이서연** · [결과 TXT](results/Q07.txt) · [실행 화면](results/screenshots/Q07.png)

### Q08 구매했지만 출석하지 않은 회원

등록과 `INNER JOIN`해 구매자를 고른다. 출석과 `LEFT JOIN`한 뒤 출석번호가 없는 행만 남긴다. `DISTINCT`는 같은 회원의 중복 출력을 막는다.

```sql
SELECT DISTINCT
    m.id AS 회원번호,
    m.member_name AS 회원이름,
    m.member_phone AS 전화번호,
    m.created_at AS 회원가입일
FROM members m
INNER JOIN registrations r
    ON m.id = r.member_id
LEFT JOIN attendances a
    ON r.member_id = a.member_id
WHERE a.id IS NULL
ORDER BY 회원번호 ASC;
```

**13번 신지호 1명** · [결과 TXT](results/Q08.txt) · [실행 화면](results/screenshots/Q08.png)

[목차로 돌아가기](#복싱-체육관-sql-구문-모음)

## 집계

### Q09 구매 회원별 결제 통계

`GROUP BY`로 회원별로 묶고 `COUNT`로 건수, `SUM`으로 총액, `AVG`로 건당 평균을 계산한다. 회원번호를 포함해 동명이인을 구분한다.

```sql
SELECT
    m.id AS 회원번호,
    m.member_name AS 회원이름,
    COUNT(*) AS 구매횟수,
    SUM(r.paid_amount) AS 총결제금액,
    AVG(r.paid_amount) AS 평균결제금액
FROM members m
INNER JOIN registrations r
    ON m.id = r.member_id
GROUP BY m.id, m.member_name
ORDER BY 총결제금액 DESC, m.id ASC;
```

**1번 회원은 2건, 총 55만 원, 평균 27만 5천 원** · [결과 TXT](results/Q09.txt) · [실행 화면](results/screenshots/Q09.png)

### Q10 미출석 회원까지 포함한 출석 통계

`COUNT(a.id)`는 `NULL`을 세지 않아 미출석자는 0회가 된다. `CASE`가 19시부터 1을 반환하므로 `SUM`으로 저녁 출석만 셀 수 있다.

```sql
SELECT
    m.id AS 회원번호,
    m.member_name AS 회원이름,
    COUNT(a.id) AS 총출석횟수,
    SUM(CASE WHEN a.attendances_time >= '19:00:00' THEN 1 ELSE 0 END) AS 저녁출석횟수
FROM members m
LEFT JOIN attendances a
    ON m.id = a.member_id
GROUP BY m.id, m.member_name
ORDER BY 총출석횟수 DESC, 회원번호 ASC;
```

**회원 15명의 출석 50회 중 저녁 출석 18회** · [결과 TXT](results/Q10.txt) · [실행 화면](results/screenshots/Q10.png)

### Q11 두 번 이상 판매된 상품의 매출 순위

`WHERE`는 그룹을 만들기 전의 행에 적용한다. 판매 횟수처럼 그룹별로 계산한 값에는 `HAVING`을 쓴다.

```sql
SELECT
    mp.id AS 상품번호,
    mp.product AS 상품명,
    COUNT(r.id) AS 판매횟수,
    SUM(r.paid_amount) AS 총매출액,
    AVG(r.paid_amount) AS 평균결제금액
FROM membership_plans mp
INNER JOIN registrations r
    ON mp.id = r.plan_id
GROUP BY mp.id, mp.product
HAVING COUNT(r.id) >= 2
ORDER BY 총매출액 DESC, mp.id ASC;
```

**8개 상품 중 일반 6개월권이 4건, 299만 원으로 1위** · [결과 TXT](results/Q11.txt) · [실행 화면](results/screenshots/Q11.png)

[목차로 돌아가기](#복싱-체육관-sql-구문-모음)

## 서브쿼리

### Q12 전체 평균보다 큰 개별 결제

안쪽 `SELECT`가 결제 25건의 평균을 하나의 값으로 반환한다. 바깥 `WHERE`에서 각 결제액을 이 값과 비교한다.

```sql
SELECT
    m.id AS 회원번호,
    m.member_name AS 회원이름,
    mp.product AS 상품명,
    r.paid_amount AS 실제결제금액,
    r.paid_at AS 결제일시
FROM members m
INNER JOIN registrations r
    ON m.id = r.member_id
INNER JOIN membership_plans mp
    ON r.plan_id = mp.id
WHERE r.paid_amount > (
    SELECT AVG(paid_amount)
    FROM registrations
)
ORDER BY r.paid_amount DESC, r.id ASC;
```

**394,000원을 초과한 결제 12건** · [결과 TXT](results/Q12.txt) · [실행 화면](results/screenshots/Q12.png)

[목차로 돌아가기](#복싱-체육관-sql-구문-모음)

## 수정과 삭제

> **실행 주의** — 미확정 작업이 없는 연결에서 각 코드 블록을 처음부터 끝까지 실행한다. `WHERE`를 빼면 모든 행이 대상이 되며, 중간에 커밋하면 `ROLLBACK`으로 되돌릴 수 없다.

### Q13 등록번호 1의 만료일을 7일 연장

`UPDATE`로 테이블을 지정하고 `SET`에 새 값을 쓴다. `WHERE id = 1`로 한 건만 골라 `DATE_ADD`로 7일을 더한다.

```sql
START TRANSACTION;

SELECT '변경 전' AS 단계, id, end_date FROM registrations WHERE id = 1;

UPDATE registrations
SET end_date = DATE_ADD(end_date, INTERVAL 7 DAY)
WHERE id = 1;

SELECT '변경 후' AS 단계, id, end_date FROM registrations WHERE id = 1;

ROLLBACK;

SELECT '복구 후' AS 단계, id, end_date FROM registrations WHERE id = 1;
```

**2026-11-01 → 2026-11-08 → 2026-11-01** · [결과 TXT](results/Q13.txt) · [실행 화면](results/screenshots/Q13.png)

### Q14 출석번호 1의 기록 삭제

`DELETE FROM`과 `WHERE`로 삭제 대상을 지정한다. 삭제 전후와 `ROLLBACK` 후에 같은 조건으로 건수를 확인한다.

```sql
START TRANSACTION;

SELECT '삭제 전' AS 단계, COUNT(*) AS 대상건수 FROM attendances WHERE id = 1;

DELETE FROM attendances WHERE id = 1;

SELECT '삭제 후' AS 단계, COUNT(*) AS 대상건수 FROM attendances WHERE id = 1;

ROLLBACK;

SELECT '복구 후' AS 단계, COUNT(*) AS 대상건수 FROM attendances WHERE id = 1;
```

**대상 기록 1건 → 0건 → 1건** · [결과 TXT](results/Q14.txt) · [실행 화면](results/screenshots/Q14.png)

[목차로 돌아가기](#복싱-체육관-sql-구문-모음)

## 인덱스

> **최초 1회만 생성** — MySQL의 `CREATE INDEX`는 암시적으로 커밋된다. 같은 인덱스가 이미 있으면 생성문은 건너뛰고 [생성 전 기록](results/Q15.txt)과 비교한다.

### Q15 시작일 인덱스 생성 전후 비교

Q04의 기간 검색에서 읽을 행을 줄이기 위해 `start_date`에 인덱스를 만든다. `EXPLAIN`으로 같은 기간의 예상 계획을 비교하고, `EXPLAIN ANALYZE`로 조회 범위에 따른 실제 접근 방식을 확인한다.

```sql
EXPLAIN FORMAT=TRADITIONAL
SELECT *
FROM registrations
WHERE start_date BETWEEN '2026-11-01' AND '2026-11-30';

-- 최초 1회만 실행한다. MySQL에서 CREATE INDEX는 암시적으로 커밋된다.
CREATE INDEX idx_registrations_start_date
ON registrations(start_date);

-- MySQL SHOW INDEX로 생성한 인덱스와 대상 컬럼을 확인한다.
SHOW INDEX FROM registrations WHERE Key_name = 'idx_registrations_start_date';

EXPLAIN FORMAT=TRADITIONAL
SELECT *
FROM registrations
WHERE start_date BETWEEN '2026-11-01' AND '2026-11-30';

-- MySQL EXPLAIN ANALYZE로 하루와 전체 기간 조회의 실제 접근 방식과 행 수를 비교한다.
EXPLAIN ANALYZE
SELECT *
FROM registrations
WHERE start_date = '2026-11-01';

EXPLAIN ANALYZE
SELECT *
FROM registrations
WHERE start_date BETWEEN '2020-01-01' AND '2030-12-31';
```

**11월 검색은 `ALL`에서 `range`로 변경, 예상 탐색 행 수는 25행에서 12행으로 감소** · [결과 TXT](results/Q15.txt) · [실행 화면](results/screenshots/Q15.png)

[목차로 돌아가기](#복싱-체육관-sql-구문-모음)
