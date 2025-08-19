

package com.test.seems.counseling.jpa.repository;

import com.test.seems.counseling.jpa.entity.CounselingSessionEntity;
import com.test.seems.user.jpa.entity.UserEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;
import java.util.Optional;

@Repository
public interface CounselingSessionRepository extends JpaRepository<CounselingSessionEntity, Long> {
    List<CounselingSessionEntity> findByUserOrderByCreatedAtDesc(UserEntity user);
    
    // UserActivityService에서 사용하는 메소드
    List<CounselingSessionEntity> findByUser_UserIdOrderByCreatedAtDesc(String userId);
    Optional<CounselingSessionEntity> findTopByUserOrderByCreatedAtDesc(UserEntity user);



    // admin 대시보드 상담 통계
    @Query("""
    SELECT FUNCTION('DATE_FORMAT', c.createdAt, '%x-%v') AS week,
           COUNT(c.sessionId) AS count
    FROM CounselingSessionEntity c
    GROUP BY FUNCTION('DATE_FORMAT', c.createdAt, '%x-%v')
    ORDER BY FUNCTION('DATE_FORMAT', c.createdAt, '%x-%v')
""")
    List<Map<String, Object>> getWeeklyCounselingStats();

    @Query("SELECT COUNT(c) FROM CounselingSessionEntity c")
    long countTotalCounselingLogs();

    boolean existsByUser_UserId(String userId);

}
