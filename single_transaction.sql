DECLARE
    v_balance accounts.balance%TYPE;
    v_src_status accounts.status%TYPE;
    v_dst_status accounts.status%TYPE;
    v_src_account_type accounts.account_type%TYPE;

BEGIN

    SELECT balance, status, account_type
    INTO v_balance, v_src_status, v_src_account_type
    FROM accounts
    WHERE iban = 'GR1601101250000000012300697'
    FOR UPDATE;

    SELECT status
    INTO v_dst_status
    FROM accounts
    WHERE iban = 'GR1601101250000000012300696'
    FOR UPDATE;

    SAVEPOINT before_anything;

    IF v_src_status <> 'ACTIVE' THEN
        RAISE_APPLICATION_ERROR(-20001, 'Source not ACTIVE');
    END IF;

    IF v_dst_status <> 'ACTIVE' THEN
        RAISE_APPLICATION_ERROR(-20002, 'Destination not ACTIVE');
    END IF;

    IF v_src_account_type = 'LOAN' THEN
        RAISE_APPLICATION_ERROR(-20003, 'LOAN cannot be source account');
    END IF;

    UPDATE accounts
    SET balance = balance - 300
    WHERE iban = 'GR1601101250000000012300697';

    UPDATE accounts
    SET balance = balance + 300
    WHERE iban = 'GR1601101250000000012300696';

    SAVEPOINT before_fee;

    UPDATE accounts
    SET balance = balance - 3
    WHERE iban = 'GR1601101250000000012300697';

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO before_anything;
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/