package com.test.seems.emotion.jpa.repository;

import com.test.seems.emotion.jpa.entity.EmotionLog;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;
import java.util.Optional;

@Repository
public interface EmotionLogRepository extends JpaRepository<EmotionLog, Long> {
    // 사용자별 감정 로그 조회 (최근활동용) - userId 속성 사용
    List<EmotionLog> findByUserIdOrderByCreatedAtDesc(String userId);
    
    // 오늘의 감정 조회 (MariaDB): 오늘 00:00 ~ 내일 00:00 범위 내 최신 1건
    @Query(value = "SELECT * FROM TB_EMOTION_LOGS WHERE USER_ID = :userId AND DATE(CREATED_AT) = CURDATE() ORDER BY CREATED_AT DESC, EMOTION_LOG_ID DESC LIMIT 1", nativeQuery = true)
    Optional<EmotionLog> findTodayEmotionByUserId(@Param("userId") String userId);

    // 가장 최근 감정 조회 (MariaDB)
    @Query(value = "SELECT * FROM TB_EMOTION_LOGS WHERE USER_ID = :userId ORDER BY CREATED_AT DESC, EMOTION_LOG_ID DESC LIMIT 1", nativeQuery = true)
    Optional<EmotionLog> findLatestEmotionByUserId(@Param("userId") String userId);

    // 사용자별 감정 로그 조회: 동시간대 보조 정렬 보장
    @Query("SELECT e FROM EmotionLog e WHERE e.userId = :userId ORDER BY e.createdAt DESC, e.emotionLogId DESC")
    List<EmotionLog> findUserLogsOrderByCreatedAtAndIdDesc(@Param("userId") String userId);

    // admin 대시보드 감정기록 통계
    @Query("""
    SELECT FUNCTION('DATE_FORMAT', e.createdAt, '%x-%v') AS week,
           COUNT(e.emotionLogId) AS count
    FROM EmotionLog e
    GROUP BY FUNCTION('DATE_FORMAT', e.createdAt, '%x-%v')
    ORDER BY FUNCTION('DATE_FORMAT', e.createdAt, '%x-%v')
""")
    List<Map<String, Object>> getWeeklyEmotionStats();

    @Query("SELECT COUNT(e) FROM EmotionLog e")
    long countTotalEmotionLogs();
}