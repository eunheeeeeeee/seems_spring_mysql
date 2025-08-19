// com/test/seems/simulation/jpa/repository/SimulationUserResultRepository.java
package com.test.seems.simulation.jpa.repository;

import com.test.seems.simulation.jpa.entity.SimulationUserResultEntity;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface SimulationUserResultRepository extends JpaRepository<SimulationUserResultEntity, Long> {

    // ✅ 사용자 결과 중복 저장을 막기 위해 이 메서드가 필요합니다.
    Optional<SimulationUserResultEntity> findBySettingId(Long settingId);

    // ✅ 사용자 최신 완료 결과 1건을 안정적으로 조회 (설정 JOIN + 정렬)
    @Query("""
           select ur
             from SimulationUserResultEntity ur
             join SimulationSettingEntity s
               on s.settingId = ur.settingId
            where s.userId = :userId
              and s.status = 'COMPLETED'
            order by ur.createdAt desc, ur.userResultId desc
           """)
    Page<SimulationUserResultEntity> findLatestByUserId(@Param("userId") String userId, Pageable pageable);
}