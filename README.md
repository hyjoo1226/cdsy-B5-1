# cdsy-B5-1

## 프로젝트 개요
도메인에 맞는 테이블 구조를 설계하고, SQL을 통해 데이터를 조작하며 데이터베이스(DB)에 대해 이해하는 것을 목표로 합니다.
<br>
<br>

## 개발 환경
- SQLite
    - PostgreSQL을 사용하려 했으나 관리자 권한 이슈로 설치가 불가능해, 기본으로 내장된 SQLite 사용
- DBeaver
    - DB 조작 GUI 툴
- VSCode
- Figma
<br>
<br>

## 산출물
### 1. 도메인
[ 습관 개선 애플리케이션 ]
- 심리학 기법을 적용했을 때 습관 개선 효과가 있는지 테스트할 MVP 모델을 제작합니다.

- 타겟: 적당한 성과 이후 정체기를 버티지 못하는 유저, 작은 실패에도 쉽게 습관을 포기하는 유저

- 기능 1: WOOP 기법
    - 단순히 목표를 설정하는 것을 넘어, 달성 과정에서 생길 수 있는 장애 요소와 해결 방안까지 구체화
    - Wish(소망): 이루고 싶은 구체적인 목표
    - Outcome(결과): 목표 달성 시 얻게 되는 가치나 감정
    - Obstacle(장애물): 목표 달성을 방해할 가장 큰 장애물
    - Plan(계획): 장애물이 나타났을 때(If) 수행할 구체적인 대처 행동(Then)

- 기능 2: ABC 모델 기반 실패 회고
    - 습관을 지키지 못했을 때 인지행동치료 관점에서 실패 원인을 분석하고 긍정적으로 재해석
    - Antecedent(선행 사건): 습관을 방해한 방아쇠가 된 사건 및 환경
    - Behavior/Belief(행동/생각): 그 상황에서 유저가 한 생각이나 행동
    - Consequence(결과): 실패를 '스스로를 알아가는 데이터'로 재해석

- 기능 3: 메타인지 대시보드
    - 초기 계획(WOOP)과 회고를 통해 쌓인 데이터(ABC)를 비교 분석하여, 유저 스스로 자신의 행동 패턴을 객관적으로 인지하도록 도움

- 참고 자료
    - Intervention effects of information and self-regulation on eating fruits and vegetables over two years (2010)
    - Ecological Momentary Assessment (2008)
    - The Behavioral Intervention Technology Model: An Integrated Conceptual and Technological Framework for eHealth and mHealth Interventions (2014)


### 2. 와이어프레임

### 3. DB 명세서
- `users` : 사용자 기본 정보
    - **id** : 기본키  (`PK` / `int` / `auto_increment`)
    - **nickname**: 사용자 닉네임 (`unique` /`varchar(50)`)
    - **current_refresh_token**: jwt 리프레시 토큰(`null` / `varchar(255)`)
    - **created_at**: 생성 시간 (`datetime`)
    - **updated_at**: 갱신 시간 (`datetime`)
    - **deleted_at**: 삭제 시간(현재 시간 + 24시간) (`datetime`)

- `social_accounts` : 소셜 계정 연결(인증)
    - **id** : 기본키  (`PK` / `int` / `auto_increment`)
    - **user_id:**  유저 id (`FK` / `int` )
    - **social_type**: 소셜 플랫폼 종류 (`varchar(20)`)
        - KAKAO, NAVER, GOOGLE
    - **social_id**: 해당 소셜 플랫폼에서 사용자에게 부여한 고유 식별자 (`unique` / `varchar(255)`)
    - **is_primary**: 최초 가입 시 사용된 계정인지 여부 (`boolean`)
    - **linked_at**: 소셜 계정 연결 일시 (`datetime`)

- `habits` : 사용자가 설정한 습관
    - **id** : 기본키  (`PK` / `int` / `auto_increment`)
    - **user_id:**  유저 id (`FK` / `int` )
    - **title**: 습관명(`varchar(200)`)
    - **frequency_type**: 주기(`varchar(20)`)
        - DAILY(매일), WEEKLY(요일 선택), WEEKLY_COUNT(주 몇회), CUSTOM(직접 설정)
    - **frequency_days**: 요일 선택(`null` /`varchar(20)`)
        - 1, 2, 3, 4, 5, 6, 7 숫자로 요일 표기
    - **frequency_count**: 주당 횟수(`null` /`int`)
    - **start_date:** 시작일  (`date`)
    - **end_date:** 종료일  (`null / date`)
        - null이면 무기한
    - **status**: 상태(`varchar(20)`)
        - ACTIVE(활성화), PAUSED(중지), ARCHIVED(완료)
    - **created_at**: 생성 시간 (`datetime`)
    - **updated_at**: 갱신 시간 (`datetime`)
    - **deleted_at**: 삭제 시간 (`datetime`)
        - 습관 삭제 시 실제 데이터는 남겨두고, 값만 추가해두기
        - 습관 목록을 불러올때는 deleted_at이 NULL인 값만 보여주기
        
- `habit_logs` : 습관 성공 여부 기록
    - **id** : 기본키  (`PK` / `int` / `auto_increment`)
    - **user_id:**  유저 id (`FK` / `int` )
    - **habit_id:**  습관 id (`FK` / `int` )
    - **target_date**: 목표 날짜(`date`)
    - **status**: 달성 여부(`varchar(20)`)
        - SUCCESS(성공), FAIL(실패), SKIP(의도적인 건너뛰기, 예외처리), SCHEDULED(예정)
            - SCHEDULED: 습관 기록 미체크 하루 지날 시 자동 FAIL 처리
    - **created_at**: 생성 시간 (`datetime`)

- `woops` : WOOP(소망-결과-장애물-계획) 기법, 습관 생성 시 필수로 작성
    - **id** : 기본키  (`PK` / `int` / `auto_increment`)
    - **habit_id:**  습관 id (`FK` / `int` )
    - **wish**: 소망(목표) (`text`)
    - **outcome**: 결과(기대하는 긍정적 결과) (`text`)
    - **obstacle_tag_id**: 예상되는 가장 큰 장애물(`FK` / `null` / `int`)
    - **custom_obstacle_text**: 장애물 직접 입력 (`null / text`)
        - 둘 다 null인 상황 방지하기 위해 CHECK 제약 조건 추가해야 함
    - **plan_Action**: If-Then(그 장애물이 나타났을 때 어떻게 행동할 것인지) 대처 계획 (`text`)
    - **version**: woop 현재 버전 (`int`)
    - **created_at**: 생성 시간 (`datetime`)
    - **updated_at**: 갱신 시간 (`datetime`)
    
- `woop_histories` : WOOP 변경 이력
    - **id** : 기본키  (`PK` / `int` / `auto_increment`)
    - **woop_id:**  woop id (`FK` / `int` )
    - **habit_id:**  습관 id (`FK` / `int` )
    - **wish**: 소망(목표) (`text`)
    - **outcome**: 결과(기대하는 긍정적 결과) (`text`)
    - **obstacle_tag_id**: 예상되는 가장 큰 장애물(`FK` / `int`)
    - **custom_obstacle_text**: 장애물 직접 입력 (`null / text`)
    - **plan_action**: If-Then(그 장애물이 나타났을 때 어떻게 행동할 것인지) 대처 계획 (`text`)
    - **version**: woop 버전 (`int`)
    - **created_at**: 생성 시간 (`datetime`)

- `abc_retrospectives` : ABC(선행사건 - 행동/생각 - 결과) 모델 기반 회고, 습관 fail 시 생성
    - **id** : 기본키  (`PK` / `int` / `auto_increment`)
    - **habit_log_id:**  습관 로그 id (`FK` / `int` )
    - **antecedent_tag_id**: 실패하게 된 선행 사건(`FK` / `null` / `int)`
    - **custom_antecedent_text**: 선행 사건 직접 입력 (`null / text`)
        - 둘 다 null인 상황 방지하기 위해 CHECK 제약 조건 추가해야 함
    - **behavior_tag_id**: 실패 후 든 생각(`FK` / `null` / `int)`
    - **custom_behavior_text**: 생각 직접 입력 (`null / text`)
        - 둘 다 null인 상황 방지하기 위해 CHECK 제약 조건 추가해야 함
    - **feedback_text**: A(선행사건), B(행동/생각)를 바탕으로 분석한 통계 및 피드백 (`null / text`)
        - 일단은 조건부템플릿 분기처리, 이후 LLM 도입
    - **created_at**: 생성 시간 (`datetime`)
    - **updated_at**: 갱신 시간 (`datetime`)

- `tags` : 서술형 작성을 줄이기 위해 사전 정의해 둔 객관식 항목
    - **id** : 기본키  (`PK` / `int` / `auto_increment`)
    - **category:**  태그 카테고리 (`varchar(20)` )
        - OBSTACLE(장애물), ANTECEDENT(선행 사건/핑계), BEHAVIOR(행동/생각)
    - **name**: 태그명(`varchar(100)`)
        - 체력 방전, 스마트폰, 완벽주의 등
        - 직접입력으로 많이 작성된 항목들 지속적으로 업데이트
    - **is_active**: 활성화 여부(`boolean`)
    - **created_at**: 생성 시간 (`datetime`)

### 4. ERD