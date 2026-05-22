CREATE OR REPLACE PROCEDURE transfer_funds (
    p_src_iban IN accounts.iban%TYPE,
    p_dst_iban IN accounts.iban%TYPE,
    p_amount   IN accounts.balance%TYPE,
    p_status   OUT VARCHAR2,
    p_err_msg  OUT VARCHAR2
)
AS
    v_src_balance        accounts.balance%TYPE;
    v_src_status         accounts.status%TYPE;
    v_dst_status         accounts.status%TYPE;
    v_src_account_type   accounts.account_type%TYPE;
    v_src_currency       accounts.currency%TYPE;
    v_dst_currency       accounts.currency%TYPE;
    v_src_cust_id        accounts.cust_id%TYPE;
    v_daily_limit        customers.daily_limit%TYPE;
    v_today_total        NUMBER := 0;

    e_src_not_found      EXCEPTION;
    e_dst_not_found      EXCEPTION;
    e_src_not_active     EXCEPTION;
    e_dst_not_active     EXCEPTION;
    e_src_is_loan        EXCEPTION;
    e_currency_mismatch  EXCEPTION;
    e_invalid_amount     EXCEPTION;
    e_limit_exceeded     EXCEPTION;

    e_check_violated     EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_check_violated, -2290);

BEGIN

    SAVEPOINT before_transfer;

    SELECT balance,
           status,
           account_type,
           currency,
           cust_id
    INTO v_src_balance,
         v_src_status,
         v_src_account_type,
         v_src_currency,
         v_src_cust_id
    FROM accounts
    WHERE iban = p_src_iban
    FOR UPDATE;

    SELECT status,
           currency
    INTO v_dst_status,
         v_dst_currency
    FROM accounts
    WHERE iban = p_dst_iban
    FOR UPDATE;

    SELECT daily_limit
    INTO v_daily_limit
    FROM customers
    WHERE cust_id = v_src_cust_id
    FOR UPDATE;

    SELECT NVL(SUM(amount), 0)
    INTO v_today_total
    FROM transfer_log
    WHERE src_iban = p_src_iban
      AND status = 'SUCCESS'
      AND TRUNC(logged_at) = TRUNC(SYSDATE);

    log_transfer(p_src_iban, p_dst_iban, p_amount, 0, 'SUCCESS', NULL, NULL);

    IF v_src_status <> 'ACTIVE' THEN
        RAISE e_src_not_active;
    END IF;

    IF v_dst_status <> 'ACTIVE' THEN
        RAISE e_dst_not_active;
    END IF;

    IF v_src_account_type = 'LOAN' THEN
        RAISE e_src_is_loan;
    END IF;

    IF v_src_currency <> v_dst_currency THEN
        RAISE e_currency_mismatch;
    END IF;

    IF p_amount <= 0 THEN
        RAISE e_invalid_amount;
    END IF;

    IF v_today_total + p_amount > v_daily_limit THEN
        RAISE e_limit_exceeded;
    END IF;

    UPDATE accounts
    SET balance = balance - p_amount
    WHERE iban = p_src_iban;

    UPDATE accounts
    SET balance = balance + p_amount
    WHERE iban = p_dst_iban;


    p_status := 'OK';
    p_err_msg := NULL;
    
    COMMIT;

EXCEPTION

    WHEN NO_DATA_FOUND THEN
        ROLLBACK TO before_transfer;
        p_status := 'NOT_FOUND';
        p_err_msg := 'Source or destination account not found';

    WHEN e_src_not_active THEN
        ROLLBACK TO before_transfer;
        RAISE_APPLICATION_ERROR(-20001, 'Source account not ACTIVE');

    WHEN e_dst_not_active THEN
        ROLLBACK TO before_transfer;
        RAISE_APPLICATION_ERROR(-20002, 'Destination account not ACTIVE');

    WHEN e_src_is_loan THEN
        ROLLBACK TO before_transfer;
        RAISE_APPLICATION_ERROR(-20003, 'LOAN account cannot be source');

    WHEN e_currency_mismatch THEN
        ROLLBACK TO before_transfer;
        RAISE_APPLICATION_ERROR(-20004, 'Currency mismatch');

    WHEN e_invalid_amount THEN
        ROLLBACK TO before_transfer;
        RAISE_APPLICATION_ERROR(-20005, 'Amount must be greater than zero');

    WHEN e_limit_exceeded THEN
        ROLLBACK TO before_transfer;
        RAISE_APPLICATION_ERROR(-20006, 'Daily transfer limit exceeded');

    WHEN e_check_violated THEN
        ROLLBACK TO before_transfer;
        p_status := 'CHECK_FAIL';
        p_err_msg := SQLERRM;

    WHEN OTHERS THEN
        ROLLBACK;

        p_status := 'ERROR';
    
        p_err_msg := 'Error code ' || SQLCODE ||
                      ', message: ' || SQLERRM ||
                      ', location: ' || DBMS_UTILITY.FORMAT_ERROR_BACKTRACE;
END;
/