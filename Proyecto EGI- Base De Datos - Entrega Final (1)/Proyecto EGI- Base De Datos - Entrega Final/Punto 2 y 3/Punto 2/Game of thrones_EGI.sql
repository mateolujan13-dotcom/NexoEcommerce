DROP DATABASE IF EXISTS GAME_OF_THRONES;
CREATE DATABASE GAME_OF_THRONES;
USE GAME_OF_THRONES; 

CREATE TABLE Reino(
	nombre VARCHAR(100) PRIMARY KEY,
	habitantes INT,
	continente VARCHAR(100),
	region VARCHAR(50)
);


CREATE TABLE Casa(
	nombre VARCHAR(100) PRIMARY KEY,
	lema VARCHAR(200),
    animal_emblema VARCHAR(50),
    color_emblema VARCHAR(50),
    fecha_fundación INT,
    religion VARCHAR(100),
    reino_nombre VARCHAR(100),
    FOREIGN KEY (reino_nombre) REFERENCES Reino(nombre)
);

CREATE TABLE Personaje (
	nombre VARCHAR(100),
    anio_nacimiento INT,
    bastardo BOOLEAN,
    estatus VARCHAR(50),
    casa_nombre VARCHAR(100),
    especie_nombre VARCHAR(100),
	PRIMARY KEY (nombre, anio_nacimiento),
    FOREIGN KEY (casa_nombre) REFERENCES Casa(nombre)
);

CREATE TABLE Especie(
	nombre_cientifico varchar(100) PRIMARY KEY,
    habilidades TEXT,
    hostil boolean,
    extinta boolean
);
    
CREATE TABLE Castillo(
	nombre varchar(100),
    reino_nombre varchar(100),
    tipo_fortificacion varchar(100),
    sirvientes int,
    Primary key (nombre, reino_nombre),
    Foreign key (reino_nombre) references Reino(nombre)
);
    
CREATE TABLE Guerra(
	lugar varchar(100),
    anio INT,
    muertes INT,
    primary key (lugar,anio)
);
    
create table Participa(
	Casa_nombre varchar(100),
    lugar varchar(100),
    anio int,
    gano boolean,
    primary key(casa_nombre, lugar, anio),
    foreign key (casa_nombre) references Casa (nombre),
    foreign key (lugar, anio) references Guerra (lugar,anio)
    );
    
  create table profesion(
	nombre varchar (100) primary key,
    tipo varchar(100),
    maestro varchar(100)
);
    
 create table Personaje_profesin(
	personaje_nombre varchar(100),
    personaje_anio int,
    profesion_nombre varchar(100),
    fecha_inicio int,
    primary key (personaje_nombre, personaje_anio, profesion_nombre),
    foreign key (personaje_nombre, personaje_anio)
    references personaje(nombre,anio_nacimiento),
    foreign key(profesion_nombre)references profesion(nombre)
  );
  
  create table parentesco (
	hijo_nombre varchar (100),
    hijo_anio int,
    padre_nombre varchar(100),
    padre_anio int,
    madre_nombre varchar(100),
    madre_anio int,
    primary key (hijo_nombre, hijo_anio),
    foreign key(hijo_nombre, hijo_anio) references personaje (nombre, anio_nacimiento)
    );
    
    insert into Reino values ('Norte', 500000, 'Westeros', 'Norte');
    insert into Reino values ('Roca Casterly',300000,'westeros','oeste');
    
    insert into Casa values ('Stark','se acerca el invierno','lobo','gris',8000,'antiguos dioses','norte');
    insert into Casa values ('Lannister','oye mi rugido','Leon','Dorado',6000,'Sieste Dioses','Roca Casaterly');
    
    
    insert into Especie values ('Humano','inteligencia','false','false');
    insert into Especie values ('caminante Blanco','magia de hielo',true,false);

    insert into Personaje values ('Eddgard stark',263,false,'vivo','stark','humano');		
	INSERT INTO Personaje VALUES('Robb Stark', 283, false, 'muerto', 'Stark', 'Humano');
	INSERT INTO Personaje VALUES('Cersei Lannister', 266, false, 'vivo', 'Lannister', 'Humano');

	INSERT INTO Castillo VALUES('Winterfell', 'Norte', 'Fortaleza', 500);
	INSERT INTO Castillo VALUES('Roca Casterly', 'Roca Casterly', 'Fortaleza', 800);

	INSERT INTO Guerra VALUES('Desembarco del rey', 298, 10000);
	INSERT INTO Guerra VALUES('El Norte', 299, 5000);

	INSERT INTO Participa VALUES('Stark', 'El Norte', 299, true);
	INSERT INTO Participa VALUES('Lannister', 'El Norte', 299, false);


	INSERT INTO Profesion VALUES('Guerrero', 'Militar', 'Maestro Aemon');
	INSERT INTO Profesion VALUES('Rey', 'Politico', 'Consejo Real');

	INSERT INTO Personaje_Profesion VALUES('Robb Stark', 283, 'Rey', 299);

	INSERT INTO Parentesco VALUES ('Robb Stark', 283,'Eddard Stark', 263, NULL, NULL);

SELECT*FROM Personaje;

select*from personaje
WHERE estatus='vivo';

-- Listar personajes vivos del norte
 
SELECT p.nombre, p.anio_nacimiento, c.nombre AS casa
FROM Personaje p
JOIN Casa c ON p.casa_nombre = c.nombre
JOIN Reino r ON c.reino_nombre = r.nombre
WHERE r.nombre = 'Norte' AND p.estatus = 'vivo';

 -- mostrar casas que ganaron guerras
 
 SELECT DISTINCT c.nombre AS casa_ganadora
FROM Casa c
JOIN Participa p ON c.nombre = p.Casa_nombre
WHERE p.gano = true;

-- Personajes sin profesión

SELECT p.nombre, p.anio_nacimiento
FROM Personaje p
LEFT JOIN Personaje_profesin pp 
    ON p.nombre = pp.personaje_nombre 
    AND p.anio_nacimiento = pp.personaje_anio
WHERE pp.profesion_nombre IS NULL;

-- Hijos de un personaje

SELECT hijo_nombre, hijo_anio
FROM parentesco
WHERE padre_nombre = 'Eddard Stark' OR madre_nombre = 'Eddard Stark';

-- contar personajes por casa

SELECT casa_nombre, COUNT(*) AS cantidad_de_personajes
FROM Personaje
GROUP BY casa_nombre;