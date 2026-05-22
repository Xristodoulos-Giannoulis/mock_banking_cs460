CREATE OR REPLACE PROCEDURE log_transfer (
    p_src       IN VARCHAR2,
    p_dst       IN VARCHAR2,
    p_amount    IN NUMBER,
    p_fee       IN NUMBER,
    p_status    IN VARCHAR2,
    p_err_code  IN NUMBER,
    p_err_msg   IN VARCHAR2
)
AS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN

    INSERT INTO transfer_log (
        log_id,
        src_iban,
        dst_iban,
        amount,
        fee,
        status,
        err_code,
        err_msg,
        logged_at
    )
    VALUES (
        seq_log_id.NEXTVAL,
        p_src,
        p_dst,
        p_amount,
        p_fee,
        p_status,
        p_err_code,
        p_err_msg,
        SYSTIMESTAMP
    );

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
END;
/