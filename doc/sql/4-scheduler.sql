-- =============================================================================
-- TreeLink DBMS_SCHEDULER 등록 스크립트
-- [사전 권한] TREELINK 계정에 CREATE JOB 권한 필요 (GRANT CREATE JOB TO TREELINK;)
-- =============================================================================

-- 1. 만료일 도달 업체 서류 정리 잡 (매일 00:00 실행)
BEGIN
  DBMS_SCHEDULER.CREATE_JOB(
    job_name        => 'JOB_EXPIRE_FILE',
    job_type        => 'STORED_PROCEDURE',
    job_action      => 'PROC_EXPIRE_FILE',
    start_date      => TRUNC(SYSDATE + 1),
    repeat_interval => 'FREQ=DAILY; BYHOUR=0; BYMINUTE=0; BYSECOND=0',
    enabled         => TRUE,
    comments        => '만료일 도달 업체 서류(COMPANY_DOC) 이력 기록 및 FILE_INFO 삭제'
  );
END;
/

-- 2. 미제출 평가 서류 및 매핑 누락 고아 파일 정리 잡 (매일 00:10 실행)
BEGIN
  DBMS_SCHEDULER.CREATE_JOB(
    job_name        => 'JOB_CLEAN_ORPHAN_FILE',
    job_type        => 'STORED_PROCEDURE',
    job_action      => 'PROC_CLEAN_ORPHAN_FILE',
    start_date      => TRUNC(SYSDATE + 1) + INTERVAL '10' MINUTE,
    repeat_interval => 'FREQ=DAILY; BYHOUR=0; BYMINUTE=10; BYSECOND=0',
    enabled         => TRUE,
    comments        => '미연결 평가 서류(EVALUATION_DOC.HISTORY_NO IS NULL) 및 고아 파일 정리'
  );
END;
/
