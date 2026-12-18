# 복싱 체육관 회원권·출석 관리

회원권을 구매하고도 한 번도 출석하지 않은 회원은 누구일까? 어떤 회원권이 가장 많은 매출을 올렸을까? 복싱 체육관의 회원 등록, 결제, 출석 기록을 네 개의 테이블에 저장하고 SQL로 답을 구했다.

샘플에서 회원권을 구매한 뒤 출석하지 않은 회원은 **신지호 1명**이다(Q08). 2회 이상 판매된 상품 중 매출 1위는 **일반 6개월권**으로, 4건에 총 299만 원이다(Q11).

**MySQL 9.0.1 · InnoDB · DBeaver Community · MySQL CLI**  
백엔드 프레임워크 없이 가상 데이터 100행과 핵심 SQL 15개로 구성했다.

[SQL과 실행 결과](#핵심-쿼리와-결과) · [막힌 점과 해결 과정](#막힌-점과-해결-과정) · [ERD와 테이블](#데이터-모델) · [타입 선정 근거](#데이터-타입-선정-근거) · [실행 방법](#dbeaver에서-실행하기) · [무결성 확인](#무결성-확인)

## 핵심 쿼리와 결과

**쿼리 제목을 펼치면 처리 단계, SQL, 실행 결과와 스크린샷을 함께 볼 수 있다.** Q08은 예시로 펼쳐 두었다. 금액 단위는 원이다. 개별 실행 전에는 `USE boxing_db;`로 데이터베이스를 선택한다.

[기본 조회](#기본-조회) · [조인](#조인) · [집계](#집계) · [서브쿼리](#서브쿼리) · [수정과 삭제](#수정과-삭제) · [인덱스](#인덱스)

[SQL 구문 모음](log.md) · [SQL 원본](03_queries.sql) · [결과 TXT](results/) · [스크린샷 15장](results/screenshots/)

MySQL 9.0.1 CLI에서 `--html --verbose`로 실행한 SQL과 결과 표에 제목과 서식을 적용해 Chrome에서 캡처했다. 각 쿼리 아래의 **실행 화면 보기**를 펼치면 이미지를 확인할 수 있다.

### 기본 조회

<details>
<summary><strong>Q01 · 나이가 많은 남성 회원 5명</strong> · <code>WHERE · ORDER BY · LIMIT</code></summary>

**처리 단계**

1. `WHERE`로 남성 회원을 고른다.
2. 생년월일이 빠른 순으로 정렬하고 동률이면 회원번호가 작은 사람을 앞에 둔다. `LIMIT 5`로 상위 5명만 남긴다.

```sql
SELECT member_name, member_phone, member_birth_date
FROM members
WHERE member_gender = 'M'
ORDER BY member_birth_date ASC, id ASC
LIMIT 5;
```

**실행 결과 · 5행**

| member_name | member_phone | member_birth_date |
| --- | --- | --- |
| 임준호 | 010-0000-0011 | 1987-08-04 |
| 박민수 | 010-0000-0003 | 1988-04-12 |
| 김태윤 | 010-0000-0009 | 1992-10-06 |
| 강지훈 | 010-0000-0001 | 1993-06-14 |
| 조민재 | 010-0000-0015 | 1996-04-28 |

[SQL 원본](03_queries.sql#L12-L16) · [결과 TXT](results/Q01.txt) · [스크린샷 원본](results/screenshots/Q01.png)

<details>
<summary>Q01 실행 화면 보기</summary>

![Q01 MySQL 실행문과 결과 표](results/screenshots/Q01.png)

</details>

</details>

<details>
<summary><strong>Q02 · 3개월 이상 이용 가능한 50만 원 이하 상품</strong> · <code>AND</code></summary>

**처리 단계**

1. `AND`로 이용 기간이 3개월 이상이면서 정가가 50만 원 이하인 상품만 남긴다.
2. 정가가 낮은 순으로 정렬한다. 조건을 충족하는 4개 상품 중 주말 3개월권이 24만 원으로 가장 저렴하다.

```sql
SELECT mp.product, mp.duration_months, mp.price
FROM membership_plans mp
WHERE mp.duration_months >= 3 AND mp.price <= 500000
ORDER BY mp.price ASC, mp.id ASC;
```

**실행 결과 · 4행**

| product | duration_months | price |
| --- | ---: | ---: |
| 주말 3개월권 | 3 | 240000 |
| 평일 오전 3개월권 | 3 | 320000 |
| 일반 3개월권 | 3 | 400000 |
| 주말 6개월권 | 6 | 450000 |

[SQL 원본](03_queries.sql#L19-L22) · [결과 TXT](results/Q02.txt) · [스크린샷 원본](results/screenshots/Q02.png)

<details>
<summary>Q02 실행 화면 보기</summary>

![Q02 MySQL 실행문과 결과 표](results/screenshots/Q02.png)

</details>

</details>

<details>
<summary><strong>Q03 · 이름에 ‘민’이 들어간 회원</strong> · <code>LIKE</code></summary>

**처리 단계**

1. `LIKE '%민%'`으로 이름의 어느 위치에든 ‘민’이 있는 회원을 찾는다.
2. 생년월일을 내림차순으로 정렬해 가장 어린 회원부터 보여 준다.

```sql
SELECT
    m.id AS 회원번호,
    m.member_name AS 회원이름,
    m.member_birth_date AS 생년월일
FROM members m
WHERE m.member_name LIKE '%민%'
ORDER BY m.member_birth_date DESC, m.id ASC;
```

**실행 결과 · 3행**

| 회원번호 | 회원이름 | 생년월일 |
| ---: | --- | --- |
| 8 | 오지민 | 2004-05-21 |
| 15 | 조민재 | 1996-04-28 |
| 3 | 박민수 | 1988-04-12 |

[SQL 원본](03_queries.sql#L30-L36) · [결과 TXT](results/Q03.txt) · [스크린샷 원본](results/screenshots/Q03.png)

<details>
<summary>Q03 실행 화면 보기</summary>

![Q03 MySQL 실행문과 결과 표](results/screenshots/Q03.png)

</details>

</details>

<details>
<summary><strong>Q04 · 2026년 11월에 이용을 시작한 등록 내역</strong> · <code>BETWEEN</code></summary>

**처리 단계**

1. `start_date`를 기준으로 11월 1일과 30일을 모두 포함해 등록 25건 중 12건을 고른다.
2. 실결제액이 큰 순으로 정렬하고, 동액이면 이용 시작일이 빠른 순으로 보여 준다.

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

**실행 결과 · 12행**

| 등록번호 | 회원번호 | 상품번호 | 결제금액 | 시작일 | 만료일 |
| ---: | ---: | ---: | ---: | --- | --- |
| 22 | 11 | 3 | 750000 | 2026-11-11 | 2027-05-11 |
| 6 | 3 | 3 | 740000 | 2026-11-03 | 2027-05-03 |
| 18 | 9 | 7 | 590000 | 2026-11-09 | 2027-05-09 |
| 4 | 2 | 2 | 400000 | 2026-11-02 | 2027-02-02 |
| 20 | 10 | 2 | 400000 | 2026-11-10 | 2027-02-10 |
| 8 | 4 | 6 | 320000 | 2026-11-04 | 2027-02-04 |
| 14 | 7 | 9 | 240000 | 2026-11-07 | 2027-02-07 |
| 2 | 1 | 1 | 150000 | 2026-11-01 | 2026-12-01 |
| 12 | 6 | 1 | 140000 | 2026-11-06 | 2026-12-06 |
| 24 | 12 | 1 | 140000 | 2026-11-12 | 2026-12-12 |
| 10 | 5 | 5 | 120000 | 2026-11-05 | 2026-12-05 |
| 16 | 8 | 8 | 90000 | 2026-11-08 | 2026-12-08 |

[SQL 원본](03_queries.sql#L39-L48) · [결과 TXT](results/Q04.txt) · [스크린샷 원본](results/screenshots/Q04.png)

<details>
<summary>Q04 실행 화면 보기</summary>

![Q04 MySQL 실행문과 결과 표](results/screenshots/Q04.png)

</details>

</details>

### 조인

<details>
<summary><strong>Q05 · 최근 결제 순으로 본 회원 연락처와 결제 내역</strong> · <code>INNER JOIN</code></summary>

**처리 단계**

1. `members.id`와 `registrations.member_id`를 연결해 결제 건마다 이름과 연락처를 붙인다.
2. 최근 결제부터 정렬한다. 구매 회원 13명 중 재구매한 회원이 있어 결제 내역은 25행이다.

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

**실행 결과 · 25행**

| 회원번호 | 회원이름 | 전화번호 | 실제결제금액 | 결제일시 |
| ---: | --- | --- | ---: | --- |
| 12 | 문채원 | 010-0000-0012 | 140000 | 2026-11-11 17:30:00 |
| 11 | 임준호 | 010-0000-0011 | 750000 | 2026-11-10 17:30:00 |
| 10 | 배소영 | 010-0000-0010 | 400000 | 2026-11-09 17:30:00 |
| 9 | 김태윤 | 010-0000-0009 | 590000 | 2026-11-08 17:30:00 |
| 8 | 오지민 | 010-0000-0008 | 90000 | 2026-11-07 17:30:00 |
| 7 | 정현우 | 010-0000-0007 | 240000 | 2026-11-06 17:30:00 |
| 6 | 한수빈 | 010-0000-0006 | 140000 | 2026-11-05 17:30:00 |
| 5 | 윤도현 | 010-0000-0005 | 120000 | 2026-11-04 17:30:00 |
| 4 | 최유진 | 010-0000-0004 | 320000 | 2026-11-03 17:30:00 |
| 3 | 박민수 | 010-0000-0003 | 740000 | 2026-11-02 17:30:00 |
| 2 | 이서연 | 010-0000-0002 | 400000 | 2026-11-01 17:30:00 |
| 1 | 강지훈 | 010-0000-0001 | 150000 | 2026-10-31 17:30:00 |
| 12 | 문채원 | 010-0000-0012 | 150000 | 2026-10-11 17:30:00 |
| 7 | 정현우 | 010-0000-0007 | 90000 | 2026-10-06 17:30:00 |
| 4 | 최유진 | 010-0000-0004 | 120000 | 2026-10-03 17:30:00 |
| 3 | 박민수 | 010-0000-0003 | 150000 | 2026-10-02 17:30:00 |
| 11 | 임준호 | 010-0000-0011 | 400000 | 2026-08-10 17:30:00 |
| 8 | 오지민 | 010-0000-0008 | 240000 | 2026-08-07 17:30:00 |
| 6 | 한수빈 | 010-0000-0006 | 400000 | 2026-08-05 17:30:00 |
| 5 | 윤도현 | 010-0000-0005 | 320000 | 2026-08-04 17:30:00 |
| 1 | 강지훈 | 010-0000-0001 | 400000 | 2026-07-31 17:30:00 |
| 13 | 신지호 | 010-0000-0013 | 1400000 | 2026-05-12 17:30:00 |
| 10 | 배소영 | 010-0000-0010 | 750000 | 2026-05-09 17:30:00 |
| 9 | 김태윤 | 010-0000-0009 | 600000 | 2026-05-08 17:30:00 |
| 2 | 이서연 | 010-0000-0002 | 750000 | 2026-05-01 17:30:00 |

[SQL 원본](03_queries.sql#L52-L61) · [결과 TXT](results/Q05.txt) · [스크린샷 원본](results/screenshots/Q05.png)

<details>
<summary>Q05 실행 화면 보기</summary>

![Q05 MySQL 실행문과 결과 표](results/screenshots/Q05.png)

</details>

</details>

<details>
<summary><strong>Q06 · 현재 정가와 실결제액의 차이</strong> · <code>3개 테이블 INNER JOIN</code></summary>

**처리 단계**

1. 회원번호로 회원과 등록을 연결해 누가 결제했는지 확인한다.
2. 등록의 `plan_id`로 상품을 찾아 현재 정가를 가져온다.
3. 정가에서 실결제액을 빼고 차액이 큰 순으로 정렬한다. 문채원 회원은 150,000원에서 140,000원을 뺀 10,000원이 표시된다.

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

**실행 결과 · 25행**

| 회원번호 | 회원이름 | 상품명 | 이용개월 | 정가 | 결제금액 | 할인금액 | 결제일 | 시작일 | 만료일 |
| ---: | --- | --- | ---: | ---: | ---: | ---: | --- | --- | --- |
| 12 | 문채원 | 일반 1개월권 | 1 | 150000 | 140000 | 10000 | 2026-11-11 17:30:00 | 2026-11-12 | 2026-12-12 |
| 9 | 김태윤 | 평일 오전 6개월권 | 6 | 600000 | 590000 | 10000 | 2026-11-08 17:30:00 | 2026-11-09 | 2027-05-09 |
| 6 | 한수빈 | 일반 1개월권 | 1 | 150000 | 140000 | 10000 | 2026-11-05 17:30:00 | 2026-11-06 | 2026-12-06 |
| 3 | 박민수 | 일반 6개월권 | 6 | 750000 | 740000 | 10000 | 2026-11-02 17:30:00 | 2026-11-03 | 2027-05-03 |
| 11 | 임준호 | 일반 6개월권 | 6 | 750000 | 750000 | 0 | 2026-11-10 17:30:00 | 2026-11-11 | 2027-05-11 |
| 10 | 배소영 | 일반 3개월권 | 3 | 400000 | 400000 | 0 | 2026-11-09 17:30:00 | 2026-11-10 | 2027-02-10 |
| 8 | 오지민 | 주말 1개월권 | 1 | 90000 | 90000 | 0 | 2026-11-07 17:30:00 | 2026-11-08 | 2026-12-08 |
| 7 | 정현우 | 주말 3개월권 | 3 | 240000 | 240000 | 0 | 2026-11-06 17:30:00 | 2026-11-07 | 2027-02-07 |
| 5 | 윤도현 | 평일 오전 1개월권 | 1 | 120000 | 120000 | 0 | 2026-11-04 17:30:00 | 2026-11-05 | 2026-12-05 |
| 4 | 최유진 | 평일 오전 3개월권 | 3 | 320000 | 320000 | 0 | 2026-11-03 17:30:00 | 2026-11-04 | 2027-02-04 |
| 2 | 이서연 | 일반 3개월권 | 3 | 400000 | 400000 | 0 | 2026-11-01 17:30:00 | 2026-11-02 | 2027-02-02 |
| 1 | 강지훈 | 일반 1개월권 | 1 | 150000 | 150000 | 0 | 2026-10-31 17:30:00 | 2026-11-01 | 2026-12-01 |
| 12 | 문채원 | 일반 1개월권 | 1 | 150000 | 150000 | 0 | 2026-10-11 17:30:00 | 2026-10-12 | 2026-11-12 |
| 7 | 정현우 | 주말 1개월권 | 1 | 90000 | 90000 | 0 | 2026-10-06 17:30:00 | 2026-10-07 | 2026-11-07 |
| 4 | 최유진 | 평일 오전 1개월권 | 1 | 120000 | 120000 | 0 | 2026-10-03 17:30:00 | 2026-10-04 | 2026-11-04 |
| 3 | 박민수 | 일반 1개월권 | 1 | 150000 | 150000 | 0 | 2026-10-02 17:30:00 | 2026-10-03 | 2026-11-03 |
| 11 | 임준호 | 일반 3개월권 | 3 | 400000 | 400000 | 0 | 2026-08-10 17:30:00 | 2026-08-11 | 2026-11-11 |
| 8 | 오지민 | 주말 3개월권 | 3 | 240000 | 240000 | 0 | 2026-08-07 17:30:00 | 2026-08-08 | 2026-11-08 |
| 6 | 한수빈 | 일반 3개월권 | 3 | 400000 | 400000 | 0 | 2026-08-05 17:30:00 | 2026-08-06 | 2026-11-06 |
| 5 | 윤도현 | 평일 오전 3개월권 | 3 | 320000 | 320000 | 0 | 2026-08-04 17:30:00 | 2026-08-05 | 2026-11-05 |
| 1 | 강지훈 | 일반 3개월권 | 3 | 400000 | 400000 | 0 | 2026-07-31 17:30:00 | 2026-08-01 | 2026-11-01 |
| 13 | 신지호 | 일반 12개월권 | 12 | 1400000 | 1400000 | 0 | 2026-05-12 17:30:00 | 2026-05-13 | 2027-05-13 |
| 10 | 배소영 | 일반 6개월권 | 6 | 750000 | 750000 | 0 | 2026-05-09 17:30:00 | 2026-05-10 | 2026-11-10 |
| 9 | 김태윤 | 평일 오전 6개월권 | 6 | 600000 | 600000 | 0 | 2026-05-08 17:30:00 | 2026-05-09 | 2026-11-09 |
| 2 | 이서연 | 일반 6개월권 | 6 | 750000 | 750000 | 0 | 2026-05-01 17:30:00 | 2026-05-02 | 2026-11-02 |

할인금액은 현재 정가에서 실결제액을 뺀 값이다. 정가가 바뀌면 결제 당시 할인액과 달라질 수 있다.

[SQL 원본](03_queries.sql#L64-L80) · [결과 TXT](results/Q06.txt) · [스크린샷 원본](results/screenshots/Q06.png)

<details>
<summary>Q06 실행 화면 보기</summary>

![Q06 MySQL 실행문과 결과 표](results/screenshots/Q06.png)

</details>

</details>

<details>
<summary><strong>Q07 · 회원권을 한 번도 구매하지 않은 회원</strong> · <code>LEFT JOIN · IS NULL</code></summary>

**처리 단계**

1. 회원을 기준으로 등록을 `LEFT JOIN`해 구매 기록이 없어도 회원을 남긴다.
2. 등록번호가 `NULL`인 행만 고르면 구매하지 않은 14번과 15번 회원이 남는다. 최근 가입한 15번이 먼저 나온다.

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

**실행 결과 · 2행**

| 회원번호 | 회원이름 | 전화번호 | 회원가입일 |
| ---: | --- | --- | --- |
| 15 | 조민재 | 010-0000-0015 | 2026-03-17 10:30:00 |
| 14 | 이서연 | 010-0000-0014 | 2026-03-16 10:30:00 |

[SQL 원본](03_queries.sql#L83-L92) · [결과 TXT](results/Q07.txt) · [스크린샷 원본](results/screenshots/Q07.png)

<details>
<summary>Q07 실행 화면 보기</summary>

![Q07 MySQL 실행문과 결과 표](results/screenshots/Q07.png)

</details>

</details>

<details open>
<summary><strong>Q08 · 회원권을 구매했지만 한 번도 출석하지 않은 회원</strong> · <code>INNER JOIN · LEFT JOIN · DISTINCT</code></summary>

**처리 단계**

1. **구매자 선별** — 회원과 등록을 `INNER JOIN`한다. 회원 15명 중 구매 이력이 있는 13명의 등록 25건이 남는다.
2. **출석 연결** — 회원번호로 출석을 `LEFT JOIN`한다. 한 번도 출석하지 않은 구매자는 출석번호가 `NULL`로 남는다.
3. **미출석 판별** — `WHERE a.id IS NULL`로 출석 기록이 있는 구매자를 제외한다. 미구매자 14번과 15번은 첫 단계에서 이미 제외됐다.
4. **중복 제거** — `DISTINCT`로 재구매한 회원도 한 번만 표시한다. 결과는 13번 신지호 한 명이다.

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

**실행 결과 · 1행**

| 회원번호 | 회원이름 | 전화번호 | 회원가입일 |
| ---: | --- | --- | --- |
| 13 | 신지호 | 010-0000-0013 | 2026-03-15 10:30:00 |

[SQL 원본](03_queries.sql#L95-L106) · [결과 TXT](results/Q08.txt) · [스크린샷 원본](results/screenshots/Q08.png)

<details>
<summary>Q08 실행 화면 보기</summary>

![Q08 MySQL 실행문과 결과 표](results/screenshots/Q08.png)

</details>

</details>

### 집계

<details>
<summary><strong>Q09 · 구매 회원별 결제 횟수와 총액, 평균 금액</strong> · <code>GROUP BY · COUNT · SUM · AVG</code></summary>

**처리 단계**

1. 회원과 등록을 연결하고 회원번호와 이름으로 묶는다. 이름이 같아도 회원번호가 다르면 별도 그룹이다.
2. 각 그룹에서 `COUNT(*)`로 구매 횟수, `SUM`으로 총액, `AVG`로 건당 평균을 구한다.
3. 총액이 큰 순으로 정렬한다. 1번 회원은 2건에 550,000원을 결제해 평균은 275,000원이다.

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

**실행 결과 · 13행**

| 회원번호 | 회원이름 | 구매횟수 | 총결제금액 | 평균결제금액 |
| ---: | --- | ---: | ---: | ---: |
| 13 | 신지호 | 1 | 1400000 | 1400000.0000 |
| 9 | 김태윤 | 2 | 1190000 | 595000.0000 |
| 2 | 이서연 | 2 | 1150000 | 575000.0000 |
| 10 | 배소영 | 2 | 1150000 | 575000.0000 |
| 11 | 임준호 | 2 | 1150000 | 575000.0000 |
| 3 | 박민수 | 2 | 890000 | 445000.0000 |
| 1 | 강지훈 | 2 | 550000 | 275000.0000 |
| 6 | 한수빈 | 2 | 540000 | 270000.0000 |
| 4 | 최유진 | 2 | 440000 | 220000.0000 |
| 5 | 윤도현 | 2 | 440000 | 220000.0000 |
| 7 | 정현우 | 2 | 330000 | 165000.0000 |
| 8 | 오지민 | 2 | 330000 | 165000.0000 |
| 12 | 문채원 | 2 | 290000 | 145000.0000 |

[SQL 원본](03_queries.sql#L109-L119) · [결과 TXT](results/Q09.txt) · [스크린샷 원본](results/screenshots/Q09.png)

<details>
<summary>Q09 실행 화면 보기</summary>

![Q09 MySQL 실행문과 결과 표](results/screenshots/Q09.png)

</details>

</details>

<details>
<summary><strong>Q10 · 미출석 회원을 포함한 전체 출석과 저녁 출석 횟수</strong> · <code>LEFT JOIN · CASE</code></summary>

**처리 단계**

1. **회원 유지** — 회원을 기준으로 출석을 `LEFT JOIN`해 미출석자 3명을 포함한다.
2. **전체 출석 집계** — 회원별로 묶고 `COUNT(a.id)`로 출석번호가 있는 행만 센다. `COUNT(*)`는 출석이 없어도 조인 결과 한 행을 세므로 0회가 1회로 잘못 표시된다.
3. **저녁 출석 집계** — `CASE`로 19시 정각부터 1, 나머지는 0을 부여해 합산한다. 10번 회원의 19시 정각 출석도 포함된다.
4. **검산** — 15명의 총출석 합계는 50회, 저녁 출석은 18회다. Q08의 13번 회원은 두 값 모두 0이다.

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

**실행 결과 · 15행**

| 회원번호 | 회원이름 | 총출석횟수 | 저녁출석횟수 |
| ---: | --- | ---: | ---: |
| 1 | 강지훈 | 8 | 8 |
| 2 | 이서연 | 7 | 7 |
| 3 | 박민수 | 6 | 0 |
| 4 | 최유진 | 6 | 0 |
| 5 | 윤도현 | 5 | 0 |
| 6 | 한수빈 | 4 | 0 |
| 7 | 정현우 | 4 | 0 |
| 8 | 오지민 | 3 | 0 |
| 9 | 김태윤 | 3 | 0 |
| 10 | 배소영 | 2 | 2 |
| 11 | 임준호 | 1 | 1 |
| 12 | 문채원 | 1 | 0 |
| 13 | 신지호 | 0 | 0 |
| 14 | 이서연 | 0 | 0 |
| 15 | 조민재 | 0 | 0 |

[SQL 원본](03_queries.sql#L122-L131) · [결과 TXT](results/Q10.txt) · [스크린샷 원본](results/screenshots/Q10.png)

<details>
<summary>Q10 실행 화면 보기</summary>

![Q10 MySQL 실행문과 결과 표](results/screenshots/Q10.png)

</details>

</details>

<details>
<summary><strong>Q11 · 2회 이상 판매된 상품의 매출 순위</strong> · <code>GROUP BY · HAVING</code></summary>

**처리 단계**

1. 상품번호로 상품과 등록을 연결한다. 등록 한 건을 판매 한 건으로 본다.
2. `GROUP BY`로 상품별 판매 횟수, 실결제액 합계와 평균을 계산한다.
3. 판매 횟수는 집계한 뒤 알 수 있으므로 `HAVING COUNT(r.id) >= 2`로 1건씩 팔린 두 상품을 제외한다.
4. 남은 8개 상품을 총매출 내림차순으로 정렬한다. 일반 6개월권이 4건에 299만 원으로 1위다.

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

**실행 결과 · 8행**

| 상품번호 | 상품명 | 판매횟수 | 총매출액 | 평균결제금액 |
| ---: | --- | ---: | ---: | ---: |
| 3 | 일반 6개월권 | 4 | 2990000 | 747500.0000 |
| 2 | 일반 3개월권 | 5 | 2000000 | 400000.0000 |
| 7 | 평일 오전 6개월권 | 2 | 1190000 | 595000.0000 |
| 1 | 일반 1개월권 | 5 | 730000 | 146000.0000 |
| 6 | 평일 오전 3개월권 | 2 | 640000 | 320000.0000 |
| 9 | 주말 3개월권 | 2 | 480000 | 240000.0000 |
| 5 | 평일 오전 1개월권 | 2 | 240000 | 120000.0000 |
| 8 | 주말 1개월권 | 2 | 180000 | 90000.0000 |

일반 6개월권은 4건으로, 5건씩 판매된 일반 1개월권과 3개월권보다 매출이 높다.

[SQL 원본](03_queries.sql#L134-L145) · [결과 TXT](results/Q11.txt) · [스크린샷 원본](results/screenshots/Q11.png)

<details>
<summary>Q11 실행 화면 보기</summary>

![Q11 MySQL 실행문과 결과 표](results/screenshots/Q11.png)

</details>

</details>

### 서브쿼리

<details>
<summary><strong>Q12 · 전체 평균 결제액 394,000원을 넘는 구매 내역</strong> · <code>AVG 서브쿼리</code></summary>

**처리 단계**

1. **기준값 계산** — 안쪽 쿼리에서 전체 실결제액 9,850,000원을 25건으로 나눈 평균 394,000원을 구한다.
2. **건별 비교** — 바깥 쿼리에서 개별 `paid_amount`가 평균을 초과하는 건만 남긴다. 1번 회원의 두 결제 중 400,000원만 통과하고 150,000원은 빠진다.
3. **상세 조회** — 회원과 상품 정보를 붙여 금액이 큰 순서로 12건을 보여 준다.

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

**실행 결과 · 12행**

| 회원번호 | 회원이름 | 상품명 | 실제결제금액 | 결제일시 |
| ---: | --- | --- | ---: | --- |
| 13 | 신지호 | 일반 12개월권 | 1400000 | 2026-05-12 17:30:00 |
| 2 | 이서연 | 일반 6개월권 | 750000 | 2026-05-01 17:30:00 |
| 10 | 배소영 | 일반 6개월권 | 750000 | 2026-05-09 17:30:00 |
| 11 | 임준호 | 일반 6개월권 | 750000 | 2026-11-10 17:30:00 |
| 3 | 박민수 | 일반 6개월권 | 740000 | 2026-11-02 17:30:00 |
| 9 | 김태윤 | 평일 오전 6개월권 | 600000 | 2026-05-08 17:30:00 |
| 9 | 김태윤 | 평일 오전 6개월권 | 590000 | 2026-11-08 17:30:00 |
| 1 | 강지훈 | 일반 3개월권 | 400000 | 2026-07-31 17:30:00 |
| 2 | 이서연 | 일반 3개월권 | 400000 | 2026-11-01 17:30:00 |
| 6 | 한수빈 | 일반 3개월권 | 400000 | 2026-08-05 17:30:00 |
| 10 | 배소영 | 일반 3개월권 | 400000 | 2026-11-09 17:30:00 |
| 11 | 임준호 | 일반 3개월권 | 400000 | 2026-08-10 17:30:00 |

[SQL 원본](03_queries.sql#L148-L163) · [결과 TXT](results/Q12.txt) · [스크린샷 원본](results/screenshots/Q12.png)

<details>
<summary>Q12 실행 화면 보기</summary>

![Q12 MySQL 실행문과 결과 표](results/screenshots/Q12.png)

</details>

</details>

### 수정과 삭제

<details>
<summary><strong>Q13 · 등록번호 1의 만료일을 7일 연장한 뒤 복구</strong> · <code>UPDATE · ROLLBACK</code></summary>

**처리 단계**

1. 트랜잭션을 시작해 등록번호 1의 기존 만료일을 확인한다.
2. `DATE_ADD`로 해당 행만 7일 연장하고 11월 8일로 바뀌었는지 조회한다.
3. `ROLLBACK` 후 같은 번호를 다시 조회해 11월 1일로 복구됐는지 확인한다.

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

**실행 결과 · 변경 전후와 롤백 후 비교**

| 단계 | id | end_date |
| --- | ---: | --- |
| 변경 전 | 1 | 2026-11-01 |
| 변경 후 | 1 | 2026-11-08 |
| 복구 후 | 1 | 2026-11-01 |

[SQL 원본](03_queries.sql#L167-L179) · [결과 TXT](results/Q13.txt) · [스크린샷 원본](results/screenshots/Q13.png)

<details>
<summary>Q13 실행 화면 보기</summary>

![Q13 MySQL 실행문과 결과 표](results/screenshots/Q13.png)

</details>

</details>

<details>
<summary><strong>Q14 · 출석번호 1을 삭제한 뒤 복구</strong> · <code>DELETE · ROLLBACK</code></summary>

**처리 단계**

1. 트랜잭션 안에서 출석번호 1의 건수가 1인지 확인한다.
2. 기본키로 한 건만 삭제하고 같은 조건으로 조회해 0건이 됐는지 확인한다.
3. `ROLLBACK` 후 다시 1건이 되는지 확인한다.

```sql
START TRANSACTION;

SELECT '삭제 전' AS 단계, COUNT(*) AS 대상건수 FROM attendances WHERE id = 1;

DELETE FROM attendances WHERE id = 1;

SELECT '삭제 후' AS 단계, COUNT(*) AS 대상건수 FROM attendances WHERE id = 1;

ROLLBACK;

SELECT '복구 후' AS 단계, COUNT(*) AS 대상건수 FROM attendances WHERE id = 1;
```

**실행 결과 · 변경 전후와 롤백 후 비교**

| 단계 | 대상건수 |
| --- | ---: |
| 삭제 전 | 1 |
| 삭제 후 | 0 |
| 복구 후 | 1 |

[SQL 원본](03_queries.sql#L182-L192) · [결과 TXT](results/Q14.txt) · [스크린샷 원본](results/screenshots/Q14.png)

<details>
<summary>Q14 실행 화면 보기</summary>

![Q14 MySQL 실행문과 결과 표](results/screenshots/Q14.png)

</details>

</details>

### 인덱스

<details>
<summary><strong>Q15 · 이용 시작일 인덱스 생성 전후의 실행 계획 비교</strong> · <code>CREATE INDEX · EXPLAIN</code></summary>

**처리 단계**

1. `EXPLAIN`으로 인덱스가 없을 때 11월 시작일 검색의 접근 방식과 예상 탐색 행 수를 기록한다.
2. `start_date`에 인덱스를 만들고 `SHOW INDEX`로 대상 컬럼을 확인한다.
3. 같은 11월 조건으로 다시 `EXPLAIN`을 실행해 `type`, `key`, `rows`를 비교한다.
4. 인덱스를 유지한 채 하루와 전체 기간을 각각 `EXPLAIN ANALYZE`로 실행해 실제 접근 방식이 달라지는지 확인한다.

Q04의 기간 검색에서 읽을 행을 줄이기 위해 `registrations.start_date`에 인덱스를 만든다. **인덱스 생성문은 최초 한 번만 실행한다.**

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

**실행 결과 · 2026년 11월 범위 검색**

| MySQL EXPLAIN | 생성 전 | 생성 후 |
|---|---|---|
| 접근 방식 | ALL | range |
| 선택한 인덱스 | 없음 | idx_registrations_start_date |
| 예상 탐색 행 수 | 25 | 12 |

**인덱스 생성 후 조회 범위별 실제 실행 결과**

| 조회 범위 | 실행 방식 | 실제 반환 행 수 |
|---|---|---:|
| 2026-11-01 하루 | Index lookup | 1 |
| 2020-01-01 ~ 2030-12-31 | Table scan | 25 |

전체 25건을 포함하는 조건에서는 옵티마이저가 테이블 스캔을 선택했다. 인덱스가 있어도 조회 범위에 따라 접근 방식이 달라졌다. 예상 탐색 행 수가 25에서 12로 줄어든 수치만으로 실행 시간 단축률을 판단할 수는 없다.

**실행 결과 TXT 발췌**

```text
인덱스 생성 전 · 2026년 11월 (EXPLAIN)
type | possible_keys | key | key_len | rows | filtered | Extra
ALL | NULL | NULL | NULL | 25 | 11.11 | Using where

생성한 인덱스 (SHOW INDEX)
Table | Key_name | Column_name | Index_type | Visible
registrations | idx_registrations_start_date | start_date | BTREE | YES

인덱스 생성 후 · 2026년 11월 (EXPLAIN)
type | possible_keys | key | key_len | rows | filtered | Extra
range | idx_registrations_start_date | idx_registrations_start_date | 3 | 12 | 100.00 | Using index condition

2026-11-01 하루 (EXPLAIN ANALYZE)
-> Index lookup on registrations using idx_registrations_start_date (start_date=DATE'2026-11-01')  (cost=0.35 rows=1) (actual time=0.00387..0.00425 rows=1 loops=1)

2020-01-01 ~ 2030-12-31 (EXPLAIN ANALYZE)
-> Filter: (registrations.start_date between '2020-01-01' and '2030-12-31')  (cost=2.75 rows=25) (actual time=0.00717..0.0127 rows=25 loops=1)
    -> Table scan on registrations  (cost=2.75 rows=25) (actual time=0.00604..0.00771 rows=25 loops=1)
```

[SQL 원본](03_queries.sql#L196-L222) · [결과 TXT](results/Q15.txt) · [스크린샷 원본](results/screenshots/Q15.png)

<details>
<summary>Q15 실행 화면 보기</summary>

![Q15 MySQL 실행문과 결과 표](results/screenshots/Q15.png)

</details>

</details>

## 막힌 점과 해결 과정

### Q06과 Q07을 함께 실행하면 구문 오류가 발생했다

- **문제** — 파일 전체를 실행하자 Q07의 `SELECT` 근처에서 MySQL 오류 1064가 발생했다.
- **원인과 해결** — Q06의 `ORDER BY` 뒤에 세미콜론이 빠져 두 조회문이 이어졌다. Q06 끝에 세미콜론을 추가하고 두 문장을 순서대로 실행했다.
- **확인** — [Q06의 결제 내역 25건](results/screenshots/Q06.png)과 [Q07의 미구매 회원 2명](results/screenshots/Q07.png)이 각각 출력됐다.

### Q10에서 출석 시각을 읽지 못했다

- **문제** — 저녁 출석을 집계하는 `CASE`에서 `Unknown column 'a.attendance_time'` 오류 1054가 발생했다.
- **원인과 해결** — [출석 테이블 정의](01_schema.sql#L42-L49)와 대조해 실제 컬럼명인 `a.attendances_time`으로 수정했다.
- **확인** — [Q10 결과](results/screenshots/Q10.png)에서 회원 15명의 출석 횟수를 합치면 샘플 출석 50건과 일치했다. 19시 이후 출석은 18건이었다.

### Q13에서 첫 번째 연장이 롤백 범위 밖에 있었다

- **문제** — 기존 코드에는 만료일을 연장하는 `UPDATE`가 트랜잭션 밖과 안에 한 번씩 있었다. 자동 커밋 상태라면 첫 번째 연장은 이미 확정되어 마지막 `ROLLBACK`으로 취소할 수 없다.
- **해결** — 트랜잭션 밖의 중복 수정을 제거하고 `START TRANSACTION` 문장을 세미콜론으로 끝냈다. 같은 연결에서 수정 전, 수정 후, 롤백 후에 동일한 등록번호를 조회했다.
- **확인** — [Q13의 세 조회 결과](results/screenshots/Q13.png)에서 만료일이 11월 1일 → 11월 8일 → 11월 1일로 돌아왔다.

### Q15에서 인덱스를 만든 뒤에도 전체 테이블을 읽었다

- **문제** — 전체 등록 기간을 조회했을 때 `Table scan`이 나타났다. 이 결과만으로는 인덱스 생성 여부와 조회 범위의 영향을 구분하기 어려웠다.
- **확인 방법** — `SHOW INDEX`로 인덱스가 존재하는지 확인했다. 먼저 동일한 11월 조건으로 생성 전후를 비교한 뒤, 인덱스를 유지하고 조회 범위만 바꿨다.
- **결과** — [Q15 실행 계획](results/screenshots/Q15.png)에서 11월 검색은 `ALL`에서 `range`로 바뀌었다. 하루 검색은 인덱스로 1건을 찾았고, 전체 기간은 25건 모두를 읽었다. 이 샘플에서는 조회 범위에 따라 MySQL이 선택한 접근 방식이 달랐다.

## 데이터 모델

[![회원과 회원권 상품을 등록 기록으로 연결하고 회원별 출석을 기록하는 ERD](ERD.png)](ERD.png)

이미지를 클릭하면 원본 크기로 볼 수 있다. 컬럼과 제약조건은 [테이블 정의](01_schema.sql)에서 확인할 수 있다.

| 테이블 | 한 행이 나타내는 정보 | 샘플 수 |
|---|---|---:|
| `members` | 회원 한 명의 기본 정보와 가입·탈퇴 일시 | 15 |
| `membership_plans` | 회원권 한 종류의 이용 개월 수와 정가 | 10 |
| `registrations` | 회원권 구매 한 건의 실결제액과 이용 기간 | 25 |
| `attendances` | 회원 한 명의 하루 출석 기록 | 50 |

### 1:N 관계 3개

각 테이블의 기본키(PK) `id`는 한 행을 구분한다. 예를 들어 이름이 이서연인 회원이 두 명이어도 회원번호 2와 14로 구매 기록을 구분할 수 있다. 자식 테이블의 외래키(FK)는 부모 테이블에 존재하는 번호만 참조할 수 있다.

| 부모의 기본키 | 자식의 외래키 | 관계 |
|---|---|---|
| `members.id` | `registrations.member_id` | 한 회원이 여러 번 회원권을 구매할 수 있다. |
| `membership_plans.id` | `registrations.plan_id` | 한 상품이 여러 등록 기록에 쓰일 수 있다. |
| `members.id` | `attendances.member_id` | 한 회원이 여러 날짜에 출석할 수 있다. |

ERD의 `0..N`은 부모 한 건에 연결된 자식이 없을 수도 있다는 뜻이다. 예를 들어 회원번호 14는 [Q07](#조인)에 나오지만 구매 기록이 없어 [Q05](#조인)에는 나오지 않는다.

### 데이터 타입 선정 근거

| 저장할 값 | 컬럼과 타입 | 선택한 이유 |
|---|---|---|
| 식별자 | 각 테이블의 `id`는 `INT AUTO_INCREMENT`, `member_id`와 `plan_id`는 `INT` | 이름이 같거나 연락처가 바뀌어도 번호로 행을 구분할 수 있다. 기본키는 자동 발급하고 외래키는 참조하는 기본키와 타입을 맞췄다. |
| 날짜 | `member_birth_date`, `start_date`, `end_date`, `attendances_date`는 `DATE` | 생년월일과 이용 기간은 하루 단위로 비교한다. 출석일도 날짜만 저장해 같은 회원이 다른 시각에 다시 와도 하루 한 번이라는 제약을 적용할 수 있다. |
| 시각 | `attendances_time`은 `TIME` | 날짜와 분리해 Q10에서 출석일에 관계없이 오후 7시를 기준으로 비교한다. |
| 일시 | `created_at`, `paid_at`, `deleted_at`은 `DATETIME` | 같은 날 발생한 가입·결제·탈퇴의 시각까지 기록한다. Q05는 결제 시각을 포함해 최신순으로 정렬한다. |
| 금액 | `price`, `paid_amount`는 `INT` | 원 단위 정수로 결제하므로 소수점이 필요 없다. 금액을 정확히 합산하고 `CHECK`로 음수를 막는다. |
| 이용 개월 수 | `duration_months`는 `INT` | 상품을 월 단위로 판매하므로 양의 정수만 허용한다. Q02에서 3개월 이상인 상품을 숫자로 비교한다. |
| 전화번호 | `member_phone`은 `VARCHAR(20)` | 맨 앞의 0과 하이픈을 보존한다. `UNIQUE`로 같은 표기의 전화번호가 중복 등록되는 것을 막는다. |
| 이름과 상품명 | `member_name`, `product`는 `VARCHAR(100)` | 길이가 다른 한글 이름과 상품명을 저장한다. 동명이인은 허용하고 상품명에만 고유 제약을 둔다. |
| 성별 코드 | `member_gender`는 `ENUM('M','F')` | 이 실습 데이터에서 쓰는 두 코드를 컬럼에 명시해 Q01의 필터 기준을 통일했다. |

### 설계 기준

- **재등록** — 회원과 상품의 다대다 관계를 `registrations`로 연결했다. 한 회원이 같은 상품을 다시 구매해도 구매마다 고유한 등록번호가 생긴다.
- **매출 보존** — 상품 정가가 바뀌어도 과거 매출은 유지되도록 `paid_amount`를 결제 시점에 저장한다. Q06의 할인금액은 현재 정가와 실결제액의 차액이므로 정가가 바뀌면 과거 할인액과 달라질 수 있다.
- **이용 기간** — 시작일을 포함하고 만료일은 제외한다. `CHECK (end_date > start_date)`로 잘못된 기간을 막고, 만료일을 별도로 저장해 개별 연장을 지원한다.
- **중복 출석 방지** — `UNIQUE (member_id, attendances_date)`로 한 회원이 같은 날 다른 시간에 다시 출석하는 경우를 막는다.
- **이력 유지** — 외래키 세 개에 `ON DELETE RESTRICT`를 적용했다. 결제나 출석 기록이 있는 회원은 행을 유지하고 `deleted_at`에 탈퇴 일시를 기록할 수 있다.

출석은 회원번호로만 연결한다. 샘플 출석 50건은 모두 해당 회원의 이용 기간 안에 있지만, 외래키만으로는 기간 밖의 출석을 막을 수 없다.

## DBeaver에서 실행하기

로컬 MySQL 서버에 연결하고 SQL 편집기에서 다음 파일을 순서대로 실행한다. 처음 실행할 때는 `boxing_db`에 같은 이름의 테이블이 없는지 확인한다. 데이터베이스·테이블·인덱스를 생성하고 데이터를 조회·입력·수정·삭제할 권한이 필요하다.

| 순서 | 파일 | 실행 내용 |
|---|---|---|
| 1 | [01_schema.sql](01_schema.sql) | `boxing_db`와 테이블 4개, 키와 제약조건 생성 |
| 2 | [02_seed.sql](02_seed.sql) | 부모 테이블부터 데이터 입력 후 행 수 15 / 10 / 25 / 50 확인 |
| 3 | [03_queries.sql](03_queries.sql) | Q01부터 Q15까지 번호별로 실행 |

같은 스키마와 샘플 100행이 이미 준비돼 있다면 1·2단계는 건너뛴다. Q01~Q15를 따로 실행할 때는 먼저 해당 편집기에서 `USE boxing_db;`를 실행한다.

- **Q13·Q14** — 미확정 작업이 없는 연결에서 각 블록을 `START TRANSACTION`부터 마지막 조회까지 순서대로 실행한다. 중간에 커밋하지 않는다. `ROLLBACK` 후 등록번호 1의 만료일은 `2026-11-01`로, 출석번호 1의 건수는 1건으로 돌아온다.
- **Q15** — `CREATE INDEX`는 최초 한 번만 실행한다. MySQL에서 이 문장은 암시적으로 커밋되므로 인덱스가 남는다. 재실행할 때는 생성문을 건너뛰고 [Q15의 생성 전 계획](#인덱스)과 현재 계획을 비교한다.

### 무결성 확인

별도의 로컬 MySQL에서 외래키 검사를 켠 상태로 아래 13건을 시도했다. 모두 예상한 오류로 거부됐으며, 검증 후 각 테이블의 행 수는 15 / 10 / 25 / 50으로 유지됐다.

| 확인한 규칙 | 거부된 변경 | 건수 | MySQL 오류 |
|---|---|---:|---|
| 외래키 | 등록의 회원·상품 번호 또는 출석의 회원 번호를 존재하지 않는 값으로 변경 | 3 | 1452 |
| 삭제 제한 | 연결된 기록이 있는 회원 또는 상품 삭제 | 2 | 1451 |
| 필수 값 | 회원 이름을 `NULL`로 변경 | 1 | 1048 |
| 중복 방지 | 전화번호, 상품명, 회원별 출석일 중복 | 3 | 1062 |
| 값의 범위 | 만료일과 시작일을 같게 설정, 음수 결제액, 음수 정가, 이용 기간 0개월 | 4 | 3819 |
