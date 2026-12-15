-- =============================================================================
-- TreeLink 파일 수명주기 및 고아 파일 메타데이터 정리 프로시저
--
-- [참고]
--   Oracle DB 프로시저는 AWS S3 버킷 객체를 직접 삭제할 수 없으므로,
--   본 프로시저는 만료·미연결 파일의 메타데이터를 FILE_INFO에서 삭제하고
--   FILE_HISTORY에 이력(EXPIRED / UNUSED)을 기록하는 역할까지 담당한다.
--   실제 S3 고아 파일 물리 삭제는 FILE_HISTORY(FILE_NO IS NULL,
--   ACTION IN ('DELETED', 'EXPIRED', 'UNUSED'))의 SAVE_PATH / CHANGED_NAME을
--   기준으로 별도 백엔드 배치(AWS SDK deleteObject) 또는 S3 수명주기 정책에서 수행한다.
-- =============================================================================


-- -----------------------------------------------------------------------------
-- 1. PROC_EXPIRE_FILE
--    만료일(COMPANY_DOC.EXPIRE_ON)이 도래한 업체 서류를 FILE_HISTORY에
--    EXPIRED 이력으로 기록한 뒤 FILE_INFO에서 삭제한다.
--    (COMPANY_DOC는 ON DELETE CASCADE, 기존 FILE_HISTORY.FILE_NO는 ON DELETE SET NULL)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE PROC_EXPIRE_FILE AS
  TYPE t_file_no_tab IS TABLE OF FILE_INFO.FILE_NO%TYPE;
  v_file_nos t_file_no_tab;
BEGIN
  -- 만료일이 오늘 이하인 업체 서류의 FILE_NO 수집
  SELECT DISTINCT FI.FILE_NO
  BULK COLLECT INTO v_file_nos
  FROM FILE_INFO FI
  INNER JOIN COMPANY_DOC CD ON CD.FILE_NO = FI.FILE_NO
  WHERE CD.EXPIRE_ON IS NOT NULL
    AND TRUNC(CD.EXPIRE_ON) <= TRUNC(SYSDATE);

  IF v_file_nos.COUNT > 0 THEN
    -- 1) FILE_HISTORY에 만료 이력(EXPIRED) 기록
    FORALL i IN 1 .. v_file_nos.COUNT
      INSERT INTO FILE_HISTORY (
        FILE_NO,
        ORIGINAL_NAME,
        CHANGED_NAME,
        SAVE_PATH,
        ACTION,
        ACTION_AT,
        ACTION_BY
      )
      SELECT
        NULL,
        FI.ORIGINAL_NAME,
        FI.CHANGED_NAME,
        FI.SAVE_PATH,
        'EXPIRED',
        SYSDATE,
        NULL
      FROM FILE_INFO FI
      WHERE FI.FILE_NO = v_file_nos(i);

    -- 2) FILE_INFO에서 메타데이터 삭제 (COMPANY_DOC 자동 연쇄 삭제)
    FORALL i IN 1 .. v_file_nos.COUNT
      DELETE FROM FILE_INFO
      WHERE FILE_NO = v_file_nos(i);
  END IF;

  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE;
END PROC_EXPIRE_FILE;
/


-- -----------------------------------------------------------------------------
-- 2. PROC_CLEAN_ORPHAN_FILE
--    최초 등록(ACTION = 'ACTIVE') 후 24시간 이상 경과한 파일 중
--      (1) 평가 제출 없이 중단되어 EVALUATION_DOC.HISTORY_NO가 NULL로 남은 파일
--      (2) COMPANY_DOC, EVALUATION_DOC 어느 매핑 테이블에도 속하지 않은 고아 파일
--    을 FILE_HISTORY에 UNUSED 이력으로 기록한 뒤 FILE_INFO에서 삭제한다.
--    (EVALUATION_DOC는 ON DELETE CASCADE, 기존 FILE_HISTORY.FILE_NO는 ON DELETE SET NULL)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE PROC_CLEAN_ORPHAN_FILE AS
  TYPE t_file_no_tab IS TABLE OF FILE_INFO.FILE_NO%TYPE;
  v_file_nos t_file_no_tab;
BEGIN
  -- 작업 중인 최신 업로드를 보호하기 위해 등록 후 1일(24시간) 이상 경과한 고아 파일만 수집
  SELECT DISTINCT FI.FILE_NO
  BULK COLLECT INTO v_file_nos
  FROM FILE_INFO FI
  WHERE EXISTS (
    SELECT 1
    FROM FILE_HISTORY FH
    WHERE FH.FILE_NO = FI.FILE_NO
      AND FH.ACTION = 'ACTIVE'
      AND FH.ACTION_AT <= SYSDATE - 1
  )
  AND (
    -- 평가 서류 업로드 후 평가 제출을 취소해 HISTORY_NO가 비어 있는 행
    EXISTS (
      SELECT 1
      FROM EVALUATION_DOC ED
      WHERE ED.FILE_NO = FI.FILE_NO
        AND ED.HISTORY_NO IS NULL
    )
    -- 어떤 도메인 매핑 테이블에도 연결되지 않은 고립 파일
    OR (
      NOT EXISTS (
        SELECT 1
        FROM COMPANY_DOC CD
        WHERE CD.FILE_NO = FI.FILE_NO
      )
      AND NOT EXISTS (
        SELECT 1
        FROM EVALUATION_DOC ED
        WHERE ED.FILE_NO = FI.FILE_NO
      )
    )
  );

  IF v_file_nos.COUNT > 0 THEN
    -- 1) FILE_HISTORY에 미사용(UNUSED) 이력 기록
    FORALL i IN 1 .. v_file_nos.COUNT
      INSERT INTO FILE_HISTORY (
        FILE_NO,
        ORIGINAL_NAME,
        CHANGED_NAME,
        SAVE_PATH,
        ACTION,
        ACTION_AT,
        ACTION_BY
      )
      SELECT
        NULL,
        FI.ORIGINAL_NAME,
        FI.CHANGED_NAME,
        FI.SAVE_PATH,
        'UNUSED',
        SYSDATE,
        NULL
      FROM FILE_INFO FI
      WHERE FI.FILE_NO = v_file_nos(i);

    -- 2) FILE_INFO에서 메타데이터 삭제 (EVALUATION_DOC 자동 연쇄 삭제)
    FORALL i IN 1 .. v_file_nos.COUNT
      DELETE FROM FILE_INFO
      WHERE FILE_NO = v_file_nos(i);
  END IF;

  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE;
END PROC_CLEAN_ORPHAN_FILE;
/
