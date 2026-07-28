-- ========================================================
-- 0. 외래키 제약조건 활성화 (SQLite는 기본적으로 꺼져있을 수 있음)
-- ========================================================
PRAGMA foreign_keys = ON;

-- ========================================================
-- 1. 기존 테이블 삭제 (초기화용 - 외래키 관계 자식 -> 부모 역순 삭제)
-- ========================================================
DROP TABLE IF EXISTS abc_retrospectives;
DROP TABLE IF EXISTS woop_histories;
DROP TABLE IF EXISTS woops;
DROP TABLE IF EXISTS habit_logs;
DROP TABLE IF EXISTS habits;
DROP TABLE IF EXISTS social_accounts;
DROP TABLE IF EXISTS users; 
DROP TABLE IF EXISTS tags;




-- ========================================================
-- 2. users : 사용자 기본 정보 테이블
-- ========================================================
CREATE TABLE users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nickname VARCHAR(50) UNIQUE NOT NULL,
    current_refresh_token VARCHAR(255) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at DATETIME NULL 
);


-- ========================================================
-- 3. social_accounts : 소셜 계정 연결 테이블
-- ========================================================
CREATE TABLE social_accounts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    social_type VARCHAR(20) NOT NULL,
    social_id VARCHAR(255) UNIQUE NOT NULL,
    is_primary BOOLEAN NOT NULL DEFAULT 1,
    linked_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CHECK (social_type IN ('KAKAO', 'NAVER', 'GOOGLE'))
);


-- ========================================================
-- 4. tags : 객관식 항목 사전 정의 테이블
-- ========================================================
CREATE TABLE tags (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    category VARCHAR(20) NOT NULL,
    name VARCHAR(100) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT 1,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (category IN ('OBSTACLE', 'ANTECEDENT', 'BEHAVIOR'))
);


-- ========================================================
-- 5. habits : 사용자가 설정한 습관 테이블
-- ========================================================
CREATE TABLE habits (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    title VARCHAR(200) NOT NULL,
    frequency_type VARCHAR(20) NOT NULL,
    frequency_days VARCHAR(20) NULL,     
    frequency_count INTEGER NULL,
    start_date DATE NOT NULL,
    end_date DATE NULL,                  -- NULL이면 무기한
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at DATETIME NULL,           
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CHECK (frequency_type IN ('DAILY', 'WEEKLY', 'WEEKLY_COUNT', 'CUSTOM')),
    CHECK (status IN ('ACTIVE', 'PAUSED', 'ARCHIVED'))
);


-- ========================================================
-- 6. habit_logs : 습관 성공 여부 기록 테이블
-- ========================================================
CREATE TABLE habit_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    habit_id INTEGER NOT NULL,
    target_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'SCHEDULED',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (habit_id) REFERENCES habits(id) ON DELETE CASCADE,
    CHECK (status IN ('SUCCESS', 'FAIL', 'SKIP', 'SCHEDULED'))
);


-- ========================================================
-- 7. woops : WOOP 기법 데이터 테이블
-- ========================================================
CREATE TABLE woops (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    habit_id INTEGER NOT NULL,
    wish TEXT NOT NULL,
    outcome TEXT NOT NULL,
    obstacle_tag_id INTEGER NULL,
    custom_obstacle_text TEXT NULL,
    plan_action TEXT NOT NULL, 
    version INTEGER NOT NULL DEFAULT 1,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (habit_id) REFERENCES habits(id) ON DELETE CASCADE,
    FOREIGN KEY (obstacle_tag_id) REFERENCES tags(id),
    CHECK (
        (obstacle_tag_id IS NOT NULL AND custom_obstacle_text IS NULL) 
        OR 
        (obstacle_tag_id IS NULL AND custom_obstacle_text IS NOT NULL)
    )
);


-- ========================================================
-- 8. woop_histories : WOOP 변경 이력 테이블
-- ========================================================
CREATE TABLE woop_histories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    woop_id INTEGER NOT NULL,
    habit_id INTEGER NOT NULL,
    wish TEXT NOT NULL,
    outcome TEXT NOT NULL,
    obstacle_tag_id INTEGER NULL,
    custom_obstacle_text TEXT NULL,
    plan_action TEXT NOT NULL,
    version INTEGER NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (woop_id) REFERENCES woops(id) ON DELETE CASCADE,
    FOREIGN KEY (habit_id) REFERENCES habits(id) ON DELETE CASCADE,
    FOREIGN KEY (obstacle_tag_id) REFERENCES tags(id),
    CHECK (
        (obstacle_tag_id IS NOT NULL AND custom_obstacle_text IS NULL) 
        OR 
        (obstacle_tag_id IS NULL AND custom_obstacle_text IS NOT NULL)
    )
);


-- ========================================================
-- 9. abc_retrospectives : ABC 모델 기반 회고 테이블
-- ========================================================
CREATE TABLE abc_retrospectives (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    habit_log_id INTEGER NOT NULL,
    antecedent_tag_id INTEGER NULL,
    custom_antecedent_text TEXT NULL,
    behavior_tag_id INTEGER NULL,
    custom_behavior_text TEXT NULL,
    feedback_text TEXT NULL, 
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (habit_log_id) REFERENCES habit_logs(id) ON DELETE CASCADE,
    FOREIGN KEY (antecedent_tag_id) REFERENCES tags(id),
    FOREIGN KEY (behavior_tag_id) REFERENCES tags(id),
    CHECK (
        (antecedent_tag_id IS NOT NULL AND custom_antecedent_text IS NULL) 
        OR 
        (antecedent_tag_id IS NULL AND custom_antecedent_text IS NOT NULL)
    ),
    CHECK (
        (behavior_tag_id IS NOT NULL AND custom_behavior_text IS NULL) 
        OR 
        (behavior_tag_id IS NULL AND custom_behavior_text IS NOT NULL)
    )
);