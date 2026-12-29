BEGIN;

DO $$
DECLARE
    actual_name TEXT;
BEGIN
    BEGIN
        INSERT INTO tasks (title, priority, owner_id)
        SELECT 'Проверка приоритета', 'urgent', id
        FROM users WHERE email = 'student01@example.invalid';

        RAISE EXCEPTION 'FAIL: недопустимый приоритет принят';

    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS actual_name = CONSTRAINT_NAME;

        IF actual_name IS DISTINCT FROM 'tasks_priority_check' THEN
            RAISE EXCEPTION 'Неожиданное ограничение: %', actual_name;
        END IF;

        RAISE NOTICE 'PASS: %', actual_name;
    END;
END $$;

ROLLBACK;