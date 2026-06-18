/*EGI punto 3
integrantes: Alejandro Diaz, Leonardo Milow, Josue Aguirre, Mateo Lujan, Rocio Avezon
*/
-- creacion de la base de datos
DROP DATABASE IF EXISTS compania;
CREATE DATABASE compania;
USE compania;


-- creacion de las tablas de la base de datos

CREATE TABLE EMPLEADO (
    NSS         INT           NOT NULL PRIMARY KEY,
    NOMBREP     VARCHAR(50)   NOT NULL,
    INIC        CHAR(1),
    APELLIDO    VARCHAR(50)   NOT NULL,
    FECHAN      DATE,
    DIRECCION   VARCHAR(100),
    SEXO        CHAR(1)       CHECK (SEXO IN ('M', 'F')),
    SALARIO     DECIMAL(10,2),
    NSSSUPER    INT,
    ND          INT,
    FOREIGN KEY (NSSSUPER) REFERENCES EMPLEADO(NSS)
);



CREATE TABLE DEPARTAMENTO (
    NUMEROD      INT          NOT NULL PRIMARY KEY,
    NOMBRED      VARCHAR(50)  NOT NULL,
    NSSGTE       INT,
    FECHAINICGTE DATE,
    FOREIGN KEY (NSSGTE) REFERENCES EMPLEADO(NSS)
);

CREATE TABLE LUGARES_DEPTOS (
    NUMEROD  INT          NOT NULL,
    LUGARD   VARCHAR(50)  NOT NULL,
    PRIMARY KEY (NUMEROD, LUGARD),
    FOREIGN KEY (NUMEROD) REFERENCES DEPARTAMENTO(NUMEROD)
);



CREATE TABLE PROYECTO (
    NUMEROP  INT          NOT NULL PRIMARY KEY,
    NOMBREP  VARCHAR(50)  NOT NULL,
    LUGARP   VARCHAR(50),
    NUMD     INT,
    FOREIGN KEY (NUMD) REFERENCES DEPARTAMENTO(NUMEROD)
);



CREATE TABLE TRABAJA_EN (
    NSSE  INT            NOT NULL,
    NUMP  INT            NOT NULL,
    HORAS DECIMAL(5,1),
    PRIMARY KEY (NSSE, NUMP),
    FOREIGN KEY (NSSE) REFERENCES EMPLEADO(NSS),
    FOREIGN KEY (NUMP) REFERENCES PROYECTO(NUMEROP)
);



CREATE TABLE DEPENDIENTE (
    NSSE               INT          NOT NULL,
    NOMBRE_DEPENDIENTE VARCHAR(50)  NOT NULL,
    SEXO               CHAR(1)      CHECK (SEXO IN ('M', 'F')),
    FECHAN             DATE,
    PARENTESCO         VARCHAR(20),
    PRIMARY KEY (NSSE, NOMBRE_DEPENDIENTE),
    FOREIGN KEY (NSSE) REFERENCES EMPLEADO(NSS)
);


-- insercion de datos a las tablas


INSERT INTO EMPLEADO (NSS, NOMBREP, INIC, APELLIDO, FECHAN, DIRECCION, SEXO, SALARIO, NSSSUPER, ND) VALUES
(888665555, 'Jaime',     'E', 'Botello',  '1927-11-10', 'Sorgo 450, Higueras, MX',    'M', 55000, NULL,       1),
(333445555, 'Federico',  'T', 'Vizcarra', '1945-12-08', 'Valle 638, Higueras, MX',    'M', 40000, 888665555, 5),
(987654321, 'Jazmín',    'S', 'Valdés',   '1931-06-20', 'Bravo 291, Belén, MX',       'F', 43000, 888665555, 4),
(123456789, 'José',      'B', 'Silva',    '1955-01-09', 'Fresnos 731, Higueras, MX',  'M', 30000, 333445555, 5),
(666884444, 'Ramón',     'K', 'Nieto',    '1952-09-15', 'Espiga 875, Heras, MX',      'M', 38000, 333445555, 5),
(453453453, 'Josefa',    'A', 'Esparza',  '1962-07-31', 'Rosas 5631, Higueras, MX',   'F', 25000, 333445555, 5),
(999887777, 'Alicia',    'J', 'Zapata',   '1958-07-19', 'Catillo 3321, Sucre, MX',    'F', 25000, 987654321, 4),
(987987987, 'Ahmed',     'V', 'Jabbar',   '1959-03-29', 'Dalias 980, Higueras, MX',   'M', 25000, 987654321, 4);

INSERT INTO DEPARTAMENTO (NUMEROD, NOMBRED, NSSGTE, FECHAINICGTE) VALUES
(1, 'Dirección',      888665555, '1971-06-19'),
(4, 'Administración', 987654321, '1985-01-01'),
(5, 'Investigación',  333445555, '1978-05-22');


INSERT INTO LUGARES_DEPTOS (NUMEROD, LUGARD) VALUES
(1, 'Higueras'),
(4, 'Santiago'),
(5, 'Belén'),
(5, 'Sacramento'),
(5, 'Higueras');


INSERT INTO PROYECTO (NUMEROP, NOMBREP, LUGARP, NUMD) VALUES
(1,  'ProductoX',          'Belén',      5),
(2,  'ProductoY',          'Sacramento', 5),
(3,  'ProductoZ',          'Higueras',   5),
(10, 'Automatización',     'Santiago',   4),
(20, 'Reorganización',     'Higueras',   1),
(30, 'Nuevasprestaciones', 'Santiago',   4);


INSERT INTO TRABAJA_EN (NSSE, NUMP, HORAS) VALUES
(123456789, 1,  32.5),
(123456789, 2,  7.5),
(666884444, 3,  40.0),
(453453453, 1,  20.0),
(453453453, 2,  20.0),
(333445555, 2,  10.0),
(333445555, 3,  10.0),
(333445555, 10, 10.0),
(333445555, 20, 10.0),
(999887777, 30, 30.0),
(999887777, 10, 10.0),
(987987987, 10, 35.0),
(987987987, 30, 5.0),
(987654321, 30, 20.0),
(987654321, 20, 15.0),
(888665555, 20, NULL);


INSERT INTO DEPENDIENTE (NSSE, NOMBRE_DEPENDIENTE, SEXO, FECHAN, PARENTESCO) VALUES
(333445555, 'Alicia',    'F', '1976-04-05', 'HIJA'),
(333445555, 'Teodoro',   'M', '1973-10-25', 'HIJO'),
(333445555, 'Jobita',    'F', '1948-05-03', 'CÓNYUGE'),
(987654321, 'Abdiel',    'M', '1932-02-29', 'CÓNYUGE'),
(123456789, 'Miguel',    'M', '1978-01-01', 'HIJO'),
(123456789, 'Alicia',    'F', '1978-12-31', 'HIJA'),
(123456789, 'Elizabeth', 'F', '1957-05-05', 'CÓNYUGE');

-- Actualizamos la fk de ND de empleado por si se insertaron antes de tener los datos de DEPARTAMENTO
ALTER TABLE EMPLEADO
    ADD FOREIGN KEY (ND) REFERENCES DEPARTAMENTO(NUMEROD);
    
-- Consultas del Ejercicio 5
-- 1. Obtener todos los datos de los empleados
SELECT * FROM EMPLEADO;

-- 2. Obtener los nombres y apellidos de los empleados
SELECT NOMBREP, APELLIDO FROM EMPLEADO;

-- 3. Obtener el nombre de todos los empleados y el lugar del Departamento de las personas que trabajan para el departamento “Dirección”.
SELECT E.NOMBREP, E.APELLIDO, LD.LUGARD
FROM EMPLEADO E
JOIN DEPARTAMENTO D ON E.ND = D.NUMEROD
JOIN LUGARES_DEPTOS LD ON D.NUMEROD = LD.NUMEROD
WHERE D.NOMBRED = 'Dirección';

-- 4. Obtener los nombres de los empleados (sin repetición) que trabajan en  a. "ProductoX" o "ProductoY"
SELECT DISTINCT E.NOMBREP, E.APELLIDO
FROM EMPLEADO E
JOIN TRABAJA_EN TE ON E.NSS = TE.NSSE
JOIN PROYECTO P ON TE.NUMP = P.NUMEROP
WHERE P.NOMBREP IN ('ProductoX', 'ProductoY');

-- 5. Obtener el salario mayor, menor y promedio de los empleados del departamento "Administración"
SELECT 
    MAX(E.SALARIO) AS SALARIO_MAYOR,
    MIN(E.SALARIO) AS SALARIO_MENOR,
    AVG(E.SALARIO) AS SALARIO_PROMEDIO
FROM EMPLEADO E
JOIN DEPARTAMENTO D ON E.ND = D.NUMEROD
WHERE D.NOMBRED = 'Administración';

-- 6. Obtener nombre, apellido y nombre del departamento de los empleados con sueldo mayor a 25000 y menor a 40000, ordenados en forma descendente
SELECT E.NOMBREP, E.APELLIDO, D.NOMBRED
FROM EMPLEADO E
JOIN DEPARTAMENTO D ON E.ND = D.NUMEROD
WHERE E.SALARIO > 25000 AND E.SALARIO < 40000
ORDER BY E.SALARIO DESC;

-- 7. Obtener la fecha de nacimiento de los dependientes de los empleados que trabajan en Santiago
SELECT D.NOMBRE_DEPENDIENTE, D.FECHAN
FROM DEPENDIENTE D
JOIN EMPLEADO E ON D.NSSE = E.NSS
JOIN LUGARES_DEPTOS LD ON E.ND = LD.NUMEROD
WHERE LD.LUGARD = 'Santiago';

-- 8. Obtener los nombres y apellidos de los gerentes de cada departamento ordenados según su fecha de inicio como gerente
SELECT E.NOMBREP, E.APELLIDO, D.NOMBRED, D.FECHAINICGTE
FROM EMPLEADO E
JOIN DEPARTAMENTO D ON E.NSS = D.NSSGTE
ORDER BY D.FECHAINICGTE ASC;

-- 9. Obtener la suma total de horas empleadas por el proyecto N° 30
SELECT SUM(HORAS) AS TOTAL_HORAS
FROM TRABAJA_EN
WHERE NUMP = 30;

-- 10. Obtener la cantidad de empleados asignados al proyecto "Automatización"
SELECT COUNT(TE.NSSE) AS CANTIDAD_EMPLEADOS
FROM TRABAJA_EN TE
JOIN PROYECTO P ON TE.NUMP = P.NUMEROP
WHERE P.NOMBREP = 'Automatización';

-- 11. Obtener los nombres y apellidos de los empleados que NO pertenecen al departamento "Administración"
SELECT E.NOMBREP, E.APELLIDO
FROM EMPLEADO E
JOIN DEPARTAMENTO D ON E.ND = D.NUMEROD
WHERE D.NOMBRED <> 'Administración';

-- 12. Obtener el promedio de los sueldos agrupados por departamento
SELECT D.NOMBRED, AVG(E.SALARIO) AS PROMEDIO_SUELDO
FROM EMPLEADO E
JOIN DEPARTAMENTO D ON E.ND = D.NUMEROD
GROUP BY D.NOMBRED;



