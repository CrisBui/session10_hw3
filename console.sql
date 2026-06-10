CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    position VARCHAR(100),
    salary NUMERIC(12, 2)
);

CREATE TABLE employees_log (
    log_id SERIAL PRIMARY KEY,
    employee_id INT,
    operation VARCHAR(10) NOT NULL,
    old_data TEXT,
    new_data TEXT,
    change_time TIMESTAMP DEFAULT NOW()
);

-- 1
CREATE OR REPLACE FUNCTION log_employee_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        INSERT INTO employees_log (employee_id, operation, old_data, new_data)
        VALUES (NEW.id, 'INSERT', NULL, ROW(NEW.*)::TEXT);
        RETURN NEW;
        
    ELSIF (TG_OP = 'UPDATE') THEN
        INSERT INTO employees_log (employee_id, operation, old_data, new_data)
        VALUES (NEW.id, 'UPDATE', ROW(OLD.*)::TEXT, ROW(NEW.*)::TEXT);
        RETURN NEW;
        
    ELSIF (TG_OP = 'DELETE') THEN
        INSERT INTO employees_log (employee_id, operation, old_data, new_data)
        VALUES (OLD.id, 'DELETE', ROW(OLD.*)::TEXT, NULL);
        RETURN OLD;
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_employee_audit
AFTER INSERT OR UPDATE OR DELETE ON employees
FOR EACH ROW
EXECUTE FUNCTION log_employee_changes();

-- 2
INSERT INTO employees (name, position, salary) VALUES ('Nguyễn Văn A', 'Developer', 1500.00);

UPDATE employees SET salary = 1800.00 WHERE name = 'Nguyễn Văn A';

DELETE FROM employees WHERE name = 'Nguyễn Văn A';

SELECT * FROM employees_log;
