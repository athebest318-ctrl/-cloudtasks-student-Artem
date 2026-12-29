BEGIN;

DO $$
DECLARE
    item RECORD;
    actual_name TEXT;
BEGIN
    FOR item IN
        SELECT * FROM (VALUES
            ('Повтор email',
             'INSERT INTO users(name,email) VALUES (''Test'',''student01@example.invalid'')',
             'users_email_key'),

            ('Неизвестный владелец',
             'INSERT INTO tasks(title,owner_id) VALUES (''Test'',-1)',
             'tasks_owner_fk'),

            ('Неверный статус',
             'INSERT INTO tasks(title,status,owner_id) SELECT ''Test'',''invalid'',id FROM users WHERE email=''student01@example.invalid''',
             'tasks_status_check'),

            ('Пустое название',
             'INSERT INTO tasks(title,owner_id) SELECT '''',id FROM users WHERE email=''student01@example.invalid''',
             'tasks_title_check'),

            ('Удаление владельца',
             'DELETE FROM users WHERE email=''student01@example.invalid''',
             'tasks_owner_fk')
        ) AS v(label, sql_text, expected_name)
    LOOP
        BEGIN
            EXECUTE item.sql_text;
            RAISE EXCEPTION 'FAIL: %', item.label;
        EXCEPTION
            WHEN unique_violation OR foreign_key_violation OR check_violation THEN
                GET STACKED DIAGNOSTICS actual_name = CONSTRAINT_NAME;

                IF actual_name IS DISTINCT FROM item.expected_name THEN
                    RAISE EXCEPTION 'Неожиданное ограничение: %', actual_name;
                END IF;

                RAISE NOTICE 'PASS: % (%)', item.label, actual_name;
        END;
    END LOOP;
END $$;

ROLLBACK;