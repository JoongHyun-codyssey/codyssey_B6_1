-- 복싱 체육관 | MySQL 9.0.1
-- MySQL USE로 대상 DB를 선택한다. Q13·Q14는 각 블록을 같은 연결에서 끝까지 실행한다.
USE boxing_db;

-- 기본 조회 연습 예시
-- SELECT * FROM members;
-- SELECT member_name, member_phone FROM members;
-- SELECT member_name FROM members WHERE member_gender = 'M';

-- Q01. 남성 회원 중 생년월일이 가장 빠른 5명의 이름, 전화번호, 생년월일을 조회한다.
-- MySQL의 LIMIT으로 정렬된 결과에서 상위 5명만 선택한다.
SELECT member_name, member_phone, member_birth_date
FROM members
WHERE member_gender = 'M'
ORDER BY member_birth_date ASC, id ASC
LIMIT 5;

-- Q02. 이용 기간이 3개월 이상이고 가격이 50만 원 이하인 회원권을 가격이 저렴한 순서대로 조회한다.
SELECT mp.product, mp.duration_months, mp.price
FROM membership_plans mp
WHERE mp.duration_months >= 3 AND mp.price <= 500000
ORDER BY mp.price ASC, mp.id ASC;

-- Q03. 이름에 '민'이 포함된 회원을 생년월일이 가장 최근인 순서대로 조회한다.
-- LIKE '김%'    김으로 시작
-- LIKE '%수'    수로 끝남
-- LIKE '%민%'   민을 포함
-- LIKE '김__'   김으로 시작하는 세 글자
-- LIKE '_민_'   가운데 글자가 민인 세 글자
SELECT
    m.id AS 회원번호,
    m.member_name AS 회원이름,
    m.member_birth_date AS 생년월일
FROM members m
WHERE m.member_name LIKE '%민%'
ORDER BY m.member_birth_date DESC, m.id ASC;

-- Q04. 2026년 11월에 회원권 이용을 시작한 등록 기록을 조회한다.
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

-- Q05. 회원권을 구매한 회원의 결제 내역을 최근 결제 순서대로 조회한다.
-- SELECT [컬럼명] FROM [테이블A 별칭] INNER JOIN [테이블B 별칭] ON [연결조건] ORDER BY [정렬기준];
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

-- Q06. 현재 상품 정가와 실결제액의 차이를 할인금액으로 보고 큰 순서로 조회한다.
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

-- Q07. 회원 가입은 했지만 회원권을 한 번도 구매하지 않은 회원을 조회한다.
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

-- Q08. 회원권을 구매한 기록은 있지만 한 번도 출석하지 않은 회원을 조회한다.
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

-- Q09. 회원권을 구매한 회원별로 구매 횟수와 총결제금액, 평균 결제금액을 조회한다.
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

-- Q10. 모든 회원의 총출석 횟수와 오후 7시부터의 출석 횟수를 집계한다.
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

-- Q11. 회원권 상품별 판매 통계를 조회하되, 판매 횟수가 2회 이상인 상품만 출력한다.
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

-- Q12. 전체 결제 건의 평균 결제금액보다 많은 금액을 결제한 개별 구매 기록을 조회한다.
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

-- Q13. 등록번호 1의 만료일을 7일 연장한 뒤 원래 날짜로 복구되는지 확인한다.
-- MySQL DATE_ADD에 INTERVAL 7 DAY를 지정한다.
START TRANSACTION;

SELECT '변경 전' AS 단계, id, end_date FROM registrations WHERE id = 1;

UPDATE registrations
SET end_date = DATE_ADD(end_date, INTERVAL 7 DAY)
WHERE id = 1;

SELECT '변경 후' AS 단계, id, end_date FROM registrations WHERE id = 1;

ROLLBACK;

SELECT '복구 후' AS 단계, id, end_date FROM registrations WHERE id = 1;

-- Q14. 출석번호 1을 삭제하고 롤백했을 때 해당 기록 수가 1 → 0 → 1로 바뀌는지 확인한다.
START TRANSACTION;

SELECT '삭제 전' AS 단계, COUNT(*) AS 대상건수 FROM attendances WHERE id = 1;

DELETE FROM attendances WHERE id = 1;

SELECT '삭제 후' AS 단계, COUNT(*) AS 대상건수 FROM attendances WHERE id = 1;

ROLLBACK;

SELECT '복구 후' AS 단계, COUNT(*) AS 대상건수 FROM attendances WHERE id = 1;

-- Q15. Q04와 같은 시작일 범위 검색에서 읽을 행을 줄이기 위해 start_date에 인덱스를 만든다.
-- MySQL의 EXPLAIN FORMAT=TRADITIONAL로 생성 전후의 예상 실행 계획을 비교한다.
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
