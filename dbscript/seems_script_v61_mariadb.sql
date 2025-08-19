-- MariaDB용 SEEMS 데이터베이스 스크립트
-- 기존 Oracle 스크립트를 MariaDB 문법에 맞게 변환
-- 파일명: seems_script_v54_mariadb.sql

-- 데이터베이스 생성
CREATE DATABASE IF NOT EXISTS seems CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE seems;

-- 시퀀스 드롭 (MariaDB는 AUTO_INCREMENT 사용하므로 시퀀스 불필요)
-- Oracle의 시퀀스는 MariaDB에서 AUTO_INCREMENT로 대체됨

-- 테이블 드롭 (외래키 참조 순서 고려)

-- 자식 테이블들 먼저 삭제 (외래키 참조 순서 고려)
DROP TABLE IF EXISTS TB_DAILY_MESSAGES;
DROP TABLE IF EXISTS TB_USER_KEYWORDS;
DROP TABLE IF EXISTS TB_QUEST_ACTIVITIES;
DROP TABLE IF EXISTS TB_QUEST_STEPS;  -- TB_QUEST를 참조하므로 먼저 삭제
DROP TABLE IF EXISTS TB_QUEST;        -- TB_QUEST_STEPS 삭제 후 삭제
DROP TABLE IF EXISTS TB_CONTENTS;
DROP TABLE IF EXISTS TB_USER_ANALYSIS_SUMMARY;
DROP TABLE IF EXISTS TB_PERSONALITY_ANSWERS;
DROP TABLE IF EXISTS TB_PSYCHOLOGICAL_IMAGE_ANSWERS;
DROP TABLE IF EXISTS TB_SIMULATION_CHOICES;
DROP TABLE IF EXISTS TB_SIMULATION_RESULTS;
DROP TABLE IF EXISTS TB_PERSONALITY_RESULTS;
DROP TABLE IF EXISTS TB_PSYCHOLOGICAL_IMAGE_RESULTS;
DROP TABLE IF EXISTS TB_COUNSELING_MESSAGES;  -- TB_COUNSELING_SESSIONS를 참조하므로 먼저 삭제
DROP TABLE IF EXISTS TB_COUNSELING_ANALYSIS_SUMMARIES;  -- TB_COUNSELING_SESSIONS를 참조하므로 먼저 삭제
DROP TABLE IF EXISTS TB_SIMULATION_SETTINGS;
DROP TABLE IF EXISTS TB_SIMULATION_QUESTIONS;
DROP TABLE IF EXISTS TB_EMOTION_LOGS;
DROP TABLE IF EXISTS TB_COUNSELING_SESSIONS;  -- 자식 테이블들 삭제 후 삭제
DROP TABLE IF EXISTS TB_LOGIN_HISTORY;
DROP TABLE IF EXISTS TB_USER_SOCIAL_LOGIN;
DROP TABLE IF EXISTS TB_USER_FACE_LOGIN;
DROP TABLE IF EXISTS TB_COMMENTS;  -- TB_INQUIRIES를 참조하므로 먼저 삭제
DROP TABLE IF EXISTS TB_INQUIRIES;  -- 자식 테이블 삭제 후 삭제
DROP TABLE IF EXISTS TB_SYSTEM_LOGS;
DROP TABLE IF EXISTS TB_PSYCHOLOGICAL_SCALE_ANSWERS;  -- TB_COMMON_QUESTIONS를 참조하므로 먼저 삭제
DROP TABLE IF EXISTS TB_COMMON_QUESTIONS;
DROP TABLE IF EXISTS TB_USER_REWARDS;
DROP TABLE IF EXISTS TB_QUEST_REWARDS;
DROP TABLE IF EXISTS TB_USER_POINTS;
DROP TABLE IF EXISTS TB_SIMULATION_SCENARIOS;
DROP TABLE IF EXISTS TB_NOTICES;
DROP TABLE IF EXISTS TB_EMOTION_QUEST_RECOMM;  -- TB_EMOTIONS를 참조하므로 먼저 삭제
DROP TABLE IF EXISTS TB_EMOTION_CONTENT_RECOMM;  -- TB_EMOTIONS를 참조하므로 먼저 삭제
DROP TABLE IF EXISTS TB_EMOTIONS;              -- 자식 테이블들 삭제 후 삭제
DROP TABLE IF EXISTS TB_GUIDANCE_TYPES;
DROP TABLE IF EXISTS TB_REFRESH_TOKENS;
DROP TABLE IF EXISTS TB_QUEST_RECOMMENDATIONS;
DROP TABLE IF EXISTS TB_USER_QUEST_STATS;
DROP TABLE IF EXISTS TB_PSYCHOLOGICAL_SCALE_RESULTS;
DROP TABLE IF EXISTS TB_PERSONALITY_TEST_ANSWERS;
DROP TABLE IF EXISTS TB_PSYCHOLOGICAL_TEST_ANSWERS;
DROP TABLE IF EXISTS TB_PERSONALITY_ANALYSIS;
DROP TABLE IF EXISTS TB_PSYCHOLOGICAL_ANALYSIS;
DROP TABLE IF EXISTS TB_TEST_QUESTIONS;
DROP TABLE IF EXISTS TB_SIMULATION_USER_RESULTS;
DROP TABLE IF EXISTS TB_CONTENT_RECOMMENDATIONS;
DROP TABLE IF EXISTS TB_PERSONALITY_TESTS;
DROP TABLE IF EXISTS TB_PSYCHOLOGICAL_TESTS;
DROP TABLE IF EXISTS TB_ANALYSIS_TYPES;
DROP TABLE IF EXISTS TB_USER_CARD_HISTORY;  -- TB_PSYCHOLOGY_CARD를 참조하므로 먼저 삭제
DROP TABLE IF EXISTS TB_USER_CARD_DESIGN;
DROP TABLE IF EXISTS TB_PSYCHOLOGY_CARD;    -- 자식 테이블들 삭제 후 삭제

-- 마지막에 부모 테이블 삭제
DROP TABLE IF EXISTS TB_USERS;

-- 테이블 생성

-- 1. TB_USERS
CREATE TABLE TB_USERS (
                          USER_ID VARCHAR(255) PRIMARY KEY,
                          PHONE VARCHAR(100),
                          USER_PWD VARCHAR(255),
                          USERNAME VARCHAR(50) NOT NULL,
                          PROFILE_IMAGE VARCHAR(500), -- 프로필 사진 (페이스 로그인과 별도)
                          EMAIL VARCHAR(100), -- 이메일 (선택사항으로 변경)
                          FACE_LOGIN_ENABLED TINYINT(1) DEFAULT 0, -- 페이스 로그인 활성화 여부
                          CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                          UPDATED_AT TIMESTAMP NULL ON UPDATE CURRENT_TIMESTAMP,
                          STATUS TINYINT(1) DEFAULT 1 NOT NULL,
                          ADMIN_YN CHAR(1) DEFAULT 'N',

                          CONSTRAINT CHK_TB_USERS_STATUS CHECK (STATUS IN (1, 0, 2)),
                          CONSTRAINT CHK_ADMIN_YN CHECK (ADMIN_YN IN ('Y', 'N')),
                          CONSTRAINT CHK_FACE_LOGIN_ENABLED CHECK (FACE_LOGIN_ENABLED IN (1, 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. TB_REFRESH_TOKENS
CREATE TABLE TB_REFRESH_TOKENS (
                                   ID VARCHAR(36) PRIMARY KEY,
                                   USER_ID VARCHAR(255) NOT NULL,
                                   TOKEN_VALUE VARCHAR(255) NOT NULL UNIQUE,
                                   CONSTRAINT FK_RT_USER_ID FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. TB_USER_SOCIAL_LOGIN
CREATE TABLE TB_USER_SOCIAL_LOGIN (
                                      SOCIAL_LOGIN_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                      USER_ID VARCHAR(255) NOT NULL,
                                      PROVIDER VARCHAR(50) NOT NULL,
                                      SOCIAL_ID VARCHAR(100) NOT NULL,
                                      LINKED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                      SOCIAL_EMAIL VARCHAR(100),

                                      CONSTRAINT FK_SOCIAL_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID),
                                      CONSTRAINT UK_SOCIAL_PROVIDER_ID UNIQUE (PROVIDER, SOCIAL_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. TB_USER_FACE_LOGIN
CREATE TABLE TB_USER_FACE_LOGIN (
                                    FACE_LOGIN_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                    USER_ID VARCHAR(255) NOT NULL,
                                    FACE_ID_HASH VARCHAR(255) NOT NULL,
                                    FACE_IMAGE_PATH VARCHAR(500),
                                    FACE_NAME VARCHAR(100),
                                    REGISTERED_AT DATE DEFAULT (CURRENT_DATE) NOT NULL,
                                    LAST_USED_AT DATE,
                                    IS_ACTIVE TINYINT(1) DEFAULT 1 NOT NULL,
                                    CREATED_BY VARCHAR(255),

                                    CONSTRAINT FK_FACE_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE,
                                    CONSTRAINT CHK_FACE_ACTIVE CHECK (IS_ACTIVE IN (1, 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. TB_LOGIN_HISTORY
CREATE TABLE TB_LOGIN_HISTORY (
                                  LOGIN_HISTORY_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                  USER_ID VARCHAR(255) NOT NULL,
                                  LOGIN_TIME TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                  LOGOUT_TIME TIMESTAMP NULL,
                                  IP_ADDRESS VARCHAR(45),
                                  USER_AGENT VARCHAR(255),
                                  LOGIN_RESULT VARCHAR(20) NOT NULL,
                                  CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,

                                  CONSTRAINT FK_LOGIN_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. TB_EMOTIONS
CREATE TABLE TB_EMOTIONS (
                             EMOTION_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                             EMOTION_NAME VARCHAR(50) NOT NULL,
                             DESCRIPTION VARCHAR(255),
                             CONSTRAINT UK_EMOTION_NAME UNIQUE (EMOTION_NAME)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. TB_GUIDANCE_TYPES
CREATE TABLE TB_GUIDANCE_TYPES (
                                   GUIDANCE_TYPE_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                   GUIDANCE_TYPE_NAME VARCHAR(100) NOT NULL,
                                   DESCRIPTION VARCHAR(255),

                                   CONSTRAINT UK_GUIDANCE_TYPE_NAME UNIQUE (GUIDANCE_TYPE_NAME)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. TB_COUNSELING_SESSIONS
CREATE TABLE TB_COUNSELING_SESSIONS (
                                        SESSION_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                        USER_ID VARCHAR(255) NOT NULL,
                                        TOPIC VARCHAR(100) NOT NULL,
                                        METHOD VARCHAR(10) NOT NULL,
                                        START_TIME DATE NOT NULL,
                                        END_TIME DATE,
                                        CREATED_AT DATE DEFAULT (CURRENT_DATE) NOT NULL,

                                        CONSTRAINT FK_COUNSELING_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE,
                                        CONSTRAINT CHK_COUNSELING_METHOD CHECK (METHOD IN ('TEXT', 'VOICE'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. TB_COUNSELING_MESSAGES
CREATE TABLE TB_COUNSELING_MESSAGES (
                                        MESSAGE_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                        SESSION_ID BIGINT NOT NULL,
                                        SENDER VARCHAR(50) NOT NULL,
                                        MESSAGE_TYPE VARCHAR(10) DEFAULT 'TEXT' CHECK (MESSAGE_TYPE IN ('TEXT', 'VOICE', 'IMAGE')),
                                        MESSAGE_CONTENT VARCHAR(2000),
                                        IMAGE_FILE_PATH VARCHAR(255),
                                        MESSAGE_TIME DATE NOT NULL,
                                        CREATED_AT DATE DEFAULT (CURRENT_DATE) NOT NULL,

                                        CONSTRAINT FK_MESSAGE_SESSION FOREIGN KEY (SESSION_ID) REFERENCES TB_COUNSELING_SESSIONS(SESSION_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 10. TB_COUNSELING_ANALYSIS_SUMMARIES
CREATE TABLE TB_COUNSELING_ANALYSIS_SUMMARIES (
                                                  SUMMARY_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                                  SESSION_ID BIGINT NOT NULL,
                                                  SUMMARY_TYPE VARCHAR(20) NOT NULL CHECK (SUMMARY_TYPE IN ('TEXT', 'VOICE')),
                                                  GUIDANCE_TYPE_ID BIGINT NOT NULL,
                                                  SUMMARY_CONTENT VARCHAR(2000) NOT NULL,
                                                  CREATED_AT DATE DEFAULT (CURRENT_DATE) NOT NULL,

                                                  CONSTRAINT FK_SUMMARY_SESSION FOREIGN KEY (SESSION_ID) REFERENCES TB_COUNSELING_SESSIONS(SESSION_ID) ON DELETE CASCADE,
                                                  CONSTRAINT FK_SUMMARY_GUIDANCE_TYPE FOREIGN KEY (GUIDANCE_TYPE_ID) REFERENCES TB_GUIDANCE_TYPES(GUIDANCE_TYPE_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 11. TB_EMOTION_LOGS
CREATE TABLE TB_EMOTION_LOGS (
                                 EMOTION_LOG_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                 USER_ID VARCHAR(255) NOT NULL,
                                 EMOTION_ID BIGINT NOT NULL,
                                 TEXT_CONTENT VARCHAR(2000),
                                 CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                 UPDATED_AT TIMESTAMP NULL ON UPDATE CURRENT_TIMESTAMP,
                                 CONSTRAINT FK_EMOTION_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE,
                                 CONSTRAINT FK_EMOTION_EMOTION FOREIGN KEY (EMOTION_ID) REFERENCES TB_EMOTIONS(EMOTION_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 12. TB_TEST_QUESTIONS
CREATE TABLE TB_TEST_QUESTIONS (
                                   QUESTION_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                   QUESTION_TEXT TEXT NOT NULL,
                                   QUESTION_TYPE VARCHAR(50) NOT NULL, -- 'PERSONALITY', 'PSYCHOLOGICAL', 'EMOTION'
                                   OPTIONS JSON, -- JSON 형태로 선택지 저장
                                   CORRECT_ANSWER VARCHAR(255),
                                   CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 13. TB_PERSONALITY_TEST_ANSWERS
CREATE TABLE TB_PERSONALITY_TEST_ANSWERS (
                                             ANSWER_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                             USER_ID VARCHAR(255) NOT NULL,
                                             QUESTION_ID BIGINT NOT NULL,
                                             SELECTED_ANSWER VARCHAR(255) NOT NULL,
                                             ANSWER_TIME TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,

                                             CONSTRAINT FK_PERSONALITY_ANSWER_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID),
                                             CONSTRAINT FK_PERSONALITY_ANSWER_QUESTION FOREIGN KEY (QUESTION_ID) REFERENCES TB_TEST_QUESTIONS(QUESTION_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 14. TB_PERSONALITY_ANALYSIS
CREATE TABLE TB_PERSONALITY_ANALYSIS (
                                         PERSONALITY_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                         USER_ID VARCHAR(255) NOT NULL,
                                         ANALYSIS_RESULT TEXT NOT NULL,
                                         PERSONALITY_TYPE VARCHAR(100),
                                         CONFIDENCE_SCORE DECIMAL(5,2),
                                         CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,

                                         CONSTRAINT FK_PERSONALITY_ANALYSIS_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 15. TB_PSYCHOLOGICAL_TEST_ANSWERS
CREATE TABLE TB_PSYCHOLOGICAL_TEST_ANSWERS (
                                               ANSWER_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                               USER_ID VARCHAR(255) NOT NULL,
                                               QUESTION_ID BIGINT NOT NULL,
                                               SELECTED_ANSWER VARCHAR(255) NOT NULL,
                                               ANSWER_TIME TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,

                                               CONSTRAINT FK_PSYCHOLOGICAL_ANSWER_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID),
                                               CONSTRAINT FK_PSYCHOLOGICAL_ANSWER_QUESTION FOREIGN KEY (QUESTION_ID) REFERENCES TB_TEST_QUESTIONS(QUESTION_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 16. TB_PSYCHOLOGICAL_ANALYSIS
CREATE TABLE TB_PSYCHOLOGICAL_ANALYSIS (
                                           PSYCHO_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                           USER_ID VARCHAR(255) NOT NULL,
                                           ANALYSIS_RESULT TEXT NOT NULL,
                                           PSYCHOLOGICAL_STATE VARCHAR(100),
                                           RISK_LEVEL VARCHAR(20), -- 'LOW', 'MEDIUM', 'HIGH'
                                           RECOMMENDATIONS TEXT,
                                           CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,

                                           CONSTRAINT FK_PSYCHOLOGICAL_ANALYSIS_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;



-- 18. TB_QUEST
CREATE TABLE TB_QUEST (
                          QUEST_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                          USER_ID VARCHAR(255) NOT NULL,
                          QUEST_NAME VARCHAR(200) NOT NULL,
                          QUEST_POINTS INT DEFAULT 5,
                          IS_COMPLETED TINYINT(1) DEFAULT 0 NOT NULL CHECK (IS_COMPLETED IN (0,1)),
                          CREATED_AT DATE DEFAULT (CURRENT_DATE) NOT NULL,
                          CONSTRAINT FK_QUEST_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 19. TB_QUEST_RECOMMENDATIONS
CREATE TABLE TB_QUEST_RECOMMENDATIONS (
                                          RECOMMEND_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                          TITLE VARCHAR(100) NOT NULL,
                                          DESCRIPTION VARCHAR(1000),
                                          DURATION INT,
                                          REWARD INT,
                                          CREATED_AT DATE DEFAULT (CURRENT_DATE)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;



-- 21. TB_SIMULATION_SCENARIOS
CREATE TABLE TB_SIMULATION_SCENARIOS (
                                         SCENARIO_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                         SCENARIO_TITLE VARCHAR(200) NOT NULL,
                                         SCENARIO_DESCRIPTION TEXT,
                                         SCENARIO_TYPE VARCHAR(50) NOT NULL, -- 'STRESS', 'CONFLICT', 'DECISION'
                                         DIFFICULTY_LEVEL TINYINT DEFAULT 1,
                                         CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 22. TB_SIMULATION_SETTINGS
CREATE TABLE TB_SIMULATION_SETTINGS (
                                        SETTING_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                        USER_ID VARCHAR(255) NOT NULL,
                                        SESSION_ID BIGINT,
                                        STATUS VARCHAR(20) DEFAULT 'IN_PROGRESS' NOT NULL CHECK (STATUS IN ('IN_PROGRESS', 'COMPLETED', 'CANCELLED')),
                                        CREATED_AT DATE DEFAULT (CURRENT_DATE) NOT NULL,
                                        CONSTRAINT FK_SIMULATION_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE,
                                        CONSTRAINT FK_SIMULATION_SESSION FOREIGN KEY (SESSION_ID) REFERENCES TB_COUNSELING_SESSIONS(SESSION_ID) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 23. TB_SIMULATION_QUESTIONS
CREATE TABLE TB_SIMULATION_QUESTIONS (
                                         QUESTION_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                         SCENARIO_ID BIGINT NOT NULL,
                                         QUESTION_TEXT TEXT NOT NULL,
                                         QUESTION_ORDER INT NOT NULL,
                                         CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,

                                         CONSTRAINT FK_SIMULATION_QUESTION_SCENARIO FOREIGN KEY (SCENARIO_ID) REFERENCES TB_SIMULATION_SCENARIOS(SCENARIO_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 24. TB_SIMULATION_CHOICES
CREATE TABLE TB_SIMULATION_CHOICES (
                                       CHOICE_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                       SETTING_ID BIGINT NOT NULL,
                                       QUESTION_NUMBER INT NOT NULL,
                                       CHOICE_TEXT VARCHAR(255) NOT NULL,
                                       SELECTED_TRAIT VARCHAR(200),
                                       CONSTRAINT FK_SIM_CHOICES_SETTINGS FOREIGN KEY (SETTING_ID)
                                           REFERENCES TB_SIMULATION_SETTINGS (SETTING_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 25. TB_SIMULATION_RESULTS
CREATE TABLE TB_SIMULATION_RESULTS (
                                       RESULT_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                       USER_ID VARCHAR(255) NOT NULL,
                                       SCENARIO_ID BIGINT NOT NULL,
                                       SELECTED_CHOICES JSON, -- JSON 형태로 선택된 답변들 저장
                                       RESULT_SCORE INT DEFAULT 0,
                                       RESULT_FEEDBACK TEXT,
                                       COMPLETED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,

                                       CONSTRAINT FK_SIMULATION_RESULT_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID),
                                       CONSTRAINT FK_SIMULATION_RESULT_SCENARIO FOREIGN KEY (SCENARIO_ID) REFERENCES TB_SIMULATION_SCENARIOS(SCENARIO_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 26. TB_NOTICES
CREATE TABLE TB_NOTICES (
                            NOTICE_NO BIGINT AUTO_INCREMENT PRIMARY KEY,
                            TITLE VARCHAR(100) NOT NULL,
                            USER_ID VARCHAR(255) NOT NULL,
                            CONTENT VARCHAR(2000) NOT NULL,
                            READCOUNT BIGINT DEFAULT 0,
                            ORIGINAL_FILEPATH VARCHAR(2000),
                            RENAME_FILEPATH VARCHAR(2000),
                            IMPORTANCE CHAR(1) DEFAULT 'N' NOT NULL,
                            IMP_END_DATE DATE,
                            NOTICE_DATE DATE DEFAULT (CURRENT_DATE) NOT NULL,
                            CONSTRAINT FK_NOTICE_USER_ID FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 27. TB_INQUIRIES
CREATE TABLE TB_INQUIRIES (
                              INQUIRY_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                              USER_ID VARCHAR(255) NOT NULL,
                              TITLE VARCHAR(100) NOT NULL,
                              CATEGORY VARCHAR(100) NOT NULL,
                              CONTENT VARCHAR(2000) NOT NULL,
                              STATUS VARCHAR(20) DEFAULT 'PENDING' NOT NULL,
                              CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                              LAST_ACTIVITY_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

                              CONSTRAINT FK_INQUIRY_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID),
                              CONSTRAINT CHK_INQUIRY_STATUS CHECK (STATUS IN ('PENDING', 'ANSWERED', 'CLOSED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 28. TB_COMMENTS
CREATE TABLE TB_COMMENTS (
                             COMMENT_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                             INQUIRY_ID BIGINT,
                             USER_ID VARCHAR(255),
                             CONTENT VARCHAR(2000) NOT NULL,
                             CREATED_AT DATE DEFAULT (CURRENT_DATE),
                             CONSTRAINT FK_COMMENT_USER_ID FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE,
                             CONSTRAINT FK_COMMENT_INQUIRY FOREIGN KEY (INQUIRY_ID) REFERENCES TB_INQUIRIES(INQUIRY_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 29. TB_SYSTEM_LOGS
CREATE TABLE TB_SYSTEM_LOGS (
                                LOG_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                USER_ID VARCHAR(255) NULL,
                                ACTION VARCHAR(100) NOT NULL,
                                SEVERITY VARCHAR(20) DEFAULT 'INFO', -- 'INFO', 'WARN', 'ERROR'
                                BEFORE_DATA TEXT,
                                AFTER_DATA TEXT,
                                CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,

                                CONSTRAINT FK_SYSTEM_LOG_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 30. TB_PSYCHOLOGICAL_SCALE_ANSWERS (이동됨 - TB_COMMON_QUESTIONS 이후로)

-- 32. TB_PSYCHOLOGICAL_SCALE_RESULTS
CREATE TABLE TB_PSYCHOLOGICAL_SCALE_RESULTS (
                                                RESULT_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                                USER_ID VARCHAR(255) NOT NULL,
                                                TEST_CATEGORY VARCHAR(50) NOT NULL,
                                                TOTAL_SCORE DECIMAL(10,2) NOT NULL,
                                                INTERPRETATION LONGTEXT,
                                                RISK_LEVEL VARCHAR(50),
                                                SUGGESTIONS LONGTEXT,
                                                CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                                TEST_TYPE VARCHAR(100) DEFAULT 'PSYCHOLOGICAL_SCALE',
                                                CONSTRAINT FK_PSY_SCALE_RES_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 33. TB_PERSONALITY_TESTS
CREATE TABLE TB_PERSONALITY_TESTS (
                                      PERSONALITY_TEST_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                      TEST_NAME VARCHAR(100) NOT NULL,
                                      TEST_DESCRIPTION TEXT,
                                      TEST_VERSION VARCHAR(20) DEFAULT '1.0',
                                      CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 34. TB_PSYCHOLOGICAL_TESTS
CREATE TABLE TB_PSYCHOLOGICAL_TESTS (
                                        PSYCHO_TEST_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                        TEST_NAME VARCHAR(100) NOT NULL,
                                        TEST_DESCRIPTION TEXT,
                                        TEST_VERSION VARCHAR(20) DEFAULT '1.0',
                                        CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 35. TB_ANALYSIS_TYPES
CREATE TABLE TB_ANALYSIS_TYPES (
                                   ANALYSIS_TYPE_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                   TYPE_NAME VARCHAR(100) NOT NULL UNIQUE,
                                   TYPE_DESCRIPTION TEXT,
                                   CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 36. TB_CONTENT_RECOMMENDATIONS
CREATE TABLE TB_CONTENT_RECOMMENDATIONS (
                                            CONTENT_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                            YOUTUBE_ID VARCHAR(20) NOT NULL UNIQUE,
                                            THEME VARCHAR(50),
                                            TITLE VARCHAR(200),
                                            DESCRIPTION VARCHAR(2000),
                                            THUMBNAIL_URL VARCHAR(500),
                                            DURATION VARCHAR(10),
                                            VIEW_COUNT BIGINT,
                                            PUBLISHED_AT DATE,
                                            IS_ACTIVE TINYINT(1) DEFAULT 1,
                                            CREATED_AT DATE DEFAULT (CURRENT_DATE),
                                            UPDATED_AT DATE DEFAULT (CURRENT_DATE)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 37. TB_QUEST_REWARDS
CREATE TABLE TB_QUEST_REWARDS (
                                  REWARD_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                  QUEST_NAME VARCHAR(100) NOT NULL,
                                  REQUIRED_POINTS BIGINT NOT NULL,
                                  REWARD_RARITY VARCHAR(20) NOT NULL,
                                  TITLE_REWARD VARCHAR(50),
                                  DESCRIPTION VARCHAR(1000),
                                  IMAGE_PATH VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 샘플 데이터
INSERT INTO TB_QUEST_REWARDS VALUES (1, '첫 마음 다짐', 100, '레어', '정신력 수련생', '마음의 기초를 다지는 첫걸음', '/images/badge/badge_1.png');
INSERT INTO TB_QUEST_REWARDS VALUES (2, '감정 일기', 200, '레어', '감정의 기록자', '자신의 감정을 기록하는 따뜻한 마음', '/images/badge/badge_2.png');
INSERT INTO TB_QUEST_REWARDS VALUES (3, '자기 이해', 300, '에픽', '내면의 탐구자', '자신의 내면을 깊이 탐구한 자에게', '/images/badge/badge_3.png');
INSERT INTO TB_QUEST_REWARDS VALUES (4, '스트레스 관리', 400, '에픽', '평온의 수호자', '마음의 평온을 지키는 강인한 영혼', '/images/badge/badge_4.png');
INSERT INTO TB_QUEST_REWARDS VALUES (5, '깊은 대화', 600, '유니크', '마음의 대화술사', '진정한 대화로 마음을 나누는 자에게', '/images/badge/badge_5.png');
INSERT INTO TB_QUEST_REWARDS VALUES (6, '긍정의 습관', 700, '유니크', '희망의 전파자', '긍정의 에너지를 퍼뜨리는 빛나는 존재', '/images/badge/badge_6.png');
INSERT INTO TB_QUEST_REWARDS VALUES (7, '자아 성장', 800, '레전더리', '성장의 마스터', '끊임없는 성장으로 빛나는 별과 같은 당신', '/images/badge/badge_7.png');
INSERT INTO TB_QUEST_REWARDS VALUES (8, '마음의 여정', 1000, '레전더리', '영혼의 길잡이', '마음의 여정을 이끄는 위대한 길잡이', '/images/badge/badge_8.png');
INSERT INTO TB_QUEST_REWARDS VALUES (9, '심리학 마스터', 1200, '플래티넘', '심리학의 현자', '심리학의 깊은 지식을 가진 현명한 자', '/images/badge/badge_9.png');
INSERT INTO TB_QUEST_REWARDS VALUES (10, '치유의 달인', 1500, '플래티넘', '치유의 대가', '마음의 상처를 치유하는 대가', '/images/badge/badge_10.png');



-- 38. TB_USER_REWARDS
CREATE TABLE TB_USER_REWARDS (
                                 USER_REWARD_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                 USER_ID VARCHAR(255) NOT NULL,
                                 REWARD_ID BIGINT NOT NULL,
                                 ACQUIRED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                                 IS_APPLIED TINYINT(1) DEFAULT 0,
                                 IS_EQUIPPED TINYINT(1) DEFAULT 0,
                                 CONSTRAINT FK_USER_REWARD_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE,
                                 CONSTRAINT FK_USER_REWARD_REWARD FOREIGN KEY (REWARD_ID) REFERENCES TB_QUEST_REWARDS(REWARD_ID) ON DELETE CASCADE,
                                 CONSTRAINT UK_USER_REWARD UNIQUE (USER_ID, REWARD_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 38. TB_USER_POINTS
CREATE TABLE TB_USER_POINTS (
                                USER_ID VARCHAR(255) PRIMARY KEY,
                                POINTS BIGINT DEFAULT 0 NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 39. TB_PSYCHOLOGY_CARD
CREATE TABLE TB_PSYCHOLOGY_CARD (
                                    ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                    MESSAGE TEXT NOT NULL,
                                    KEYWORD VARCHAR(100),
                                    CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                    CARD_DESIGN_TYPE VARCHAR(50) DEFAULT 'DEFAULT',
                                    DESIGN_IMAGE_URL VARCHAR(500),
                                    DESIGN_COLOR_SCHEME VARCHAR(7) -- HEX 컬러 코드
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 40. TB_USER_CARD_HISTORY
CREATE TABLE TB_USER_CARD_HISTORY (
                                      ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                      USER_ID VARCHAR(255) NOT NULL,
                                      CARD_ID BIGINT NOT NULL,
                                      VIEWED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                      REACTION_TYPE VARCHAR(20), -- 'LIKE', 'DISLIKE', 'NEUTRAL'
                                      NOTES TEXT,

                                      CONSTRAINT FK_USER_CARD_HISTORY_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID),
                                      CONSTRAINT FK_USER_CARD_HISTORY_CARD FOREIGN KEY (CARD_ID) REFERENCES TB_PSYCHOLOGY_CARD(ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 41. TB_USER_CARD_DESIGN
CREATE TABLE TB_USER_CARD_DESIGN (
                                     ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                     USER_ID VARCHAR(255) NOT NULL,
                                     DESIGN_NAME VARCHAR(100) NOT NULL,
                                     DESIGN_CONFIGURATION JSON, -- JSON 형태로 디자인 설정 저장
                                     IS_ACTIVE TINYINT(1) DEFAULT 1,
                                     CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                     UPDATED_AT TIMESTAMP NULL ON UPDATE CURRENT_TIMESTAMP,

                                     CONSTRAINT FK_USER_CARD_DESIGN_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 42. TB_EMOTION_QUEST_RECOMM
CREATE TABLE TB_EMOTION_QUEST_RECOMM (
                                         EMOTION_ID BIGINT NOT NULL,
                                         RECOMMEND_ID BIGINT NOT NULL,
                                         PRIORITY INT DEFAULT 1,
                                         CONSTRAINT PK_EMOTION_QUEST_RECOMM PRIMARY KEY (EMOTION_ID, RECOMMEND_ID),
                                         CONSTRAINT FK_EQR_EMOTION FOREIGN KEY (EMOTION_ID) REFERENCES TB_EMOTIONS(EMOTION_ID) ON DELETE CASCADE,
                                         CONSTRAINT FK_EQR_RECOMM FOREIGN KEY (RECOMMEND_ID) REFERENCES TB_QUEST_RECOMMENDATIONS(RECOMMEND_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 43. TB_EMOTION_CONTENT_RECOMM
CREATE TABLE TB_EMOTION_CONTENT_RECOMM (
                                           EMOTION_ID BIGINT NOT NULL,
                                           CONTENT_ID BIGINT NOT NULL,
                                           PRIORITY INT DEFAULT 1,
                                           CONSTRAINT PK_EMOTION_CONTENT_RECOMM PRIMARY KEY (EMOTION_ID, CONTENT_ID),
                                           CONSTRAINT FK_ECR_EMOTION FOREIGN KEY (EMOTION_ID) REFERENCES TB_EMOTIONS(EMOTION_ID) ON DELETE CASCADE,
                                           CONSTRAINT FK_ECR_CONTENT FOREIGN KEY (CONTENT_ID) REFERENCES TB_CONTENT_RECOMMENDATIONS(CONTENT_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 44. TB_COMMON_QUESTIONS
CREATE TABLE TB_COMMON_QUESTIONS (
                                     QUESTION_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                     TEST_TYPE VARCHAR(50) NOT NULL, -- 'PERSONALITY', 'PSYCHOLOGICAL_IMAGE', 'PSYCHOLOGICAL_SCALE' 등 상위 유형
                                     QUESTION_TEXT VARCHAR(255) NOT NULL,
                                     IMAGE_URL VARCHAR(255),
                                     WEIGHT DECIMAL(5,2) DEFAULT 1.0,
                                     CATEGORY VARCHAR(50), -- 'MBTI_EI', 'STRESS', 'DEPRESSION', 'IMAGE_BASED' 등 세부 카테고리
                                     SCORE_DIRECTION VARCHAR(10),
                                     CONSTRAINT CHK_COMMON_Q_TEST_TYPE CHECK (TEST_TYPE IN ('PERSONALITY', 'PSYCHOLOGICAL_IMAGE', 'PSYCHOLOGICAL_SCALE')),
                                     CONSTRAINT CK_COMMON_Q_SCORE_DIR CHECK (
                                         SCORE_DIRECTION IS NULL OR
                                         SCORE_DIRECTION IN ('E', 'I', 'S', 'N', 'T', 'F', 'J', 'P')
                                         )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 45. TB_PSYCHOLOGICAL_SCALE_ANSWERS
CREATE TABLE TB_PSYCHOLOGICAL_SCALE_ANSWERS (
                                                ANSWER_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                                USER_ID VARCHAR(255) NOT NULL,
                                                QUESTION_ID BIGINT NOT NULL,
                                                ANSWER_VALUE INT NOT NULL,
                                                TEST_CATEGORY VARCHAR(50) NOT NULL,
                                                TEST_TYPE VARCHAR(100) DEFAULT 'PSYCHOLOGICAL_SCALE',
                                                ANSWER_DATETIME TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                                CONSTRAINT FK_PSY_SCALE_ANS_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE,
                                                CONSTRAINT FK_PSY_SCALE_ANS_QUESTION FOREIGN KEY (QUESTION_ID) REFERENCES TB_COMMON_QUESTIONS(QUESTION_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 46. TB_SIMULATION_USER_RESULTS
CREATE TABLE TB_SIMULATION_USER_RESULTS (
                                            USER_RESULT_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                            SETTING_ID BIGINT NOT NULL UNIQUE,
                                            RESULT_TITLE VARCHAR(255) NOT NULL,
                                            RESULT_SUMMARY VARCHAR(2000),
                                            INITIAL_STRESS_SCORE INT,
                                            INITIAL_DEPRESSION_SCORE INT,
                                            ESTIMATED_FINAL_STRESS_SCORE INT,
                                            ESTIMATED_FINAL_DEPRESSION_SCORE INT,
                                            POSITIVE_CONTRIBUTION_FACTORS VARCHAR(2000),
                                            CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 47. TB_USER_KEYWORDS
CREATE TABLE TB_USER_KEYWORDS (
                                  KEYWORD_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                  USER_ID VARCHAR(255) NOT NULL,
                                  GUIDANCE_TYPE_ID BIGINT NOT NULL,
                                  IS_SELECTED TINYINT(1) DEFAULT 0 NOT NULL,
                                  UPDATED_DATE TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,

                                  CONSTRAINT FK_USER_KEYWORDS_GUIDANCE_TYPE
                                      FOREIGN KEY (GUIDANCE_TYPE_ID) REFERENCES TB_GUIDANCE_TYPES(GUIDANCE_TYPE_ID),
                                  CONSTRAINT CHK_USER_KEYWORDS_SELECTED CHECK (IS_SELECTED IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 인덱스 생성
CREATE INDEX IDX_USER_KEYWORDS_USER_ID ON TB_USER_KEYWORDS(USER_ID);
CREATE INDEX IDX_USER_KEYWORDS_GUIDANCE_TYPE ON TB_USER_KEYWORDS(GUIDANCE_TYPE_ID);
CREATE INDEX IDX_USER_KEYWORDS_SELECTED ON TB_USER_KEYWORDS(IS_SELECTED);
CREATE INDEX IDX_USER_KEYWORDS_UPDATED_DATE ON TB_USER_KEYWORDS(UPDATED_DATE);

-- 샘플 데이터 삽입

-- 감정 데이터
INSERT INTO TB_EMOTIONS (EMOTION_NAME, DESCRIPTION) VALUES
                                                        ('행복', '기쁨, 즐거움, 만족감 등 긍정적인 감정'),
                                                        ('슬픔', '상실감, 우울함, 비애 등 부정적인 감정'),
                                                        ('화남', '분노, 짜증, 격분 등 불쾌하고 공격적인 감정'),
                                                        ('평온', '고요함, 안정감, 평화로움 등 차분한 감정'),
                                                        ('불안', '걱정, 초조함, 두려움 등 불확실성에서 오는 감정'),
                                                        ('피곤', '육체적 또는 정신적 에너지 소모로 인한 지침'),
                                                        ('고민', '어떤 문제에 대해 깊이 생각하고 해결책을 찾으려는 감정'),
                                                        ('자신감', '스스로의 능력이나 가치에 대한 믿음, 확신');


-- 사용자 샘플 데이터 (TB_SYSTEM_LOGS 참조를 위해 먼저 생성)
INSERT INTO TB_USERS (USER_ID, PHONE, USER_PWD, USERNAME, EMAIL, PROFILE_IMAGE, CREATED_AT, UPDATED_AT, STATUS, ADMIN_YN) VALUES
                                                                                                                              ('user001', '010-1234-5678', 'Pass001!', '홍길동', 'user001@test.com', NULL, '2023-05-12', NULL, 1, 'Y'),
                                                                                                                              ('user002', '010-1235-5679', 'Pass002!', '홍길순', 'user002@test.com', NULL, '2021-11-23', NULL, 1, 'N'),
                                                                                                                              ('user003', '010-1111-2222', 'Pass003!', '나루토', 'user003@test.com', NULL, '2024-02-15', NULL, 1, 'N'),
                                                                                                                              ('user004', '010-3333-4444', 'Pass004!', '사스케', 'user004@test.com', NULL, '2020-07-30', NULL, 1, 'N'),
                                                                                                                              ('user005', '010-5555-6666', 'Pass005!', '이타치', 'user005@test.com', NULL, '2022-09-18', NULL, 1, 'N'),
                                                                                                                              ('user006', '010-7777-8888', 'Pass006!', '가아라', 'user006@test.com', NULL, '2025-01-04', NULL, 1, 'N'),
                                                                                                                              ('user007', '010-9999-0000', 'Pass007!', '카카시', 'user007@test.com', NULL, '2021-03-27', NULL, 1, 'N'),
                                                                                                                              ('user008', '010-1212-3434', 'Pass008!', '미나토', 'user008@test.com', NULL, '2023-12-09', NULL, 1, 'N'),
                                                                                                                              ('user009', '010-5656-7878', 'Pass009!', '츠나데', 'user009@test.com', NULL, '2020-04-14', NULL, 1, 'N'),
                                                                                                                              ('user010', '010-9090-1212', 'Pass010!', '쿠시나', 'user010@test.com', NULL, '2022-06-22', NULL, 1, 'N'),
                                                                                                                              ('user011', '010-1011-2011', 'Pass011!', '김철수', 'user011@test.com', NULL, '2024-07-08', NULL, 1, 'N'),
                                                                                                                              ('user012', '010-1012-2012', 'Pass012!', '이민호', 'user012@test.com', NULL, '2021-08-19', NULL, 1, 'N'),
                                                                                                                              ('user013', '010-1013-2013', 'Pass013!', '박지영', 'user013@test.com', NULL, '2023-02-25', NULL, 1, 'N'),
                                                                                                                              ('user014', '010-1014-2014', 'Pass014!', '최수진', 'user014@test.com', NULL, '2020-10-03', NULL, 1, 'N'),
                                                                                                                              ('user015', '010-1015-2015', 'Pass015!', '강민수', 'user015@test.com', NULL, '2025-03-16', NULL, 1, 'N'),
                                                                                                                              ('user016', '010-1016-2016', 'Pass016!', '윤서영', 'user016@test.com', NULL, '2022-01-11', NULL, 1, 'N'),
                                                                                                                              ('user017', '010-1017-2017', 'Pass017!', '정하늘', 'user017@test.com', NULL, '2024-04-29', NULL, 1, 'N'),
                                                                                                                              ('user018', '010-1018-2018', 'Pass018!', '오지훈', 'user018@test.com', NULL, '2021-12-07', NULL, 1, 'N'),
                                                                                                                              ('user019', '010-1019-2019', 'Pass019!', '한지민', 'user019@test.com', NULL, '2023-09-01', NULL, 1, 'N'),
                                                                                                                              ('user020', '010-1020-2020', 'Pass020!', '서동현', 'user020@test.com', NULL, '2020-02-28', NULL, 1, 'N'),
                                                                                                                              ('user021', '010-1021-2021', 'Pass021!', '문혜린', 'user021@test.com', NULL, '2022-04-15', NULL, 1, 'N'),
                                                                                                                              ('user022', '010-1022-2022', 'Pass022!', '신재원', 'user022@test.com', NULL, '2024-06-12', NULL, 1, 'N'),
                                                                                                                              ('user023', '010-1023-2023', 'Pass023!', '배수현', 'user023@test.com', NULL, '2021-05-20', NULL, 1, 'N'),
                                                                                                                              ('user024', '010-1024-2024', 'Pass024!', '조민재', 'user024@test.com', NULL, '2023-11-13', NULL, 1, 'N'),
                                                                                                                              ('user025', '010-1025-2025', 'Pass025!', '허지윤', 'user025@test.com', NULL, '2020-06-09', NULL, 1, 'N'),
                                                                                                                              ('user026', '010-1026-2026', 'Pass026!', '류현우', 'user026@test.com', NULL, '2022-08-27', NULL, 1, 'N'),
                                                                                                                              ('user027', '010-1027-2027', 'Pass027!', '안서진', 'user027@test.com', NULL, '2024-01-22', NULL, 1, 'N'),
                                                                                                                              ('user028', '010-1028-2028', 'Pass028!', '임태영', 'user028@test.com', NULL, '2021-10-04', NULL, 1, 'N'),
                                                                                                                              ('user029', '010-1029-2029', 'Pass029!', '장민서', 'user029@test.com', NULL, '2023-03-17', NULL, 1, 'N'),
                                                                                                                              ('user030', '010-1030-2030', 'Pass030!', '고준혁', 'user030@test.com', NULL, '2020-09-25', NULL, 1, 'N'),
                                                                                                                              ('user031', '010-1031-2031', 'Pass031!', '우지훈', 'user031@test.com', NULL, '2025-07-10', NULL, 1, 'N'),
                                                                                                                              ('user032', '010-1032-2032', 'Pass032!', '권예린', 'user032@test.com', NULL, '2022-02-14', NULL, 1, 'N'),
                                                                                                                              ('user033', '010-1033-2033', 'Pass033!', '최도현', 'user033@test.com', NULL, '2024-05-06', NULL, 1, 'N'),
                                                                                                                              ('user034', '010-1034-2034', 'Pass034!', '박서윤', 'user034@test.com', NULL, '2021-07-31', NULL, 1, 'N'),
                                                                                                                              ('user035', '010-1035-2035', 'Pass035!', '김하영', 'user035@test.com', NULL, '2023-10-28', NULL, 1, 'N'),
                                                                                                                              ('user036', '010-1036-2036', 'Pass036!', '이준서', 'user036@test.com', NULL, '2020-03-19', NULL, 1, 'N'),
                                                                                                                              ('user037', '010-1037-2037', 'Pass037!', '강지우', 'user037@test.com', NULL, '2022-11-11', NULL, 1, 'N'),
                                                                                                                              ('user038', '010-1038-2038', 'Pass038!', '윤태민', 'user038@test.com', NULL, '2024-03-03', NULL, 1, 'N'),
                                                                                                                              ('user039', '010-1039-2039', 'Pass039!', '정수빈', 'user039@test.com', NULL, '2021-04-26', NULL, 1, 'N'),
                                                                                                                              ('user040', '010-1040-2040', 'Pass040!', '오민재', 'user040@test.com', NULL, '2023-08-14', NULL, 1, 'N'),
                                                                                                                              ('user041', '010-1041-2041', 'Pass041!', '한지훈', 'user041@test.com', NULL, '2020-12-02', NULL, 1, 'N'),
                                                                                                                              ('user042', '010-1042-2042', 'Pass042!', '서하린', 'user042@test.com', NULL, '2025-02-18', NULL, 1, 'N'),
                                                                                                                              ('user043', '010-1043-2043', 'Pass043!', '문재원', 'user043@test.com', NULL, '2022-07-05', NULL, 1, 'N'),
                                                                                                                              ('user044', '010-1044-2044', 'Pass044!', '신예린', 'user044@test.com', NULL, '2024-08-01', NULL, 1, 'N'),
                                                                                                                              ('user045', '010-1045-2045', 'Pass045!', '배지영', 'user045@test.com', NULL, '2021-09-16', NULL, 1, 'N'),
                                                                                                                              ('user046', '010-1046-2046', 'Pass046!', '조수현', 'user046@test.com', NULL, '2023-04-30', NULL, 1, 'N'),
                                                                                                                              ('user047', '010-1047-2047', 'Pass047!', '허민서', 'user047@test.com', NULL, '2020-05-23', NULL, 1, 'N'),
                                                                                                                              ('user048', '010-1048-2048', 'Pass048!', '류지민', 'user048@test.com', NULL, '2022-12-20', NULL, 1, 'N'),
                                                                                                                              ('user049', '010-1049-2049', 'Pass049!', '안태영', 'user049@test.com', NULL, '2024-06-27', NULL, 1, 'N'),
                                                                                                                              ('user050', '010-1050-2050', 'Pass050!', '임서진', 'user050@test.com', NULL, '2021-02-09', NULL, 1, 'N'),
                                                                                                                              ('user051', '010-1051-2051', 'Pass051!', '장도현', 'user051@test.com', NULL, '2023-07-12', NULL, 1, 'N'),
                                                                                                                              ('user052', '010-1052-2052', 'Pass052!', '고예린', 'user052@test.com', NULL, '2020-11-28', NULL, 1, 'N'),
                                                                                                                              ('user053', '010-1053-2053', 'Pass053!', '우민재', 'user053@test.com', NULL, '2025-04-15', NULL, 1, 'N'),
                                                                                                                              ('user054', '010-1054-2054', 'Pass054!', '권지우', 'user054@test.com', NULL, '2022-03-22', NULL, 1, 'N'),
                                                                                                                              ('user055', '010-1055-2055', 'Pass055!', '최하영', 'user055@test.com', NULL, '2024-01-07', NULL, 1, 'N'),
                                                                                                                              ('user056', '010-1056-2056', 'Pass056!', '박준서', 'user056@test.com', NULL, '2021-06-14', NULL, 1, 'N'),
                                                                                                                              ('user057', '010-1057-2057', 'Pass057!', '김서윤', 'user057@test.com', NULL, '2023-10-09', NULL, 1, 'N'),
                                                                                                                              ('user058', '010-1058-2058', 'Pass058!', '이태민', 'user058@test.com', NULL, '2020-08-05', NULL, 1, 'N'),
                                                                                                                              ('user059', '010-1059-2059', 'Pass059!', '강수빈', 'user059@test.com', NULL, '2022-05-31', NULL, 1, 'N'),
                                                                                                                              ('user060', '010-1060-2060', 'Pass060!', '윤지훈', 'user060@test.com', NULL, '2024-03-24', NULL, 1, 'N'),
                                                                                                                              ('user061', '010-1061-2061', 'Pass061!', '정하린', 'user061@test.com', NULL, '2021-01-16', NULL, 1, 'N'),
                                                                                                                              ('user062', '010-1062-2062', 'Pass062!', '오재원', 'user062@test.com', NULL, '2023-06-03', NULL, 1, 'N'),
                                                                                                                              ('user063', '010-1063-2063', 'Pass063!', '한예린', 'user063@test.com', NULL, '2020-04-12', NULL, 1, 'N'),
                                                                                                                              ('user064', '010-1064-2064', 'Pass064!', '서지영', 'user064@test.com', NULL, '2022-09-08', NULL, 1, 'N'),
                                                                                                                              ('user065', '010-1065-2065', 'Pass065!', '문수현', 'user065@test.com', NULL, '2024-07-19', NULL, 1, 'N'),
                                                                                                                              ('user066', '010-1066-2066', 'Pass066!', '신민서', 'user066@test.com', NULL, '2021-11-01', NULL, 1, 'N'),
                                                                                                                              ('user067', '010-1067-2067', 'Pass067!', '배태영', 'user067@test.com', NULL, '2023-02-28', NULL, 1, 'N'),
                                                                                                                              ('user068', '010-1068-2068', 'Pass068!', '조지민', 'user068@test.com', NULL, '2020-10-17', NULL, 1, 'N'),
                                                                                                                              ('user069', '010-1069-2069', 'Pass069!', '허도현', 'user069@test.com', NULL, '2025-05-23', NULL, 1, 'N'),
                                                                                                                              ('user070', '010-1070-2070', 'Pass070!', '류예린', 'user070@test.com', NULL, '2022-04-04', NULL, 1, 'N'),
                                                                                                                              ('user071', '010-1071-2071', 'Pass071!', '안민재', 'user071@test.com', NULL, '2024-02-11', NULL, 1, 'N'),
                                                                                                                              ('user072', '010-1072-2072', 'Pass072!', '임지우', 'user072@test.com', NULL, '2021-08-22', NULL, 1, 'N'),
                                                                                                                              ('user073', '010-1073-2073', 'Pass073!', '장하영', 'user073@test.com', NULL, '2023-12-15', NULL, 1, 'N'),
                                                                                                                              ('user074', '010-1074-2074', 'Pass074!', '고준서', 'user074@test.com', NULL, '2020-07-07', NULL, 1, 'N'),
                                                                                                                              ('user075', '010-1075-2075', 'Pass075!', '우서윤', 'user075@test.com', NULL, '2022-10-26', NULL, 1, 'N'),
                                                                                                                              ('user076', '010-1076-2076', 'Pass076!', '권태민', 'user076@test.com', NULL, '2024-04-08', NULL, 1, 'N'),
                                                                                                                              ('user077', '010-1077-2077', 'Pass077!', '최수빈', 'user077@test.com', NULL, '2021-03-13', NULL, 1, 'N'),
                                                                                                                              ('user078', '010-1078-2078', 'Pass078!', '박지훈', 'user078@test.com', NULL, '2023-09-19', NULL, 1, 'N'),
                                                                                                                              ('user079', '010-1079-2079', 'Pass079!', '김하린', 'user079@test.com', NULL, '2020-02-05', NULL, 1, 'N'),
                                                                                                                              ('user080', '010-1080-2080', 'Pass080!', '이재원', 'user080@test.com', NULL, '2022-12-31', NULL, 1, 'N'),
                                                                                                                              ('user081', '010-1081-2081', 'Pass081!', '강예린', 'user081@test.com', NULL, '2024-05-14', NULL, 1, 'N'),
                                                                                                                              ('user082', '010-1082-2082', 'Pass082!', '윤지영', 'user082@test.com', NULL, '2021-06-25', NULL, 1, 'N'),
                                                                                                                              ('user083', '010-1083-2083', 'Pass083!', '정수현', 'user083@test.com', NULL, '2023-01-09', NULL, 1, 'N'),
                                                                                                                              ('user084', '010-1084-2084', 'Pass084!', '오민서', 'user084@test.com', NULL, '2020-09-03', NULL, 1, 'N'),
                                                                                                                              ('user085', '010-1085-2085', 'Pass085!', '한태영', 'user085@test.com', NULL, '2025-06-30', NULL, 1, 'N'),
                                                                                                                              ('user086', '010-1086-2086', 'Pass086!', '서지민', 'user086@test.com', NULL, '2022-02-20', NULL, 1, 'N'),
                                                                                                                              ('user087', '010-1087-2087', 'Pass087!', '문도현', 'user087@test.com', NULL, '2024-07-26', NULL, 1, 'N'),
                                                                                                                              ('user088', '010-1088-2088', 'Pass088!', '신예린', 'user088@test.com', NULL, '2021-11-12', NULL, 1, 'N'),
                                                                                                                              ('user089', '010-1089-2089', 'Pass089!', '배하영', 'user089@test.com', NULL, '2023-04-22', NULL, 1, 'N'),
                                                                                                                              ('user090', '010-1090-2090', 'Pass090!', '조준서', 'user090@test.com', NULL, '2020-05-17', NULL, 1, 'N'),
                                                                                                                              ('user091', '010-1091-2091', 'Pass091!', '허서윤', 'user091@test.com', NULL, '2022-08-04', NULL, 1, 'N'),
                                                                                                                              ('user092', '010-1092-2092', 'Pass092!', '류태민', 'user092@test.com', NULL, '2024-02-27', NULL, 1, 'N'),
                                                                                                                              ('user093', '010-1093-2093', 'Pass093!', '안수빈', 'user093@test.com', NULL, '2021-04-01', NULL, 1, 'N'),
                                                                                                                              ('user094', '010-1094-2094', 'Pass094!', '임지훈', 'user094@test.com', NULL, '2023-11-07', NULL, 1, 'N'),
                                                                                                                              ('user095', '010-1095-2095', 'Pass095!', '장하린', 'user095@test.com', NULL, '2020-12-13', NULL, 1, 'N'),
                                                                                                                              ('user096', '010-1096-2096', 'Pass096!', '고재원', 'user096@test.com', NULL, '2025-01-29', NULL, 1, 'N'),
                                                                                                                              ('user097', '010-1097-2097', 'Pass097!', '우예린', 'user097@test.com', NULL, '2022-06-18', NULL, 1, 'N'),
                                                                                                                              ('user098', '010-1098-2098', 'Pass098!', '권지영', 'user098@test.com', NULL, '2024-08-10', NULL, 1, 'N'),
                                                                                                                              ('user099', '010-1099-2099', 'Pass099!', '최수현', 'user099@test.com', NULL, '2021-07-29', NULL, 1, 'N'),
                                                                                                                              ('user100', '010-1100-2100', 'Pass100!', '박민서', 'user100@test.com', NULL, '2023-03-04', NULL, 1, 'N'),
                                                                                                                              ('user101', '010-1101-2101', 'Pass101!', '김태영', 'user101@test.com', NULL, '2020-10-22', NULL, 1, 'N'),
                                                                                                                              ('user102', '010-1171-2101', 'Pass102!', '이도현', 'user102@test.com', NULL, '2025-05-08', NULL, 1, 'N');


-- TB_USER_REWARDS
INSERT INTO TB_USER_REWARDS (USER_REWARD_ID, USER_ID, REWARD_ID, ACQUIRED_AT, IS_APPLIED, IS_EQUIPPED)
VALUES (1, 'user001', 1, '2024-06-01 10:00:00', 1, 1);

INSERT INTO TB_USER_REWARDS (USER_REWARD_ID, USER_ID, REWARD_ID, ACQUIRED_AT, IS_APPLIED, IS_EQUIPPED)
VALUES (2, 'user001', 2, '2024-06-02 11:00:00', 0, 0);

INSERT INTO TB_USER_REWARDS (USER_REWARD_ID, USER_ID, REWARD_ID, ACQUIRED_AT, IS_APPLIED, IS_EQUIPPED)
VALUES (3, 'user002', 1, '2024-06-03 09:30:00', 0, 0);

INSERT INTO TB_USER_REWARDS (USER_REWARD_ID, USER_ID, REWARD_ID, ACQUIRED_AT, IS_APPLIED, IS_EQUIPPED)
VALUES (4, 'user002', 3, '2024-06-04 14:20:00', 1, 1);


-- (250717 신선혜 : INSERT 데이터 추가)
-- INQUIRIES
-- 1. CLOSED
INSERT INTO TB_INQUIRIES (INQUIRY_ID, USER_ID, TITLE, CATEGORY, CONTENT, STATUS, CREATED_AT, LAST_ACTIVITY_AT)
VALUES (1, 'user002', '비밀번호를 잊어버렸어요', '계정관리', '비밀번호를 잊어버렸는데 어떻게 해야 하나요?', 'CLOSED', '2025-03-15', '2025-03-15');

-- 2. CLOSED
INSERT INTO TB_INQUIRIES (INQUIRY_ID, USER_ID, TITLE, CATEGORY, CONTENT, STATUS, CREATED_AT, LAST_ACTIVITY_AT)
VALUES (2, 'user002', '다크모드가 있었으면 좋겠어요', '기타', '밤에 사용할 때 눈이 아파서 다크모드가 있었으면 좋겠습니다.', 'CLOSED', '2025-04-16', '2025-04-17');

-- 3. ANSWERED
INSERT INTO TB_INQUIRIES (INQUIRY_ID, USER_ID, TITLE, CATEGORY, CONTENT, STATUS, CREATED_AT, LAST_ACTIVITY_AT)
VALUES (3, 'user002', '상담 내역은 어디서 확인할 수 있나요?', '서비스이용', '챗봇과 나눈 상담 내용을 나중에 다시 볼 수 있나요?', 'ANSWERED', '2025-05-21', '2025-05-21');

-- 4. PENDING
INSERT INTO TB_INQUIRIES (INQUIRY_ID, USER_ID, TITLE, CATEGORY, CONTENT, STATUS, CREATED_AT, LAST_ACTIVITY_AT)
VALUES (4, 'user002', '아이디 바꾸고 싶어요', '계정관리', '회원 가입할 때 등록한 아이디를 변경할 수 있나요?', 'PENDING', '2025-06-02', '2025-06-04');

-- 5. PENDING
INSERT INTO TB_INQUIRIES (INQUIRY_ID, USER_ID, TITLE, CATEGORY, CONTENT, STATUS, CREATED_AT, LAST_ACTIVITY_AT)
VALUES (5, 'user002', '챗봇이 중간에 멈춰요', '기술지원', '챗봇이 대답하다가 갑자기 멈춥니다. 해결 방법이 있을까요?', 'PENDING', '2025-07-15', '2025-07-16');


-- (250717 신선혜 : INSERT 데이터 추가)
-- COMMENTS
-- 문의 1번(CLOSED) - 답변 있음
INSERT INTO TB_COMMENTS (COMMENT_ID, INQUIRY_ID, USER_ID, CONTENT, CREATED_AT)
VALUES (1, 1, 'user001', '비밀번호 찾기는 로그인 화면에서 "비밀번호 찾기" 버튼을 눌러주세요.', '2025-03-15');

-- 문의 2번(CLOSED) - 답변 있음 + 추가 댓글
INSERT INTO TB_COMMENTS (COMMENT_ID, INQUIRY_ID, USER_ID, CONTENT, CREATED_AT)
VALUES (2, 2, 'user001', '다크모드는 현재 준비 중이며 곧 업데이트 예정입니다.', '2025-04-17');

INSERT INTO TB_COMMENTS (COMMENT_ID, INQUIRY_ID, USER_ID, CONTENT, CREATED_AT)
VALUES (3, 2, 'user002', '빠른 반영 부탁드립니다.', '2025-04-17');

-- 문의 3번(ANSWERED) - 답변만 있음
INSERT INTO TB_COMMENTS (COMMENT_ID, INQUIRY_ID, USER_ID, CONTENT, CREATED_AT)
VALUES (4, 3, 'user001', '상담 내역은 상담 > 우측에 있는 상담기록 메뉴에서 확인하실 수 있습니다.', '2025-05-21');

-- 문의 4번(PENDING) - 댓글 진행 중
INSERT INTO TB_COMMENTS (COMMENT_ID, INQUIRY_ID, USER_ID, CONTENT, CREATED_AT)
VALUES (5, 4, 'user001', '현재로선 아이디 변경은 어렵습니다. 이 점 양해 부탁드립니다.', '2025-06-02');

INSERT INTO TB_COMMENTS (COMMENT_ID, INQUIRY_ID, USER_ID, CONTENT, CREATED_AT)
VALUES (6, 4, 'user002', '좀 더 멋진 아이디로 바꾸고 싶어요 ㅠㅠ.', '2025-06-04');

-- 문의 5번(PENDING) - 댓글 진행 중 (대댓글 포함)
INSERT INTO TB_COMMENTS (COMMENT_ID, INQUIRY_ID, USER_ID, CONTENT, CREATED_AT)
VALUES (7, 5, 'user001', '정확한 증상 확인을 위해 어떤 상황에서 챗봇이 멈추는지 자세히 알려주실 수 있나요?', '2025-07-16');

INSERT INTO TB_COMMENTS (COMMENT_ID, INQUIRY_ID, USER_ID, CONTENT, CREATED_AT)
VALUES (8, 5, 'user002', '같은 질문을 여러 번 입력하면 챗봇이 동일한 답변만 반복해서 출력합니다. 예를 들어 "우울해요"라고 세 번 입력하면 같은 문장만 계속 나옵니다.', '2025-07-16');

-- BCrypt 해싱된 비밀번호로 업데이트 (123456 -> BCrypt 해싱)
-- UPDATE TB_USERS
-- SET USER_PWD = '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDa'
-- WHERE USER_ID = 'user002';


-- TB_QUEST 샘플 데이터 (MySQL/MariaDB)
-- user001의 퀘스트들
INSERT INTO TB_QUEST (USER_ID, QUEST_NAME, QUEST_POINTS, IS_COMPLETED, CREATED_AT)
VALUES ('user001', '일일 감정 기록하기', 10, 1, '2025-01-15');

INSERT INTO TB_QUEST (USER_ID, QUEST_NAME, QUEST_POINTS, IS_COMPLETED, CREATED_AT)
VALUES ('user001', '심리 테스트 완료하기', 15, 1, '2025-01-16');

INSERT INTO TB_QUEST (USER_ID, QUEST_NAME, QUEST_POINTS, IS_COMPLETED, CREATED_AT)
VALUES ('user001', '상담 세션 참여하기', 20, 0, '2025-01-17');

INSERT INTO TB_QUEST (USER_ID, QUEST_NAME, QUEST_POINTS, IS_COMPLETED, CREATED_AT)
VALUES ('user001', '콘텐츠 읽기', 5, 0, '2025-01-18');

-- user002의 퀘스트들
INSERT INTO TB_QUEST (USER_ID, QUEST_NAME, QUEST_POINTS, IS_COMPLETED, CREATED_AT)
VALUES ('user002', '프로필 설정하기', 5, 1, '2025-01-10');

INSERT INTO TB_QUEST (USER_ID, QUEST_NAME, QUEST_POINTS, IS_COMPLETED, CREATED_AT)
VALUES ('user002', '첫 상담 시작하기', 25, 1, '2025-01-11');

INSERT INTO TB_QUEST (USER_ID, QUEST_NAME, QUEST_POINTS, IS_COMPLETED, CREATED_AT)
VALUES ('user002', '감정 분석 리포트 확인하기', 15, 0, '2025-01-12');

INSERT INTO TB_QUEST (USER_ID, QUEST_NAME, QUEST_POINTS, IS_COMPLETED, CREATED_AT)
VALUES ('user002', '시뮬레이션 테스트 완료하기', 30, 1, '2025-07-16');

INSERT INTO TB_QUEST (USER_ID, QUEST_NAME, QUEST_POINTS, IS_COMPLETED, CREATED_AT)
VALUES ('user002', '일일 퀘스트 3개 완료하기', 20, 1, '2025-07-17');


-- 1) TB_COUNSELING_SESSIONS: AUTO_INCREMENT 사용 → SESSION_ID 칼럼 제외, SYSDATE → CURRENT_TIMESTAMP
INSERT INTO TB_COUNSELING_SESSIONS (USER_ID, TOPIC, METHOD, START_TIME, CREATED_AT)
VALUES ('user002', 'AI 심리 상담 - 스트레스와 감정', 'TEXT', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

-- 2) TB_COUNSELING_MESSAGES: AUTO_INCREMENT 사용 → MESSAGE_ID 칼럼 제외
--    SYSDATE 및 INTERVAL 'n' MINUTE → CURRENT_TIMESTAMP + INTERVAL n MINUTE
-- AI 첫 번째 질문
INSERT INTO TB_COUNSELING_MESSAGES (SESSION_ID, SENDER, MESSAGE_TYPE, MESSAGE_CONTENT, MESSAGE_TIME, CREATED_AT)
VALUES ((SELECT MAX(SESSION_ID) FROM TB_COUNSELING_SESSIONS WHERE USER_ID = 'user002'),
        'BOT', 'TEXT',
        '안녕하세요. 오늘 어떤 일이
  있었나요? 편하게 이야기해주세요.',
        CURRENT_TIMESTAMP, CURRENT_TIMESTAMP);

-- 사용자 답변 1
INSERT INTO TB_COUNSELING_MESSAGES (SESSION_ID, SENDER, MESSAGE_TYPE, MESSAGE_CONTENT, MESSAGE_TIME, CREATED_AT)
VALUES ((SELECT MAX(SESSION_ID) FROM TB_COUNSELING_SESSIONS WHERE USER_ID = 'user002'),
        'USER', 'TEXT',
        '요즘 직장에서 스트레스가
  너무 심해서 잠도 잘 못 자고 있어요.',
        CURRENT_TIMESTAMP + INTERVAL 1 MINUTE,
        CURRENT_TIMESTAMP + INTERVAL 1 MINUTE);

-- AI 두 번째 질문
INSERT INTO TB_COUNSELING_MESSAGES (SESSION_ID, SENDER, MESSAGE_TYPE, MESSAGE_CONTENT, MESSAGE_TIME, CREATED_AT)
VALUES ((SELECT MAX(SESSION_ID) FROM TB_COUNSELING_SESSIONS WHERE USER_ID = 'user002'),
        'BOT', 'TEXT',
        '직장에서의 스트레스로 인해
  수면에도 어려움을 겪고 계시는군요. 그 일로 인해 어떤 감정을 느끼셨나요? 자세히 설명해주실 수
  있나요?',
        CURRENT_TIMESTAMP + INTERVAL 2 MINUTE,
        CURRENT_TIMESTAMP + INTERVAL 2 MINUTE);

-- 사용자 답변 2
INSERT INTO TB_COUNSELING_MESSAGES (SESSION_ID, SENDER, MESSAGE_TYPE, MESSAGE_CONTENT, MESSAGE_TIME, CREATED_AT)
VALUES ((SELECT MAX(SESSION_ID) FROM TB_COUNSELING_SESSIONS WHERE USER_ID = 'user002'),
        'USER', 'TEXT',
        '무기력하고, 모든 일에
  의욕이 없어요. 가끔은 아무것도 하고 싶지 않다는 생각도 들어요.',
        CURRENT_TIMESTAMP + INTERVAL 3 MINUTE,
        CURRENT_TIMESTAMP + INTERVAL 3 MINUTE);

-- AI 세 번째 질문
INSERT INTO TB_COUNSELING_MESSAGES (SESSION_ID, SENDER, MESSAGE_TYPE, MESSAGE_CONTENT, MESSAGE_TIME, CREATED_AT)
VALUES ((SELECT MAX(SESSION_ID) FROM TB_COUNSELING_SESSIONS WHERE USER_ID = 'user002'),
        'BOT', 'TEXT',
        '무기력함과 의욕 상실감을
  느끼시는군요. 그런 감정이 들 때, 보통 어떻게 행동하는 편인가요?',
        CURRENT_TIMESTAMP + INTERVAL 4 MINUTE,
        CURRENT_TIMESTAMP + INTERVAL 4 MINUTE);

-- 사용자 답변 3
INSERT INTO TB_COUNSELING_MESSAGES (SESSION_ID, SENDER, MESSAGE_TYPE, MESSAGE_CONTENT, MESSAGE_TIME, CREATED_AT)
VALUES ((SELECT MAX(SESSION_ID) FROM TB_COUNSELING_SESSIONS WHERE USER_ID = 'user002'),
        'USER', 'TEXT',
        '주로 혼자 있으려고 하고,
  사람들과의 연락도 피하게 돼요.',
        CURRENT_TIMESTAMP + INTERVAL 5 MINUTE,
        CURRENT_TIMESTAMP + INTERVAL 5 MINUTE);

-- AI 네 번째 질문
INSERT INTO TB_COUNSELING_MESSAGES (SESSION_ID, SENDER, MESSAGE_TYPE, MESSAGE_CONTENT, MESSAGE_TIME, CREATED_AT)
VALUES ((SELECT MAX(SESSION_ID) FROM TB_COUNSELING_SESSIONS WHERE USER_ID = 'user002'),
        'BOT', 'TEXT',
        '혼자만의 시간을 가지며
  사람들과의 교류를 피하게 되시는군요. 마지막으로, 지금 가장 하고 싶은 말이 있다면 자유롭게
  이야기해주세요.',
        CURRENT_TIMESTAMP + INTERVAL 6 MINUTE,
        CURRENT_TIMESTAMP + INTERVAL 6 MINUTE);

-- 사용자 답변 4
INSERT INTO TB_COUNSELING_MESSAGES (SESSION_ID, SENDER, MESSAGE_TYPE, MESSAGE_CONTENT, MESSAGE_TIME, CREATED_AT)
VALUES ((SELECT MAX(SESSION_ID) FROM TB_COUNSELING_SESSIONS WHERE USER_ID = 'user002'),
        'USER', 'TEXT',
        '이 상황에서 벗어나고 싶은데
  어떻게 해야 할지 모르겠어요. 너무 답답해요.',
        CURRENT_TIMESTAMP + INTERVAL 7 MINUTE,
        CURRENT_TIMESTAMP + INTERVAL 7 MINUTE);

-- AI 최종 분석 예고 및 심리 검사 안내
INSERT INTO TB_COUNSELING_MESSAGES (SESSION_ID, SENDER, MESSAGE_TYPE, MESSAGE_CONTENT, MESSAGE_TIME, CREATED_AT)
VALUES ((SELECT MAX(SESSION_ID) FROM TB_COUNSELING_SESSIONS WHERE USER_ID = 'user002'),
        'BOT', 'TEXT',
        '지금까지의 대화 내용을 통해
  직장 스트레스로 인한 무기력감과 의욕 상실, 그리고 대인 관계 회피 경향을 겪고 계심을 알 수
  있었습니다. 이 상황에서 벗어나고 싶은 마음이 크시군요. 이제 더 깊이 있는 이해와 정확한 최종
  분석을 위해 심리 검사를 진행하겠습니다. [PROCEED_TO_TEST]',
        CURRENT_TIMESTAMP + INTERVAL 8 MINUTE,
        CURRENT_TIMESTAMP + INTERVAL 8 MINUTE);

-- 3) TB_GUIDANCE_TYPES: AUTO_INCREMENT → ID 제외, 조건부 삽입
INSERT INTO TB_GUIDANCE_TYPES (GUIDANCE_TYPE_NAME, DESCRIPTION)
SELECT '감정 관리', '감정을 이해하고 조절하는 데
  도움을 주는 가이드'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM TB_GUIDANCE_TYPES WHERE GUIDANCE_TYPE_NAME = '감정 관리');

-- 4) TB_COUNSELING_ANALYSIS_SUMMARIES: AUTO_INCREMENT → SUMMARY_ID 제외
--    FETCH FIRST 1 ROW ONLY → LIMIT 1
--    SYSDATE + INTERVAL '9' MINUTE → CURRENT_TIMESTAMP + INTERVAL 9 MINUTE
INSERT INTO TB_COUNSELING_ANALYSIS_SUMMARIES (SESSION_ID, SUMMARY_TYPE, GUIDANCE_TYPE_ID, SUMMARY_CONTENT, CREATED_AT)
VALUES (
           (SELECT MAX(SESSION_ID) FROM TB_COUNSELING_SESSIONS WHERE USER_ID = 'user002'),
           'TEXT',
           (SELECT GUIDANCE_TYPE_ID
            FROM TB_GUIDANCE_TYPES
            WHERE GUIDANCE_TYPE_NAME = '감정 관리'
            ORDER BY GUIDANCE_TYPE_ID DESC
               LIMIT 1),
    '사용자는 직장 스트레스(업무량 과다, 상사 관계 어려움)로 인해 무기력감, 의욕 상실, 수면
    장애, 사회적 회피 등의 증상을 겪고 있음. 현재 상황에서 벗어나고자 하는 강한 욕구를 보이나,
    구체적인 해결 방안을 찾지 못해 답답함을 느끼고 있음. AI는 사용자의 감정을 공감하며, 심리 검사를
    통해 더 심층적인 분석을 제안함.',
            CURRENT_TIMESTAMP + INTERVAL 9 MINUTE
    );

-- 추천 퀘스트 샘플 데이터
INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (1, '스트레스 해소 명상', '오늘의 감정 기록을 분석한 결과, 스트레스 수준이 높습니다. 명상을 통해 마음의 평화를 찾아보세요.', '10', '20');

INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (2, '기분 전환 산책', '최근 우울감이 증가하는 추세입니다. 가벼운 산책을 통해 기분을 전환해보세요.', '20', '25');

INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (3, '감사 일기 작성', '오늘 하루 감사한 일들을 기록하며 긍정적인 마인드를 키워보세요.', '5', '15');

INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (4, '따뜻한 차 한 잔', '진정 효과가 있는 허브차나 녹차를 마시며 잠시 휴식을 취해보세요.', '10', '20');

INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (5, '긍정적 자기 대화', '거울을 보며 자신에게 긍정적인 말을 해보세요. 자존감 향상에 도움이 됩니다.', '5', '15');

INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (6, '창가에서 햇살 쬐기', '자연광을 받으며 비타민 D를 보충하고 기분을 개선해보세요.', '15', '15');

INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (7, '친구와 통화하기', '가까운 친구와 대화를 나누며 감정을 공유해보세요.', 30, 25);
INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (8, '운동으로 에너지 충전', '가벼운 스트레칭이나 요가로 몸과 마음을 활기차게 만들어보세요.', 15, 20);
INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (9, '좋아하는 음악 듣기', '좋아하는 음악을 들으며 기분을 전환하거나 마음을 진정시켜 보세요.', 10, 15);
INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (10, '창의적 글쓰기', '자유롭게 글을 쓰며 생각과 감정을 정리해보세요.', 20, 20);
INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (11, '자연 속에서 시간 보내기', '공원이나 숲에서 시간을 보내며 자연과 교감해보세요.', 30, 25);
INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (12, '목표 설정하기', '작은 목표를 세우고 이를 달성하며 성취감을 느껴보세요.', 15, 20);
INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (13, '깊은 호흡 연습', '심호흡을 통해 긴장을 완화하고 마음을 가라앉혀 보세요.', 5, 10);
INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (14, '취미 활동 즐기기', '그림 그리기, 요리 등 좋아하는 취미를 즐겨보세요.', 30, 25);
INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (15, '감정 일기 쓰기', '현재의 감정을 솔직히 기록하며 내면을 탐구해보세요.', 10, 15);
INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (16, '자기 격려 메모 작성', '스스로에게 용기를 주는 메모를 작성해 보세요.', 5, 10);
INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (17, '책 읽기', '좋아하는 책이나 가벼운 소설을 읽으며 마음을 채워보세요.', 20, 20);
INSERT INTO TB_QUEST_RECOMMENDATIONS (RECOMMEND_ID, TITLE, DESCRIPTION, DURATION, REWARD)
VALUES (18, '정리 정돈', '주변 환경을 정리하며 마음의 안정감을 찾아보세요.', 15, 15);

-- 행복(1)
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (1, 3, 1); -- 감사 일기 작성
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (1, 5, 2); -- 긍정적 자기 대화
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (1, 7, 3); -- 친구와 통화하기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (1, 8, 4); -- 운동으로 에너지 충전
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (1, 9, 5); -- 좋아하는 음악 듣기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (1, 11, 6); -- 자연 속에서 시간 보내기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (1, 14, 7); -- 취미 활동 즐기기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (1, 17, 8); -- 책 읽기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (1, 6, 9); -- 창가에서 햇살 쬐기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (1, 12, 10); -- 목표 설정하기

-- 슬픔(2)
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (2, 2, 1); -- 산책
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (2, 3, 2); -- 감사일기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (2, 1, 3); -- 명상
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (2, 7, 4); -- 친구와 통화하기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (2, 9, 5); -- 좋아하는 음악 듣기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (2, 10, 6); -- 창의적 글쓰기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (2, 11, 7); -- 자연 속에서 시간 보내기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (2, 15, 8); -- 감정 일기 쓰기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (2, 17, 9); -- 책 읽기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (2, 4, 10); -- 따뜻한 차 한 잔

-- 화남(3)
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (3, 1, 1); -- 명상
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (3, 4, 2); -- 차 한 잔
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (3, 8, 3); -- 운동으로 에너지 충전
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (3, 10, 4); -- 창의적 글쓰기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (3, 11, 5); -- 자연 속에서 시간 보내기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (3, 13, 6); -- 깊은 호흡 연습
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (3, 15, 7); -- 감정 일기 쓰기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (3, 18, 8); -- 정리 정돈
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (3, 9, 9); -- 좋아하는 음악 듣기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (3, 7, 10); -- 친구와 통화하기

-- 평온(4)
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (4, 1, 1); -- 스트레스 해소 명상
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (4, 4, 2); -- 따뜻한 차 한 잔
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (4, 6, 3); -- 창가에서 햇살 쬐기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (4, 9, 4); -- 좋아하는 음악 듣기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (4, 11, 5); -- 자연 속에서 시간 보내기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (4, 13, 6); -- 깊은 호흡 연습
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (4, 14, 7); -- 취미 활동 즐기기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (4, 17, 8); -- 책 읽기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (4, 18, 9); -- 정리 정돈
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (4, 10, 10); -- 창의적 글쓰기

-- 불안(5)
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (5, 1, 1); -- 명상
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (5, 2, 2); -- 산책
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (5, 6, 3); -- 햇살 쬐기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (5, 4, 4); -- 따뜻한 차 한 잔
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (5, 7, 5); -- 친구와 통화하기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (5, 9, 6); -- 좋아하는 음악 듣기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (5, 10, 7); -- 창의적 글쓰기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (5, 13, 8); -- 깊은 호흡 연습
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (5, 15, 9); -- 감정 일기 쓰기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (5, 18, 10); -- 정리 정돈

-- 피곤(6)
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (6, 1, 1); -- 스트레스 해소 명상
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (6, 4, 2); -- 따뜻한 차 한 잔
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (6, 6, 3); -- 창가에서 햇살 쬐기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (6, 9, 4); -- 좋아하는 음악 듣기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (6, 11, 5); -- 자연 속에서 시간 보내기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (6, 13, 6); -- 깊은 호흡 연습
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (6, 17, 7); -- 책 읽기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (6, 18, 8); -- 정리 정돈
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (6, 2, 9); -- 기분 전환 산책
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (6, 7, 10); -- 친구와 통화하기

-- 고민(7)
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (7, 10, 1); -- 창의적 글쓰기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (7, 15, 2); -- 감정 일기 쓰기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (7, 7, 3); -- 친구와 통화하기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (7, 1, 4); -- 스트레스 해소 명상
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (7, 2, 5); -- 기분 전환 산책
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (7, 11, 6); -- 자연 속에서 시간 보내기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (7, 12, 7); -- 목표 설정하기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (7, 13, 8); -- 깊은 호흡 연습
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (7, 17, 9); -- 책 읽기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (7, 18, 10); -- 정리 정돈

-- 자신감(8)
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (8, 5, 1); -- 자기 대화
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (8, 3, 2); -- 감사일기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (8, 12, 3); -- 목표 설정하기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (8, 8, 4); -- 운동으로 에너지 충전
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (8, 14, 5); -- 취미 활동 즐기기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (8, 16, 6); -- 자기 격려 메모 작성
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (8, 7, 7); -- 친구와 통화하기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (8, 9, 8); -- 좋아하는 음악 듣기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (8, 11, 9); -- 자연 속에서 시간 보내기
INSERT INTO TB_EMOTION_QUEST_RECOMM (EMOTION_ID, RECOMMEND_ID, PRIORITY) VALUES (8, 17, 10); -- 책 읽기

-- ========================================
-- 컨텐츠 추천 샘플 데이터
-- ========================================

-- 유튜브 ID만으로 컨텐츠 등록 (제목/설명은 자동 업데이트)
-- 사용자가 제공한 48개 링크 (유효하지 않은 ID 대체)
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (1, 'VQRLujxTm3c', '게임'); -- 마인크래프트 한국어 플레이
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (2, 'ZRhJT2nmvA4', '게임'); -- 배틀그라운드 한국어 스트리밍
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (3, 'ixllGOX0Evw', '게임'); -- 리그 오브 레전드 하이라이트
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (4, 'z2XS_RryJGk', '게임'); -- 오버워치 한국어 플레이
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (5, 'QaFKukn0a6g', '게임'); -- 젤다의 전설 공략
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (6, 'z2uPFxcGaSY', '게임'); -- 배틀그라운드 모바일
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (7, '5nKpApXuM1g', '게임'); -- 스타크래프트 한국어 대회
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (8, 'IC_xwAJzNKc', '게임'); -- 포트나이트 한국어 스트리밍
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (9, 'y1kWjwVKvRA', '게임'); -- 메이플스토리 플레이
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (10, 'LPkhWoYYkCA', '게임'); -- 동물의 숲 한국어 플레이
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (11, 'QhS5a85d3Zc', '게임'); -- 카트라이더 레이싱
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (12, 'TSi0iJYSQ24', '게임'); -- 피파 온라인 매치
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (13, 'dvgZkm1xWPE', '음악'); -- K-팝 댄스 커버
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (14, 'D8VEhcPeSlc', '음악'); -- 한국 발라드 모음
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (15, 'jWQx2f-CErU', '음악'); -- 한국 재즈 플레이리스트
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (16, 'JSFG-IE8n_c', '음악'); -- K-팝 히트곡 모음
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (17, 'cxhqqpVk65Q', '음악'); -- 한국 감성 피아노
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (18, 'T17AR8cVmto', '음악'); -- 한국 드라마 OST
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (19, 'CgCVZdcKcqY', '음악'); -- 한국 힙합 플레이리스트
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (20, 'yebNIHKAC4A', '음악'); -- K-팝 아이돌 무대
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (21, '3Xolk2cFzlo', '음악'); -- 한국 인디 음악
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (22, '88GkYKvnvvI', '음악'); -- 한국 어쿠스틱 음악
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (23, '983bBbJx0Mk', '음악'); -- 한국 감성 록
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (24, '38xYeot-ciM', '음악'); -- 한국 공부용 음악
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (25, 'FKHQAy0ySmc', '요리'); -- 백종원: 간단한 김치볶음밥
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (26, '3HeGP7z7s1U', '요리'); -- 자취요리신: 빠른 라볶이
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (27, 'NP5vh3RZlIM', '요리'); -- 백종원: 된장찌개
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (28, 'Es6muteo2HU', '요리'); -- 이 남자의 cook: 간단한 계란 요리
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (29, 'fEakGqFk18A', '요리'); -- 백종원: 간단한 떡볶이
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (30, '33z8FgPXupk', '요리'); -- 백종원: 김치볶음밥
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (31, 'u77d22_Llls', '요리'); -- 자취요리신: 간단한 김밥
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (32, 'f1gSRra8r48', '요리'); -- 이 남자의 cook: 간단한 파스타
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (33, '7S8w3EBgRBU', '요리'); -- 백종원: 마파두부 레시피
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (34, 'KghjuPuxT7k', '요리'); -- 자취요리신: 간단한 덮밥
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (35, 'sgW9rTUnFJA', '요리'); -- 백종원: 제육볶음 레시피
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (36, '4KyxldzXXUo', '요리'); -- 이 남자의 cook: 간단한 샌드위치
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (37, 'VGkoaHyVUdg', '자연'); -- 제주도 바다 풍경
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (38, 'YFhwEJosUsU', '자연'); -- 설악산 풍경
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (39, 'AY5qcIq5u2g', '자연'); -- 한라산 하이킹
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (40, 'lQ0fS2meTYQ', '자연'); -- 가을 단풍 풍경
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (41, 'B9VRvOKKwfs', '자연'); -- 동해 바다 풍경
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (42, 'RjTPKlKPM3Y', '자연'); -- 지리산 풍경
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (43, 'u1GSweKRC9U', '자연'); -- 강원도 숲 풍경
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (44, 'YFmV_MRSD7M', '자연'); -- 남해 풍경
INSERT INTO TB_CONTENT_REcommendations (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (45, 'RPTYBLDqBt4', '자연'); -- 백두대간 풍경
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (46, 'MUVpFPRImgA', '자연'); -- 한국 계곡 풍경
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (47, 'r9pbtgGky4g', '자연'); -- 한국 섬 풍경
INSERT INTO TB_CONTENT_RECOMMENDATIONS (CONTENT_ID, YOUTUBE_ID, THEME) VALUES (48, 'IdTRKv2jLo4', '자연'); -- 부산 해변 풍경

-- 감정별 컨텐츠 매핑 데이터
-- 행복(1) 감정: 밝고 에너지 넘치는 컨텐츠로 기분을 북돋움
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (1, 1, 1); -- 마인크래프트 플레이
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (1, 3, 2); -- 리그 오브 레전드 하이라이트
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (1, 5, 3); -- 젤다의 전설 공략
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (1, 10, 4); -- 동물의 숲 플레이
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (1, 11, 5); -- 카트라이더 레이싱
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (1, 13, 6); -- K-팝 댄스 커버
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (1, 16, 7); -- K-팝 히트곡 모음
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (1, 20, 8); -- K-팝 아이돌 무대
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (1, 25, 9); -- 백종원: 김치볶음밥
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (1, 26, 10); -- 자취요리신: 라볶이
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (1, 29, 11); -- 백종원: 떡볶이
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (1, 33, 12); -- 백종원: 마파두부

-- 슬픔(2) 감정: 위로와 공감을 주는 컨텐츠
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (2, 14, 1); -- 한국 발라드 모음
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (2, 15, 2); -- 한국 재즈 플레이리스트
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (2, 17, 3); -- 한국 감성 피아노
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (2, 18, 4); -- 한국 드라마 OST
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (2, 21, 5); -- 한국 인디 음악
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (2, 22, 6); -- 한국 어쿠스틱 음악
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (2, 24, 7); -- 한국 공부용 음악
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (2, 37, 8); -- 제주도 바다 풍경
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (2, 38, 9); -- 설악산 풍경
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (2, 40, 10); -- 가을 단풍 풍경
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (2, 42, 11); -- 지리산 풍경
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (2, 46, 12); -- 한국 계곡 풍경

-- 화남(3) 감정: 에너지 발산과 긴장 완화에 도움 되는 컨텐츠
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (3, 2, 1); -- 배틀그라운드 스트리밍
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (3, 3, 2); -- 리그 오브 레전드 하이라이트
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (3, 4, 3); -- 오버워치 플레이
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (3, 6, 4); -- 배틀그라운드 모바일
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (3, 7, 5); -- 스타크래프트 대회
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (3, 8, 6); -- 포트나이트 스트리밍
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (3, 12, 7); -- 피파 온라인 매치
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (3, 19, 8); -- 한국 힙합 플레이리스트
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (3, 23, 9); -- 한국 감성 록
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (3, 25, 10); -- 백종원: 김치볶음밥
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (3, 28, 11); -- 이 남자의 cook: 계란 요리
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (3, 35, 12); -- 백종원: 제육볶음

-- 평온(4) 감정: 마음을 안정시키고 평화를 주는 컨텐츠
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (4, 15, 1); -- 한국 재즈 플레이리스트
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (4, 17, 2); -- 한국 감성 피아노
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (4, 18, 3); -- 한국 드라마 OST
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (4, 22, 4); -- 한국 어쿠스틱 음악
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (4, 24, 5); -- 한국 공부용 음악
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (4, 27, 6); -- 백종원: 된장찌개
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (4, 37, 7); -- 제주도 바다 풍경
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (4, 38, 8); -- 설악산 풍경
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (4, 39, 9); -- 한라산 하이킹
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (4, 41, 10); -- 동해 바다 풍경
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (4, 43, 11); -- 강원도 숲 풍경
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (4, 46, 12); -- 한국 계곡 풍경

-- 불안(5) 감정: 긴장을 완화하고 안정감을 주는 컨텐츠
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (5, 14, 1); -- 한국 발라드 모음
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (5, 15, 2); -- 한국 재즈 플레이리스트
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (5, 17, 3); -- 한국 감성 피아노
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (5, 24, 4); -- 한국 공부용 음악
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (5, 27, 5); -- 백종원: 된장찌개
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (5, 30, 6); -- 백종원: 김치볶음밥
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (5, 36, 7); -- 이 남자의 cook: 샌드위치
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (5, 37, 8); -- 제주도 바다 풍경
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (5, 40, 9); -- 가을 단풍 풍경
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (5, 42, 10); -- 지리산 풍경
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (5, 44, 11); -- 남해 풍경
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (5, 48, 12); -- 부산 해변 풍경

-- 피곤(6) 감정: 휴식과 편안함을 주는 컨텐츠
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (6, 14, 1); -- 한국 발라드 모음
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (6, 15, 2); -- 한국 재즈 플레이리스트
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (6, 17, 3); -- 한국 감성 피아노
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (6, 22, 4); -- 한국 어쿠스틱 음악
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (6, 24, 5); -- 한국 공부용 음악
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (6, 27, 6); -- 백종원: 된장찌개
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (6, 30, 7); -- 백종원: 김치볶음밥
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (6, 31, 8); -- 자취요리신: 김밥
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (6, 37, 9); -- 제주도 바다 풍경
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (6, 39, 10); -- 한라산 하이킹
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (6, 43, 11); -- 강원도 숲 풍경
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (6, 47, 12); -- 한국 섬 풍경

-- 고민(7) 감정: 생각을 정리하고 창의력을 자극하는 컨텐츠
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (7, 1, 1); -- 마인크래프트 플레이
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (7, 5, 2); -- 젤다의 전설 공략
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (7, 9, 3); -- 메이플스토리 플레이
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (7, 10, 4); -- 동물의 숲 플레이
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (7, 14, 5); -- 한국 발라드 모음
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (7, 17, 6); -- 한국 감성 피아노
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (7, 21, 7); -- 한국 인디 음악
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (7, 28, 8); -- 이 남자의 cook: 계란 요리
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (7, 31, 9); -- 자취요리신: 김밥
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (7, 32, 10); -- 이 남자의 cook: 파스타
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (7, 33, 11); -- 백종원: 마파두부
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (7, 34, 12); -- 자취요리신: 덮밥

-- 자신감(8) 감정: 동기부여와 성취감을 주는 컨텐츠
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (8, 3, 1); -- 리그 오브 레전드 하이라이트
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (8, 4, 2); -- 오버워치 플레이
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (8, 7, 3); -- 스타크래프트 대회
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (8, 8, 4); -- 포트나이트 스트리밍
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (8, 11, 5); -- 카트라이더 레이싱
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (8, 12, 6); -- 피파 온라인 매치
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (8, 13, 7); -- K-팝 댄스 커버
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (8, 16, 8); -- K-팝 히트곡 모음
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (8, 19, 9); -- 한국 힙합 플레이리스트
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (8, 20, 10); -- K-팝 아이돌 무대
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (8, 25, 11); -- 백종원: 김치볶음밥
INSERT INTO TB_EMOTION_CONTENT_RECOMM (EMOTION_ID, CONTENT_ID, PRIORITY) VALUES (8, 35, 12); -- 백종원: 제육볶음

-- TB_GUIDANCE_TYPES 샘플 데이터 (MySQL/MariaDB)
INSERT INTO TB_GUIDANCE_TYPES (GUIDANCE_TYPE_NAME, DESCRIPTION)
VALUES ('스트레스', '스트레스 관리 및 해소에 대한 가이드');

INSERT INTO TB_GUIDANCE_TYPES (GUIDANCE_TYPE_NAME, DESCRIPTION)
VALUES ('불안', '불안감 해소 및 심리적 안정에 대한 가이드');

INSERT INTO TB_GUIDANCE_TYPES (GUIDANCE_TYPE_NAME, DESCRIPTION)
VALUES ('관계', '대인 관계 개선 및 소통에 대한 가이드');

INSERT INTO TB_GUIDANCE_TYPES (GUIDANCE_TYPE_NAME, DESCRIPTION)
VALUES ('자아성찰', '자기 이해 및 내면 탐색에 대한 가이드');

INSERT INTO TB_GUIDANCE_TYPES (GUIDANCE_TYPE_NAME, DESCRIPTION)
VALUES ('행복', '긍정적인 감정 증진 및 행복 추구에 대한 가이드');

INSERT INTO TB_GUIDANCE_TYPES (GUIDANCE_TYPE_NAME, DESCRIPTION)
VALUES ('우울', '우울감 극복 및 정서적 지지에 대한 가이드');

INSERT INTO TB_GUIDANCE_TYPES (GUIDANCE_TYPE_NAME, DESCRIPTION)
VALUES ('분노', '분노 조절 및 감정 표현에 대한 가이드');

INSERT INTO TB_GUIDANCE_TYPES (GUIDANCE_TYPE_NAME, DESCRIPTION)
VALUES ('슬픔', '슬픔을 다루고 애도하는 과정에 대한 가이드');

INSERT INTO TB_GUIDANCE_TYPES (GUIDANCE_TYPE_NAME, DESCRIPTION)
VALUES ('성장', '개인적 성장 및 잠재력 개발에 대한 가이드');

INSERT INTO TB_GUIDANCE_TYPES (GUIDANCE_TYPE_NAME, DESCRIPTION)
VALUES ('가족', '가족 관계 및 갈등 해결에 대한 가이드');

INSERT INTO TB_GUIDANCE_TYPES (GUIDANCE_TYPE_NAME, DESCRIPTION)
VALUES ('직장', '직장 생활 및 경력 개발에 대한 가이드');

INSERT INTO TB_GUIDANCE_TYPES (GUIDANCE_TYPE_NAME, DESCRIPTION)
VALUES ('기타', '분류되지 않은 일반적인 상담 주제에 대한 가이드');

-- TB_SIMULATION_SETTINGS에 컬럼 추가 (MySQL/MariaDB)
ALTER TABLE TB_SIMULATION_SETTINGS
    ADD COLUMN CURRENT_QUESTION_NUMBER INT COMMENT '현재 진행 중인 시뮬레이션 질문 번호';

ALTER TABLE TB_SIMULATION_SETTINGS
    ADD COLUMN TOTAL_QUESTIONS_COUNT INT COMMENT '시뮬레이션의 총 질문 개수';

ALTER TABLE TB_SIMULATION_SETTINGS
    ADD COLUMN INITIAL_STRESS_SCORE INT COMMENT '시뮬레이션 시작 전 사용자 스트레스 검사 점수';

ALTER TABLE TB_SIMULATION_SETTINGS
    ADD COLUMN INITIAL_DEPRESSION_SCORE INT COMMENT '시뮬레이션 시작 전 사용자 우울감 검사 점수';






-- 공지사항 데이터
INSERT INTO TB_NOTICES (TITLE, USER_ID, CONTENT, IMPORTANCE) VALUES
                                                                 ('시스템 점검 안내', 'user001', '2025년 1월 18일 00:00 ~ 04:00 시스템 점검이 예정되어 있습니다. 이용에 참고 바랍니다.', 'N'),
                                                                 ('신규 기능 업데이트 안내', 'user001', '금일자로 심리 분석 결과에 대한 시각화 기능이 새롭게 적용되었습니다.', 'N'),
                                                                 ('상담 시스템 업데이트 안내', 'user001', '상담 기능이 개선되어 더욱 유저 친화적인 상담이 가능해졌습니다.', 'N'),
                                                                 ('정기 점검 일정 공지', 'user001', '2025년 2월 22일 01:00 ~ 03:00 정기 점검이 예정되어 있습니다.', 'N'),
                                                                 ('벚꽃시즌 이벤트 개최 안내', 'user001', '다양한 혜택이 포함된 벚꽃시즌 이벤트가 7월 한 달간 진행됩니다.', 'N'),
                                                                 ('개인정보 처리방침 변경 안내', 'user001', '개인정보 처리방침이 2025년 5월 1일부터 변경됩니다. 꼭 확인 부탁드립니다.', 'N'),
                                                                 ('긴급 보안 패치 적용 안내', 'user001', '보안을 위해 긴급 패치를 적용하였습니다. 다시 로그인 부탁드립니다.', 'N'),
                                                                 ('사이트 디자인 업데이트 소식', 'user001', '좀 더 친근한 사이트 이용을 위해 사이트 디자인이 업데이트되었습니다.', 'N'),
                                                                 ('서비스 이용약관 개정 안내', 'user001', '2025년 6월 15일부터 새로운 약관이 적용됩니다. 꼭 확인해주세요.', 'N'),
                                                                 ('사용자 설문조사 참여 요청', 'user001', '여러분의 의견을 듣고 싶어요! 설문조사에 참여해주세요.', 'Y'),
                                                                 ('AI 상담 기능 고도화 안내', 'user001', 'AI 분석 기능이 더욱 정교해졌습니다. 많은 이용 바랍니다.', 'N'),
                                                                 ('공지사항 시스템 개편 안내', 'user001', '공지사항 관리 시스템이 개선되어 더 보기 편해졌습니다.', 'Y');


-- 시스템 로그 샘플 데이터
INSERT INTO TB_SYSTEM_LOGS (USER_ID, ACTION, SEVERITY, BEFORE_DATA, AFTER_DATA) VALUES
                                                                                    ('user003', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user004', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user005', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user006', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user007', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user008', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user009', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user010', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user011', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user012', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user013', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user014', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user015', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user016', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user017', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user018', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user019', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user020', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user021', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user022', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user023', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user024', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user025', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user026', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user027', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user028', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user029', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user030', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user031', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user032', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user033', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user034', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user035', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user036', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user037', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user038', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user039', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user040', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user041', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user042', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user043', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user044', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user045', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user046', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user047', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user048', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user049', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user050', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user051', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user052', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user053', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user054', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user055', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user056', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user057', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user058', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user059', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user060', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user061', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user062', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user063', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user064', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user065', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user066', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user067', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user068', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user069', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user070', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user071', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user072', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user102', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user101', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user098', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user090', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user094', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user102', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user098', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user098', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user102', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user102', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user099', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user088', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user097', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user094', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user094', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user088', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user098', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user093', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user091', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user092', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료'),
                                                                                    ('user001', '로그인 시도', 'INFO', NULL, '로그인 성공'),
                                                                                    ('user001', '로그인 시도', 'WARN', NULL, '로그인 실패 - 비밀번호 오류'),
                                                                                    ('user002', '로그인 시도', 'INFO', NULL, '로그인 성공'),
                                                                                    ('user002', '사용자 정보 변경', 'INFO', '이름 : 홍길수', '이름 : 홍길순'),
                                                                                    ('user002', '로그인 시도', 'WARN', NULL, '로그인 실패 - Bad credentials'),
                                                                                    ('user002', '사용자 정보 변경', 'INFO', '비밀번호 변경 전: [암호화된 상태로 생략]', '비밀번호 변경 완료'),
                                                                                    ('user001', '시스템 오류 발생', 'ERROR', NULL, 'DB 연결 실패');


-- 1. user001 로그인 성공
INSERT INTO TB_SYSTEM_LOGS (USER_ID, ACTION, SEVERITY, BEFORE_DATA, AFTER_DATA, CREATED_AT)
VALUES ('user001', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료', CURRENT_TIMESTAMP);

-- 2. user001 로그인 실패
INSERT INTO TB_SYSTEM_LOGS (USER_ID, ACTION, SEVERITY, BEFORE_DATA, AFTER_DATA, CREATED_AT)
VALUES ('user001', '로그인 시도', 'WARN', NULL, '로그인 실패 - Bad credentials', CURRENT_TIMESTAMP);

-- 4. user002 로그인 성공
INSERT INTO TB_SYSTEM_LOGS (USER_ID, ACTION, SEVERITY, BEFORE_DATA, AFTER_DATA, CREATED_AT)
VALUES ('user002', '로그인 시도', 'INFO', NULL, '로그인 성공 - AccessToken 발급 완료', CURRENT_TIMESTAMP);

-- 3. user002 사용자 정보 변경 (이름 수정)
INSERT INTO TB_SYSTEM_LOGS (USER_ID, ACTION, SEVERITY, BEFORE_DATA, AFTER_DATA, CREATED_AT)
VALUES ('user002', '사용자 정보 변경', 'INFO', '이름 : 홍길순', '이름 : 홍길수', CURRENT_TIMESTAMP);

-- 5. user002 로그인 실패
INSERT INTO TB_SYSTEM_LOGS (USER_ID, ACTION, SEVERITY, BEFORE_DATA, AFTER_DATA, CREATED_AT)
VALUES ('user002', '로그인 시도', 'WARN', NULL, '로그인 실패 - Bad credentials', CURRENT_TIMESTAMP);

-- 6. user002 사용자 정보 변경 (비밀번호 변경)
INSERT INTO TB_SYSTEM_LOGS (USER_ID, ACTION, SEVERITY, BEFORE_DATA, AFTER_DATA, CREATED_AT)
VALUES ('user002', '사용자 정보 변경', 'INFO', '비밀번호 변경 전: [암호화된 상태로 생략]', '비밀번호 변경 완료', CURRENT_TIMESTAMP);

-- 7. 시스템 오류 발생 (예: DB 연결 실패)
INSERT INTO TB_SYSTEM_LOGS (USER_ID, ACTION, SEVERITY, BEFORE_DATA, AFTER_DATA, CREATED_AT)
VALUES ('user001', '시스템 오류 발생', 'ERROR', NULL, 'DB 연결 실패: ORA-12170', CURRENT_TIMESTAMP);

-- TB_USERS에는 있지만 TB_USER_POINTS에 없는 사용자들을 0 포인트로 추가
INSERT INTO TB_USER_POINTS (USER_ID, POINTS)
SELECT U.USER_ID, 0
FROM TB_USERS U
         LEFT JOIN TB_USER_POINTS UP ON U.USER_ID = UP.USER_ID
WHERE UP.USER_ID IS NULL;




-- 심리 카드 샘플 데이터
-- INSERT INTO TB_PSYCHOLOGY_CARD (MESSAGE, KEYWORD, CARD_DESIGN_TYPE, DESIGN_COLOR_SCHEME) VALUES
--                                                                                              ('오늘은 당신에게 행운이 가득할 것입니다. 긍정적인 마음으로 하루를 시작하세요.', '행운의 별', 'FORTUNE', '#FFD700'),
--                                                                                              ('새로운 시작의 기회가 찾아올 것입니다. 용기를 가지고 도전해보세요.', '희망의 새싹', 'MOTIVATION', '#90EE90'),
--                                                                                              ('현재의 어려움은 당신을 더욱 성장시킬 것입니다. 인내심을 가지세요.', '지혜의 나무', 'ADVICE', '#8FBC8F');

-- 47. TB_DAILY_MESSAGES
CREATE TABLE TB_DAILY_MESSAGES (
                                   MESSAGE_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                   USER_ID VARCHAR(255) NOT NULL,
                                   MESSAGE_DATE DATE NOT NULL,
                                   GUIDANCE_TYPE_ID BIGINT NOT NULL,
                                   MESSAGE_CONTENT VARCHAR(1000) NOT NULL,
                                   CREATED_DATE TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,

                                   CONSTRAINT FK_DAILY_MESSAGES_GUIDANCE_TYPE
                                       FOREIGN KEY (GUIDANCE_TYPE_ID) REFERENCES TB_GUIDANCE_TYPES(GUIDANCE_TYPE_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 인덱스 생성
CREATE INDEX IDX_DAILY_MESSAGES_USER_DATE ON TB_DAILY_MESSAGES(USER_ID, MESSAGE_DATE);
CREATE INDEX IDX_DAILY_MESSAGES_DATE ON TB_DAILY_MESSAGES(MESSAGE_DATE);
CREATE INDEX IDX_DAILY_MESSAGES_GUIDANCE_TYPE ON TB_DAILY_MESSAGES(GUIDANCE_TYPE_ID);

-- 제약조건 추가
ALTER TABLE TB_DAILY_MESSAGES ADD CONSTRAINT CHK_DAILY_MESSAGES_CONTENT CHECK (LENGTH(MESSAGE_CONTENT) > 0);

-- 49. TB_PERSONALITY_ANSWERS
CREATE TABLE TB_PERSONALITY_ANSWERS (
                                        ANSWER_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                        USER_ID VARCHAR(255) NOT NULL,
                                        QUESTION_ID BIGINT NOT NULL,
                                        ANSWER_VALUE VARCHAR(50) NOT NULL,
                                        CONSTRAINT FK_PERSONALITY_ANS_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE,
                                        CONSTRAINT FK_PERSONALITY_ANS_QUESTION FOREIGN KEY (QUESTION_ID) REFERENCES TB_COMMON_QUESTIONS(QUESTION_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 50. TB_PERSONALITY_RESULTS
CREATE TABLE TB_PERSONALITY_RESULTS (
                                        PERSONALITY_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                        PERSONALITY_TEST_ID BIGINT NOT NULL,
                                        USER_ID VARCHAR(255) NOT NULL,
                                        RESULT VARCHAR(50) NOT NULL,
                                        DESCRIPTION VARCHAR(2000),
                                        MBTI_TITLE VARCHAR(100),
                                        CREATED_AT DATE DEFAULT (CURRENT_DATE) NOT NULL,
                                        CONSTRAINT FK_PERSONALITY_RES_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 51. TB_PSYCHOLOGICAL_IMAGE_ANSWERS
CREATE TABLE TB_PSYCHOLOGICAL_IMAGE_ANSWERS (
                                                ANSWER_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                                USER_ID VARCHAR(255) NOT NULL,
                                                QUESTION_ID BIGINT NOT NULL,
                                                TEST_TYPE VARCHAR(100) NOT NULL,
                                                USER_RESPONSE_TEXT LONGTEXT NOT NULL,
                                                ANSWER_DATETIME TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                                CONSTRAINT FK_PSY_IMG_ANS_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE,
                                                CONSTRAINT FK_PSY_IMG_ANS_QUESTION FOREIGN KEY (QUESTION_ID) REFERENCES TB_COMMON_QUESTIONS(QUESTION_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 52. TB_PSYCHOLOGICAL_IMAGE_RESULTS
CREATE TABLE TB_PSYCHOLOGICAL_IMAGE_RESULTS (
                                                RESULT_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                                USER_ID VARCHAR(255) NOT NULL,
                                                QUESTION_ID BIGINT NOT NULL,
                                                TEST_TYPE VARCHAR(100) NOT NULL,
                                                RAW_RESPONSE_TEXT LONGTEXT NOT NULL,
                                                AI_SENTIMENT VARCHAR(50),
                                                AI_SENTIMENT_SCORE DECIMAL(5,2),
                                                AI_CREATIVITY_SCORE DECIMAL(5,2),
                                                AI_PERSPECTIVE_KEYWORDS VARCHAR(500),
                                                AI_INSIGHT_SUMMARY LONGTEXT,
                                                SUGGESTIONS VARCHAR(2000),
                                                CREATED_AT TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
                                                CONSTRAINT FK_PSY_IMG_RES_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE,
                                                CONSTRAINT FK_PSY_IMG_RES_QUESTION FOREIGN KEY (QUESTION_ID) REFERENCES TB_COMMON_QUESTIONS(QUESTION_ID) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 53. TB_USER_ANALYSIS_SUMMARY
CREATE TABLE TB_USER_ANALYSIS_SUMMARY (
                                          USER_SUMMARY_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                                          USER_ID VARCHAR(255),
                                          LAST_UPDATED DATE DEFAULT (CURRENT_DATE),
                                          PSYCHO_IMAGE_RESULT_ID BIGINT,
                                          PERSONALITY_RESULT_ID BIGINT,
                                          PSYCHO_SCALE_RESULT_ID BIGINT,
                                          SUMMARY_ID BIGINT,
                                          SIMULATION_RESULT_ID BIGINT,
                                          ANALYSIS_COMMENT LONGTEXT,
                                          ANALYSIS_COMPLETED TINYINT(1) DEFAULT 0 NOT NULL,
                                          INDIVIDUAL_RESULTS_JSON LONGTEXT,
                                          EMOTION_ID BIGINT,
                                          DOMINANT_EMOTION VARCHAR(50),
                                          STRESS_SCORE INT,
                                          DEPRESSION_SCORE INT,
                                          CONSTRAINT FK_SUMMARY_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE CASCADE,
                                          CONSTRAINT FK_SUMMARY_PSYCHO_IMAGE FOREIGN KEY (PSYCHO_IMAGE_RESULT_ID) REFERENCES TB_PSYCHOLOGICAL_IMAGE_RESULTS(RESULT_ID) ON DELETE CASCADE,
                                          CONSTRAINT FK_SUMMARY_PERSONALITY FOREIGN KEY (PERSONALITY_RESULT_ID) REFERENCES TB_PERSONALITY_RESULTS(PERSONALITY_ID) ON DELETE CASCADE,
                                          CONSTRAINT FK_SUMMARY_PSYCHO_SCALE FOREIGN KEY (PSYCHO_SCALE_RESULT_ID) REFERENCES TB_PSYCHOLOGICAL_SCALE_RESULTS(RESULT_ID) ON DELETE CASCADE,
                                          CONSTRAINT FK_SUMMARY_COUNSELING FOREIGN KEY (SUMMARY_ID) REFERENCES TB_COUNSELING_ANALYSIS_SUMMARIES(SUMMARY_ID) ON DELETE CASCADE,
                                          CONSTRAINT FK_SUMMARY_DOMINANT_EMOTION FOREIGN KEY (EMOTION_ID) REFERENCES TB_EMOTIONS(EMOTION_ID) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 54. TB_CONTENTS
CREATE TABLE TB_CONTENTS (
                             CONTENT_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
                             USER_ID VARCHAR(255),
                             GUIDANCE_TYPE_ID BIGINT,
                             USER_SUMMARY_ID BIGINT,
                             TITLE VARCHAR(100) NOT NULL,
                             URL VARCHAR(255) NOT NULL,
                             SOURCE VARCHAR(100),
                             CONSTRAINT FK_CONTENT_USER FOREIGN KEY (USER_ID) REFERENCES TB_USERS(USER_ID) ON DELETE SET NULL,
                             CONSTRAINT FK_CONTENT_GUIDANCE_TYPE FOREIGN KEY (GUIDANCE_TYPE_ID) REFERENCES TB_GUIDANCE_TYPES(GUIDANCE_TYPE_ID) ON DELETE SET NULL,
                             CONSTRAINT FK_CONTENT_USER_SUMMARY FOREIGN KEY (USER_SUMMARY_ID) REFERENCES TB_USER_ANALYSIS_SUMMARY(USER_SUMMARY_ID) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

COMMIT;

-- 문항 데이터 삽입

-- MBTI 성격 검사 문항 (32개)
-- E (외향) / I (내향) 척도 문항 (8개)
-- 'E' 지향 문항
INSERT INTO TB_COMMON_QUESTIONS (TEST_TYPE, QUESTION_TEXT, WEIGHT, CATEGORY, SCORE_DIRECTION) VALUES
                                                                                                  ('PERSONALITY', '새로운 사람들을 만나는 것이 즐겁습니다.', 1.0, 'MBTI_E_I', 'E'),
                                                                                                  ('PERSONALITY', '그룹 활동에서 활발하게 참여하는 편입니다.', 1.0, 'MBTI_E_I', 'E'),
                                                                                                  ('PERSONALITY', '다른 사람들과 함께 있을 때 에너지를 얻습니다.', 1.0, 'MBTI_E_I', 'E'),
                                                                                                  ('PERSONALITY', '생각을 말로 표현하는 것이 글쓰기보다 쉽습니다.', 1.0, 'MBTI_E_I', 'E');

-- 'I' 지향 문항
INSERT INTO TB_COMMON_QUESTIONS (TEST_TYPE, QUESTION_TEXT, WEIGHT, CATEGORY, SCORE_DIRECTION) VALUES
                                                                                                  ('PERSONALITY', '혼자 있는 시간을 소중하게 여깁니다.', 1.0, 'MBTI_E_I', 'I'),
                                                                                                  ('PERSONALITY', '조용하고 차분한 환경에서 에너지를 충전하는 편입니다.', 1.0, 'MBTI_E_I', 'I'),
                                                                                                  ('PERSONALITY', '타인과 대화하기보다 글이나 다른 방법으로 표현하는 것이 편합니다.', 1.0, 'MBTI_E_I', 'I'),
                                                                                                  ('PERSONALITY', '많은 사람들과 함께 있을 때 쉽게 지치거나 피로감을 느낍니다.', 1.0, 'MBTI_E_I', 'I');

-- S (감각) / N (직관) 척도 문항 (8개)
-- 'S' 지향 문항
INSERT INTO TB_COMMON_QUESTIONS (TEST_TYPE, QUESTION_TEXT, WEIGHT, CATEGORY, SCORE_DIRECTION) VALUES
                                                                                                  ('PERSONALITY', '구체적이고 실용적인 사실에 근거하여 판단합니다.', 1.0, 'MBTI_S_N', 'S'),
                                                                                                  ('PERSONALITY', '현재의 경험과 직접적인 관찰을 중요하게 생각합니다.', 1.0, 'MBTI_S_N', 'S'),
                                                                                                  ('PERSONALITY', '세부사항을 놓치지 않고 꼼꼼하게 처리하는 편입니다.', 1.0, 'MBTI_S_N', 'S'),
                                                                                                  ('PERSONALITY', '새로운 것을 배울 때, 실제 사례를 통해 배우는 것을 선호합니다.', 1.0, 'MBTI_S_N', 'S');

-- 'N' 지향 문항
INSERT INTO TB_COMMON_QUESTIONS (TEST_TYPE, QUESTION_TEXT, WEIGHT, CATEGORY, SCORE_DIRECTION) VALUES
                                                                                                  ('PERSONALITY', '미래의 가능성이나 숨겨진 의미를 탐구하는 데 흥미를 느낍니다.', 1.0, 'MBTI_S_N', 'N'),
                                                                                                  ('PERSONALITY', '직관과 영감을 통해 새로운 아이디어를 잘 떠올립니다.', 1.0, 'MBTI_S_N', 'N'),
                                                                                                  ('PERSONALITY', '추상적인 개념이나 이론적인 논의를 즐기는 편입니다.', 1.0, 'MBTI_S_N', 'N'),
                                                                                                  ('PERSONALITY', '일상적인 대화보다 심오하거나 상상력이 풍부한 대화를 좋아합니다.', 1.0, 'MBTI_S_N', 'N');

-- T (사고) / F (감정) 척도 문항 (8개)
-- 'T' 지향 문항
INSERT INTO TB_COMMON_QUESTIONS (TEST_TYPE, QUESTION_TEXT, WEIGHT, CATEGORY, SCORE_DIRECTION) VALUES
                                                                                                  ('PERSONALITY', '결정을 내릴 때 논리와 객관적인 분석을 가장 중요하게 생각합니다.', 1.0, 'MBTI_T_F', 'T'),
                                                                                                  ('PERSONALITY', '비판적이고 분석적인 사고를 통해 문제를 해결하는 것을 선호합니다.', 1.0, 'MBTI_T_F', 'T'),
                                                                                                  ('PERSONALITY', '원칙과 공정성을 중요하게 여기며, 감정적인 요소에 휘둘리지 않습니다.', 1.0, 'MBTI_T_F', 'T'),
                                                                                                  ('PERSONALITY', '타인에게 솔직하고 직설적인 피드백을 주는 편입니다.', 1.0, 'MBTI_T_F', 'T');

-- 'F' 지향 문항
INSERT INTO TB_COMMON_QUESTIONS (TEST_TYPE, QUESTION_TEXT, WEIGHT, CATEGORY, SCORE_DIRECTION) VALUES
                                                                                                  ('PERSONALITY', '결정을 내릴 때 사람들의 감정과 상황적인 맥락을 깊이 고려합니다.', 1.0, 'MBTI_T_F', 'F'),
                                                                                                  ('PERSONALITY', '타인의 감정을 공감하고 이해하는 것이 중요하다고 생각합니다.', 1.0, 'MBTI_T_F', 'F'),
                                                                                                  ('PERSONALITY', '조화로운 관계를 유지하고 타인의 기분을 상하게 하지 않으려 노력합니다.', 1.0, 'MBTI_T_F', 'F'),
                                                                                                  ('PERSONALITY', '비판보다는 칭찬과 격려를 통해 타인과 소통하는 것을 선호합니다.', 1.0, 'MBTI_T_F', 'F');

-- J (판단) / P (인식) 척도 문항 (8개)
-- 'J' 지향 문항
INSERT INTO TB_COMMON_QUESTIONS (TEST_TYPE, QUESTION_TEXT, WEIGHT, CATEGORY, SCORE_DIRECTION) VALUES
                                                                                                  ('PERSONALITY', '계획을 세우고 그 계획에 따라 체계적으로 움직이는 것을 선호합니다.', 1.0, 'MBTI_J_P', 'J'),
                                                                                                  ('PERSONALITY', '정리정돈이 잘 되어 있고 마감 기한을 철저히 지킵니다.', 1.0, 'MBTI_J_P', 'J'),
                                                                                                  ('PERSONALITY', '결정을 신속하게 내리고 불확실한 상태를 불편해합니다.', 1.0, 'MBTI_J_P', 'J'),
                                                                                                  ('PERSONALITY', '미리 준비하고 예측 가능한 상황을 선호합니다.', 1.0, 'MBTI_J_P', 'J');

-- 'P' 지향 문항
INSERT INTO TB_COMMON_QUESTIONS (TEST_TYPE, QUESTION_TEXT, WEIGHT, CATEGORY, SCORE_DIRECTION) VALUES
                                                                                                  ('PERSONALITY', '자유롭고 유연하게 상황에 맞춰 행동하는 것을 즐깁니다.', 1.0, 'MBTI_J_P', 'P'),
                                                                                                  ('PERSONALITY', '계획보다는 즉흥적인 활동이나 새로운 경험을 좋아합니다.', 1.0, 'MBTI_J_P', 'P'),
                                                                                                  ('PERSONALITY', '마감 기한보다는 선택의 여지를 남겨두고 여유롭게 일하는 편입니다.', 1.0, 'MBTI_J_P', 'P'),
                                                                                                  ('PERSONALITY', '새로운 정보에 열려 있으며, 계획을 언제든 변경할 수 있습니다.', 1.0, 'MBTI_J_P', 'P');

-- 이미지-텍스트 심리 검사 문항 (10개)
INSERT INTO TB_COMMON_QUESTIONS (TEST_TYPE, QUESTION_TEXT, IMAGE_URL, WEIGHT, CATEGORY, SCORE_DIRECTION) VALUES
                                                                                                             ('PSYCHOLOGICAL_IMAGE', '어둠 속 한 줄기 빛을 향해 달려가는 이 사람을 보며 어떤 감정이나 에너지를 느끼시나요?', 'analysis1.jpg', 1.0, 'IMAGE_BASED', NULL),
                                                                                                             ('PSYCHOLOGICAL_IMAGE', '서로 다른 두 공간의 경계를 보며 어떤 단어나 느낌이 떠오르나요? 이 경계가 당신에게 어떤 의미로 다가오나요?', 'analysis2.jpg', 1.0, 'IMAGE_BASED', NULL),
                                                                                                             ('PSYCHOLOGICAL_IMAGE', '수많은 책과 고요함으로 가득한 이 공간을 보며 어떤 생각이나 느낌에 잠기게 되나요?', 'analysis3.jpg', 1.0, 'IMAGE_BASED', NULL),
                                                                                                             ('PSYCHOLOGICAL_IMAGE', '이 소용돌이치는 푸른 에너지를 보며, 당신의 마음속에 어떤 미지의 감정이나 미스터리가 떠오르나요?', 'analysis4.jpg', 1.0, 'IMAGE_BASED', NULL),
                                                                                                             ('PSYCHOLOGICAL_IMAGE', '밤하늘 아래 빛나는 하트를 함께 바라보는 두 사람에게서 어떤 관계의 감정이나 이야기를 느끼시나요?', 'analysis5.jpg', 1.0, 'IMAGE_BASED', NULL),
                                                                                                             ('PSYCHOLOGICAL_IMAGE', '어두운 숲 속을 뚫고 들어오는 빛줄기를 보며 어떤 희망이나 안도감을 느끼시나요? 이 빛은 당신에게 어떤 의미인가요?', 'analysis6.jpg', 1.0, 'IMAGE_BASED', NULL),
                                                                                                             ('PSYCHOLOGICAL_IMAGE', '자연과 인공적인 구조물이 조화된 이 공간에서 어떤 감정적인 반응이나 생각을 하시나요?', 'analysis7.jpg', 1.0, 'IMAGE_BASED', NULL),
                                                                                                             ('PSYCHOLOGICAL_IMAGE', '고요한 해변의 등대를 보며 어떤 감정이나 심리적 안정감을 느끼시나요? 이 등대는 당신에게 무엇을 의미하나요?', 'analysis8.jpg', 1.0, 'IMAGE_BASED', NULL),
                                                                                                             ('PSYCHOLOGICAL_IMAGE', '끝없이 이어지는 듯한 나선형 구조를 보며 어떤 심리적 압박감이나 해방감을 느끼시나요?', 'analysis9.jpg', 1.0, 'IMAGE_BASED', NULL),
                                                                                                             ('PSYCHOLOGICAL_IMAGE', '산속 외딴집과 길을 걷는 사람의 모습을 보며, 당신의 마음속에 어떤 자유로움이나 외로움이 떠오르나요?', 'analysis10.jpg', 1.0, 'IMAGE_BASED', NULL);

-- 우울증 검사 문항 (20개)
INSERT INTO TB_COMMON_QUESTIONS (TEST_TYPE, QUESTION_TEXT, WEIGHT, CATEGORY) VALUES
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 기분이 우울하거나 절망적이라고 느꼈습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 평소에 즐거워하던 일에 대한 관심이나 즐거움이 줄어들었습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 잠들기 어렵거나 잠을 자지 못했거나, 너무 많이 잤습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 피곤하거나 기운이 없었다고 느꼈습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 식욕이 없었거나 너무 많이 먹었습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 자신에 대해 나쁘게 느끼거나, 자신이 실패했거나 자신이나 가족을 실망시켰다고 느꼈습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 신문을 읽거나 TV를 보는 것과 같은 일상적인 일에 집중하기 어려웠습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 다른 사람들이 눈치챌 수 있을 정도로 천천히 움직이거나 말했습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 죽는 것이 더 나을 것이라고 생각하거나, 어떤 식으로든 자신을 다치게 할 생각을 했습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 불안하거나 걱정에 휩싸인다고 느꼈습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 모든 것이 큰 노력처럼 느껴졌습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 갑자기 눈물이 나거나 울고 싶다고 느꼈습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 사소한 일에도 쉽게 짜증이 나거나 화가 났습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 미래에 대해 비관적이거나 절망적이라고 느꼈습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 예전에는 즐거웠던 사회적 모임이나 활동을 피하고 싶었습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 다른 사람들로부터 소외되거나 단절된 느낌을 받았습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 간단한 결정을 내리는 것조차 어렵다고 느꼈습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 스스로가 다른 사람들에게 짐이 된다고 느꼈습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 일상적인 집안일이나 개인 위생을 돌보는 것이 힘들었습니까?', 1.0, 'DEPRESSION_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 2주 동안, 감정적으로 무감각하거나 텅 빈 느낌이 들었습니까?', 1.0, 'DEPRESSION_SCALE');

-- 스트레스 검사 문항 (20개)
INSERT INTO TB_COMMON_QUESTIONS (TEST_TYPE, QUESTION_TEXT, WEIGHT, CATEGORY) VALUES
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 예상치 못한 일 때문에 안절부절못한 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 중요한 일들을 통제할 수 없다고 느낀 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 신경이 예민해지고 스트레스를 받아서 짜증이 났던 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 자신의 개인적인 문제들을 성공적으로 다룰 수 있다고 느낀 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 당신이 해야 할 모든 일들을 성공적으로 처리할 수 있다고 확신한 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 짜증나는 일들을 통제할 수 없다고 느낀 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 당신의 방식대로 일들이 진행되지 않아 화가 난 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 해야 할 일들이 너무 많아 감당하기 어렵다고 느낀 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 어려움이 닥쳐올 때 그것을 통제할 수 있다고 느낀 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 사소한 일들에 대해 계속해서 걱정한 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 어려운 문제들이 너무 많이 쌓여서 도저히 극복할 수 없다고 느낀 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 마음을 편안하게 쉬거나 긴장을 풀기 어려웠습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 모든 일이 순조롭게 진행되고 있다고 느낀 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 사소한 일에도 쉽게 흥분하거나 당황한 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 중요한 변화에 효과적으로 대처하고 있다고 느낀 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 집중해야 할 때 머릿속이 하얘지는 경험을 한 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 안절부절못하고 가만히 있기 힘들다고 느낀 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 친구나 가족에게 평소보다 더 쉽게 화를 낸 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 뚜렷한 이유 없이 불안하거나 두려운 느낌이 든 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 스스로 통제할 수 없는 일들에 대해 계속 생각하고 있는 자신을 발견한 적이 있었습니까?', 1.0, 'STRESS_SCALE'),
                                                                                 ('PSYCHOLOGICAL_SCALE', '지난 한 달 동안, 일상적인 업무들을 잘 처리했다고 느낀 적이 있었습니까?', 1.0, 'STRESS_SCALE');

COMMIT;
