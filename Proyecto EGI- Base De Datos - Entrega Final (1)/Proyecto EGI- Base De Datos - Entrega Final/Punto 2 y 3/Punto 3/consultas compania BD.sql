USE compania;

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