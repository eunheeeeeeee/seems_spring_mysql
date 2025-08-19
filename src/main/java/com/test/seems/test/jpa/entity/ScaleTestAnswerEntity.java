package com.test.seems.test.jpa.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;

import java.time.LocalDateTime;

@Entity
@Table(name = "TB_PSYCHOLOGICAL_SCALE_ANSWERS")
@EntityListeners(AuditingEntityListener.class)
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ScaleTestAnswerEntity {

    @PrePersist
    protected void onCreate() {
        if (answerDatetime == null) {
            answerDatetime = LocalDateTime.now();
        }
    }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY) // MariaDB용 AUTO_INCREMENT 사용
    @Column(name = "ANSWER_ID")
    private Long answerId;

    @Column(name = "USER_ID", nullable = false)
    private String userId;

    @Column(name = "QUESTION_ID", nullable = false)
    private Long questionId;

    @Column(name = "ANSWER_VALUE", nullable = false)
    private Integer answerValue;

    @Column(name = "TEST_CATEGORY", nullable = false)
    private String testCategory;

    @Column(name = "TEST_TYPE", nullable = false)
    private String testType;

    @CreatedDate
    @Column(name = "ANSWER_DATETIME", nullable = false, updatable = false)
    private LocalDateTime answerDatetime;
}
