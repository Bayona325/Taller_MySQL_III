
-- ===============================================================
-- TALLER DE TRIGGERS EN MYSQL - GESTIÓN DE EMPLEADOS Y SALARIOS
-- ===============================================================

-- Paso 1: Creación de la base de datos y tablas
CREATE DATABASE IF NOT EXISTS empresa;
USE empresa;

-- Tabla de empleados
CREATE TABLE IF NOT EXISTS empleados (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(50) NOT NULL,
    posicion VARCHAR(50),
    fecha_contratacion DATE
);

-- Tabla de salarios
CREATE TABLE IF NOT EXISTS salarios (
    id INT PRIMARY KEY AUTO_INCREMENT,
    empleado_id INT,
    salario DECIMAL(10, 2) NOT NULL,
    fecha_ultima_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (empleado_id) REFERENCES empleados(id)
);

-- Tabla de auditoría de cambios en salarios
CREATE TABLE IF NOT EXISTS auditoria_salarios (
    id INT PRIMARY KEY AUTO_INCREMENT,
    empleado_id INT,
    salario_anterior DECIMAL(10, 2),
    nuevo_salario DECIMAL(10, 2),
    fecha_cambio TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Paso 2: Insertar datos de ejemplo
INSERT INTO empleados (nombre, posicion, fecha_contratacion) VALUES 
('Carlos Gómez', 'Gerente', '2018-04-10'),
('Laura Pérez', 'Analista', '2020-07-15');

INSERT INTO salarios (empleado_id, salario) VALUES 
(1, 5000.00),
(2, 3000.00);

-- ===============================================================
-- EJERCICIO 1: Trigger AFTER INSERT para auditoría de salarios
-- ===============================================================
DELIMITER //
CREATE TRIGGER after_insert_salario
AFTER INSERT ON salarios
FOR EACH ROW
BEGIN
    INSERT INTO auditoria_salarios (empleado_id, salario_anterior, nuevo_salario)
    VALUES (NEW.empleado_id, 0.00, NEW.salario);
END //
DELIMITER ;

-- ===============================================================
-- EJERCICIO 2: Trigger BEFORE UPDATE para validar aumento de salario
-- ===============================================================
DELIMITER //
CREATE TRIGGER before_update_salario
BEFORE UPDATE ON salarios
FOR EACH ROW
BEGIN
    IF NEW.salario < OLD.salario THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Error: el nuevo salario no puede ser menor que el salario actual.';
    END IF;
END //
DELIMITER ;

-- ===============================================================
-- EJERCICIO 3: Trigger AFTER UPDATE para registrar cambios en el salario
-- ===============================================================
DELIMITER //
CREATE TRIGGER after_update_salario
AFTER UPDATE ON salarios
FOR EACH ROW
BEGIN
    IF NEW.salario <> OLD.salario THEN
        INSERT INTO auditoria_salarios (empleado_id, salario_anterior, nuevo_salario)
        VALUES (NEW.empleado_id, OLD.salario, NEW.salario);
    END IF;
END //
DELIMITER ;

-- ===============================================================
-- EJERCICIO 4: Trigger AFTER DELETE para manejar eliminación de salarios
-- ===============================================================
DELIMITER //
CREATE TRIGGER after_delete_salario
AFTER DELETE ON salarios
FOR EACH ROW
BEGIN
    INSERT INTO auditoria_salarios (empleado_id, salario_anterior, nuevo_salario)
    VALUES (OLD.empleado_id, OLD.salario, 0.00);
END //
DELIMITER ;

-- ===============================================================
-- EJERCICIO FINAL: Reporte de auditoría completo
-- ===============================================================
SELECT e.nombre AS empleado,
       a.salario_anterior,
       a.nuevo_salario,
       a.fecha_cambio
FROM auditoria_salarios a
JOIN empleados e ON e.id = a.empleado_id
ORDER BY a.fecha_cambio DESC;
