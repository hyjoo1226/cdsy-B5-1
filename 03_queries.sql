-- ========== 기존 조회(4개 이상 / WHERE , ORDER BY , LIMIT 포함) ============
-- 1. 특정 유저의 활성화된 습관 목록 조회
SELECT id, title, frequency_type, start_date, created_at
FROM habits 
WHERE user_id = 1 AND status = 'ACTIVE' 
ORDER BY created_at DESC;

-- 2. 특정 날짜의 습관 로그 조회
SELECT id, user_id, habit_id, target_date, status 
FROM habit_logs 
WHERE target_date = '2026-06-11' 
ORDER BY id ASC;

-- 3. 특정 유저의 실패한 습관 로그 중 최근 3개만 조회
SELECT id, habit_id, target_date, status 
FROM habit_logs 
WHERE user_id = 1 AND status = 'FAIL' 
ORDER BY target_date DESC 
LIMIT 3;

-- 4. 특정 장애물 태그 중 활성화된 태그 목록 조회
SELECT id, name 
FROM tags 
WHERE category = 'OBSTACLE' AND is_active = 1 
ORDER BY id ASC;


-- ===== 조인(4개 이상 / INNER JOIN 2개 이상, LEFT JOIN 1개 이상 포함) ===========
-- 5. 특정 유저의 특정 습관에 대한 로그 조회
SELECT 
    l.target_date,
    h.title,
    l.status
FROM habit_logs l
INNER JOIN habits h ON l.habit_id = h.id
WHERE l.user_id = 1 AND l.habit_id = 6;

-- 6. 특정 습관에 대한 WOOP 정보와 장애물 태그명 조회
SELECT 
    w.wish,
    w.outcome,
    t.name AS obstacle_tag_name,
    w.plan_action
FROM woops w
INNER JOIN tags t ON w.obstacle_tag_id = t.id
WHERE w.habit_id = 2;

-- 7. 특정 유저의 습관별 WOOP 정보와 장애물 태그명 조회 (INNER JOIN 사용)
SELECT 
    h.title AS habit_title,
    w.wish,
    w.outcome,
    t.name AS obstacle_tag_name,
    w.plan_action
FROM habits h
INNER JOIN woops w ON h.id = w.habit_id
INNER JOIN tags t ON w.obstacle_tag_id = t.id
WHERE h.user_id = 1;

-- 8. 특정 유저의 습관별 WOOP 정보와 장애물 태그명 조회 (LEFT JOIN 사용 - 습관에 WOOP 정보가 없는 경우도 포함)
SELECT 
    h.title AS habit_title,
    w.wish,
    w.outcome,
    t.name AS obstacle_tag_name,
    w.plan_action
FROM habits h
LEFT JOIN woops w ON h.id = w.habit_id
LEFT JOIN tags t ON w.obstacle_tag_id = t.id
WHERE h.user_id = 1;


-- ======== 집계(3개 이상 / COUNT , SUM , AVG 중 2개 이상 + GROUP BY) ==========
-- 9. 특정 유저의 습관 수행 상태 조회
SELECT 
    status,
    COUNT(*) AS status_count
FROM habit_logs
WHERE user_id = 1
GROUP BY status;

-- 10. 특정 유저의 습관별 성공률 조회
SELECT 
    habit_id,
    AVG(CASE WHEN status = 'SUCCESS' OR status = 'SKIP' THEN 1 ELSE 0 END) * 1.0 AS success_rate
FROM habit_logs
WHERE user_id = 1
GROUP BY habit_id;

-- 11. 유저 별 습관 누적 점수 조회(SUCCESS: 10점, SKIP: 5점, FAIL: 0점)
SELECT 
    user_id,
    SUM(CASE 
            WHEN status = 'SUCCESS' THEN 10 
            WHEN status = 'SKIP' THEN 5 
            ELSE 0 
        END) AS total_score
FROM habit_logs
GROUP BY user_id;


-- =========================== 서브 쿼리(1개 이상) ============================
-- 12. 특정 유저의 특정 습관에 대한 로그 조회
SELECT 
    l.target_date,
    (SELECT h.title FROM habits h WHERE h.id = l.habit_id) AS title,
    l.status
FROM habit_logs l
WHERE l.user_id = 1 AND l.habit_id = 6;


-- ============== 데이터 수정 및 삭제(2개 이상 / UPDATE , DELETE) ===============
-- 13. 유저가 WOOP을 수정할 때
UPDATE woops 
SET 
    custom_obstacle_text = '너무 늦은 시간의 피로 누적',
    plan_action = '알람을 맞추고 밤 10시 전 무조건 시작하기',
    version = version + 1,
    updated_at = CURRENT_TIMESTAMP
WHERE id = 2 AND habit_id = 2;

-- 14. 유저가 특정 습관을 삭제할 때
DELETE FROM habits 
WHERE id = 3 AND user_id = 1;

-- ================ 인덱스(1개 이상 / CREATE INDEX + 적용 이유 1줄) =============
-- 15. 습관 로그 테이블에서 특정 유저의 특정 날짜 로그를 빠르게 조회하기 위해 인덱스 생성(이러한 로그는 빈번하게 사용될 것이라 예상됨)
CREATE INDEX idx_habit_logs_user_date ON habit_logs(user_id, target_date);

-- 인덱스 탐색 확인
EXPLAIN QUERY PLAN
SELECT * 
FROM habit_logs 
WHERE user_id = 1 AND target_date = '2026-06-11';