
-- 1. CREACIÓN DE TABLA DE PRUEBA
CREATE TABLE cuentas (
    id SERIAL PRIMARY KEY,
    titular VARCHAR(100),
    saldo NUMERIC(10,2)
);

INSERT INTO cuentas (titular, saldo) VALUES
('Alice', 1000.00),
('Bob', 1500.00);

SELECT * FROM cuentas;

-- 2. PRUEBA NIVEL READ COMMITTED

/* SESIÓN 1: Inicia el Begin e indica que la transaccion esta
 en un nivel de aislamiento Read Committed */
BEGIN;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
-- Posterior a esto actualiza un registro de saldo de la tabla cuentas
UPDATE cuentas SET saldo = saldo - 100 WHERE id = 1;

-- SESIÓN 2 : Inicia la transaccion en un nivel Read committed
BEGIN;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
/* Al consultar el saldo, este no se vera actualizado 
 Esto es debido a que en la sesión 1 no se confirmó
 la modificacion con un commit; */
SELECT saldo FROM cuentas WHERE id = 1;

-- 3. PRUEBA NIVEL SERIALIZABLE

-- SESIÓN 1
BEGIN;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT saldo FROM cuentas WHERE id = 1;

-- SESIÓN 2
BEGIN;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
UPDATE cuentas SET saldo = saldo + 200 WHERE id = 1;
COMMIT;

/* SESIÓN 1 intenta actualizar sin exito debido a la
   actualización en la sesión 2, nos dará error de
   serialización */
    
UPDATE cuentas SET saldo = saldo - 50 WHERE id = 1;

-- Puede generar error de serialización
COMMIT;

-- Uso de savepoint

BEGIN;

-- En este ejemplo restamos 200 correctamente
UPDATE cuentas SET saldo = saldo - 200 WHERE id = 1;

 /* Creamos punto de guardado como un checkpoint
    para la transacción */
SAVEPOINT punto1;

-- Hacemos una operación problemática 
UPDATE cuentas SET saldo = saldo - 5000 WHERE id = 1;

-- Decidimos deshacer solo la última operación
ROLLBACK TO punto1;

/* Confirmamos lo válido 
   de esta manera, al hacer rollback to punto1
   se regresa al estado en donde usamos el savepoint punto1*/
COMMIT;

-- Uso de LOCK y NOWAIT

-- SESION 1
BEGIN;
LOCK TABLE cuentas IN ACCESS EXCLUSIVE MODE;
--Sin hacer ningún commit
--Sesion 2
LOCK TABLE cuentas IN ACCESS EXCLUSIVE MODE NOWAIT;