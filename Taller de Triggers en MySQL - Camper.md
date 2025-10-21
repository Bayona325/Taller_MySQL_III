## Taller de Triggers en MySQL

### Objetivo

El objetivo de este taller es aprender a crear y utilizar *triggers* en MySQL para realizar tareas automáticas en la base de datos, como auditoría de cambios, validaciones de datos, y manejo de lógica de negocio.

Base de Datos: Gestión de Empleados y Salarios

En este taller, se trabajará con una base de datos llamada `empresa`, que tiene tablas para gestionar empleados y sus salarios, así como una tabla de auditoría para rastrear cambios.

### Paso 1: Crear la Base de Datos y Tablas

Ejecuta el siguiente script para crear la base de datos `empresa` y las tablas `empleados`, `salarios` y `auditoria_salarios`.

```sql
CREATE DATABASE IF NOT EXISTS empresa;
USE empresa;

-- Tabla de empleados
CREATE TABLE empleados (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(50) NOT NULL,
    posicion VARCHAR(50),
    fecha_contratacion DATE
);

-- Tabla de salarios
CREATE TABLE salarios (
    id INT PRIMARY KEY AUTO_INCREMENT,
    empleado_id INT,
    salario DECIMAL(10, 2) NOT NULL,
    fecha_ultima_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (empleado_id) REFERENCES empleados(id)
);

-- Tabla de auditoría de cambios en salarios
CREATE TABLE auditoria_salarios (
    id INT PRIMARY KEY AUTO_INCREMENT,
    empleado_id INT,
    salario_anterior DECIMAL(10, 2),
    nuevo_salario DECIMAL(10, 2),
    fecha_cambio TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

```

### Paso 2: Insertar Datos de Ejemplo

Agrega algunos datos de ejemplo a las tablas `empleados` y `salarios`:

```sql
INSERT INTO empleados (nombre, posicion, fecha_contratacion) VALUES 
('Carlos Gómez', 'Gerente', '2018-04-10'),
('Laura Pérez', 'Analista', '2020-07-15');

INSERT INTO salarios (empleado_id, salario) VALUES 
(1, 5000.00),
(2, 3000.00);
```

### Ejercicios de Triggers

#### Ejercicio 1: Crear un Trigger `AFTER INSERT` para Auditoría de Salarios

Crear un trigger llamado `after_insert_salario` que registre un cambio en la tabla `auditoria_salarios` cada vez que se inserte un nuevo salario para un empleado.

#### Ejercicio 2: Crear un Trigger `BEFORE UPDATE` para Validar Aumento de Salario

Crear un trigger llamado `before_update_salario` que valide que el nuevo salario de un empleado no sea menor que el salario actual.

#### Ejercicio 3: Crear un Trigger `AFTER UPDATE` para Registrar Cambios en el Salario

Crear un trigger llamado `after_update_salario` que registre en la tabla `auditoria_salarios` cada vez que se actualice el salario de un empleado.

#### Ejercicio 4: Crear un Trigger `AFTER DELETE` para Manejar la Eliminación de Salarios

Crear un trigger llamado `after_delete_salario` que registre en la tabla `auditoria_salarios` cuando se elimine un salario, indicando que el nuevo salario es `0.00`.

Ejercicio Final: Crear un Reporte de Auditoría Completo

Crea una consulta para mostrar un informe de auditoría de cambios en los salarios, incluyendo el nombre del empleado, el salario anterior, el nuevo salario, y la fecha de cada cambio.