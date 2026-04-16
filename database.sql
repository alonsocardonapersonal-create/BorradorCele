CREATE DATABASE LimpiezaPublicaMatamoros;
GO

USE LimpiezaPublicaMatamoros;
GO

CREATE TABLE FOLIO (
    id INT PRIMARY KEY IDENTITY(1,1),
    ultimo_folio INT NOT NULL DEFAULT 500
);
GO

INSERT INTO FOLIO (ultimo_folio) VALUES (500);
GO

CREATE TABLE DESPACHADOR (
    id_despachador INT PRIMARY KEY IDENTITY(1,1),
    nombre NVARCHAR(100) NOT NULL
);
GO

INSERT INTO DESPACHADOR (nombre) VALUES 
('nombre de despachador 1'),
('nombre de despachador 2');
GO

CREATE TABLE TIPO_UNIDAD (
    id_tipo INT PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL
);
GO

INSERT INTO TIPO_UNIDAD (id_tipo, nombre) VALUES 
(1, 'volteo'),
(2, 'redilas 12 de marzo'),
(3, 'compactadores trisa');
GO

CREATE TABLE UNIDAD (
    id_unidad INT PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL,
    id_tipo INT NOT NULL,
    FOREIGN KEY (id_tipo) REFERENCES TIPO_UNIDAD(id_tipo)
);
GO

INSERT INTO UNIDAD (id_unidad, nombre, id_tipo) VALUES 
(1, 'volteo', 1),
(2, 'volteo', 1),
(3, 'volteo', 1),
(4, 'redilas 12 de marzo', 2),
(5, 'redilas 12 de marzo', 2),
(6, 'redilas 12 de marzo', 2),
(7, 'redilas 12 de marzo', 2),
(8, 'compactadores trisa', 3),
(9, 'compactadores trisa', 3),
(10, 'compactadores trisa', 3);
GO

CREATE TABLE CHOFER (
    id_chofer INT PRIMARY KEY IDENTITY(1,1),
    nombre NVARCHAR(100) NOT NULL
);
GO

INSERT INTO CHOFER (nombre) VALUES 
('nombre de chofer 1'),
('nombre de chofer 2');
GO

CREATE TABLE RUTAS (
    id_ruta INT PRIMARY KEY IDENTITY(1,1),
    nombre NVARCHAR(100) NOT NULL
);
GO

INSERT INTO RUTAS (nombre) VALUES 
('1.- 3'),
('2.- 8'),
('3.- 11');
GO

CREATE TABLE COLONIAS (
    id_colonia INT PRIMARY KEY IDENTITY(1,1),
    id_ruta INT NOT NULL,
    nombre NVARCHAR(200) NOT NULL,
    habitantes INT NOT NULL,
    porcentaje DECIMAL(5,2) NOT NULL DEFAULT 100.00,
    FOREIGN KEY (id_ruta) REFERENCES RUTAS(id_ruta)
);
GO

INSERT INTO COLONIAS (id_ruta, nombre, habitantes, porcentaje) VALUES 
(1, 'Colonia 1 Ruta 3', 1500, 100.00),
(1, 'Colonia 2 Ruta 3', 2000, 100.00),
(1, 'Colonia 3 Ruta 3', 1800, 100.00),
(2, 'Colonia 1 Ruta 8', 2500, 100.00),
(2, 'Colonia 2 Ruta 8', 3000, 100.00),
(3, 'Colonia 1 Ruta 11', 1200, 100.00),
(3, 'Colonia 2 Ruta 11', 1500, 100.00),
(3, 'Colonia 3 Ruta 11', 1800, 100.00),
(3, 'Colonia 4 Ruta 11', 2000, 100.00);
GO

CREATE TABLE DETALLE_DIARIO (
    id_registro INT PRIMARY KEY IDENTITY(1,1),
    id_folio INT NOT NULL,
    fecha_orden DATE NOT NULL,
    fecha_captura DATETIME NOT NULL,
    turno INT NOT NULL CHECK (turno BETWEEN 1 AND 4),
    id_tipo_unidad INT,
    id_unidad INT,
    id_ruta INT,
    id_chofer INT,
    id_despachador INT,
    cantidad_kg DECIMAL(10,2),
    ruta_terminada_porcentaje DECIMAL(5,2),
    comentarios NVARCHAR(500),
    num_puches INT,
    km_salir DECIMAL(10,2),
    km_entrar DECIMAL(10,2),
    total_km DECIMAL(10,2),
    diesel_iniciar DECIMAL(10,2),
    diesel_terminar DECIMAL(10,2),
    diesel_cargado DECIMAL(10,2),
    anio INT,
    mes INT,
    dia INT,
    colonias INT,
    suma_porcentaje_atendida DECIMAL(5,2),
    porcentaje_realizado DECIMAL(5,2),
    usuario NVARCHAR(100),
    FOREIGN KEY (id_tipo_unidad) REFERENCES TIPO_UNIDAD(id_tipo),
    FOREIGN KEY (id_unidad) REFERENCES UNIDAD(id_unidad),
    FOREIGN KEY (id_ruta) REFERENCES RUTAS(id_ruta),
    FOREIGN KEY (id_chofer) REFERENCES CHOFER(id_chofer),
    FOREIGN KEY (id_despachador) REFERENCES DESPACHADOR(id_despachador)
);
GO

CREATE TABLE DETALLE_COLONIAS (
    id INT PRIMARY KEY IDENTITY(1,1),
    id_registro INT NOT NULL,
    id_colonia INT NOT NULL,
    porcentaje_realizado DECIMAL(5,2),
    FOREIGN KEY (id_registro) REFERENCES DETALLE_DIARIO(id_registro),
    FOREIGN KEY (id_colonia) REFERENCES COLONIAS(id_colonia)
);
GO

CREATE PROCEDURE sp_ObtenerNuevoFolio
AS
BEGIN
    UPDATE FOLIO SET ultimo_folio = ultimo_folio + 1;
    SELECT ultimo_folio FROM FOLIO WHERE id = 1;
END
GO

CREATE PROCEDURE sp_ObtenerUnidadesPorTipo
    @id_tipo INT
AS
BEGIN
    SELECT id_unidad, nombre FROM UNIDAD WHERE id_tipo = @id_tipo;
END
GO

CREATE PROCEDURE sp_ObtenerColoniasPorRuta
    @id_ruta INT
AS
BEGIN
    SELECT id_colonia, nombre, habitantes, porcentaje 
    FROM COLONIAS 
    WHERE id_ruta = @id_ruta
    ORDER BY id_colonia;
END
GO

CREATE PROCEDURE sp_GuardarDetalleDiario
    @id_folio INT,
    @fecha_orden DATE,
    @fecha_captura DATETIME,
    @turno INT,
    @id_tipo_unidad INT,
    @id_unidad INT,
    @id_ruta INT,
    @id_chofer INT,
    @id_despachador INT,
    @cantidad_kg DECIMAL(10,2),
    @ruta_terminada_porcentaje DECIMAL(5,2),
    @comentarios NVARCHAR(500),
    @num_puches INT,
    @km_salir DECIMAL(10,2),
    @km_entrar DECIMAL(10,2),
    @total_km DECIMAL(10,2),
    @diesel_iniciar DECIMAL(10,2),
    @diesel_terminar DECIMAL(10,2),
    @diesel_cargado DECIMAL(10,2),
    @anio INT,
    @mes INT,
    @dia INT,
    @colonias INT,
    @suma_porcentaje_atendida DECIMAL(5,2),
    @porcentaje_realizado DECIMAL(5,2),
    @usuario NVARCHAR(100)
AS
BEGIN
    INSERT INTO DETALLE_DIARIO (
        id_folio, fecha_orden, fecha_captura, turno, id_tipo_unidad, id_unidad, id_ruta, id_chofer, id_despachador,
        cantidad_kg, ruta_terminada_porcentaje, comentarios, num_puches, km_salir, km_entrar, total_km,
        diesel_iniciar, diesel_terminar, diesel_cargado, anio, mes, dia, colonias, suma_porcentaje_atendida,
        porcentaje_realizado, usuario
    )
    VALUES (
        @id_folio, @fecha_orden, @fecha_captura, @turno, @id_tipo_unidad, @id_unidad, @id_ruta, @id_chofer, @id_despachador,
        @cantidad_kg, @ruta_terminada_porcentaje, @comentarios, @num_puches, @km_salir, @km_entrar, @total_km,
        @diesel_iniciar, @diesel_terminar, @diesel_cargado, @anio, @mes, @dia, @colonias, @suma_porcentaje_atendida,
        @porcentaje_realizado, @usuario
    );
    
    SELECT SCOPE_IDENTITY() AS id_registro;
END
GO
