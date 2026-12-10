-- Centro Médico Alborada | Grupo 1 | Pruebas de Jorge
-- Ejecutar después de instalar Alborada(1).sql, en una copia de prácticas.
-- Seleccionar un bloque completo por vez (hasta GO). No sustituye al script original.
USE Alborada;
GO
-- EVIDENCIA 01: instalación y objetos
SELECT DB_NAME() AS BaseDatos, SYSDATETIME() AS FechaPrueba,
       SERVERPROPERTY('ProductVersion') AS VersionSQL;
SELECT name AS Tabla FROM sys.tables WHERE is_ms_shipped = 0 ORDER BY name;
SELECT COUNT(*) AS TotalTablas FROM sys.tables WHERE is_ms_shipped = 0;
SELECT name AS Procedimiento FROM sys.procedures WHERE is_ms_shipped = 0;
SELECT name AS [Trigger] FROM sys.triggers WHERE is_ms_shipped = 0;
GO
-- EVIDENCIA 02: claves primarias, foráneas e índice filtrado
SELECT OBJECT_NAME(parent_object_id) AS Tabla, name AS ClavePrimaria
FROM sys.key_constraints WHERE type = 'PK' ORDER BY Tabla;
SELECT OBJECT_NAME(parent_object_id) AS Tabla, name AS ClaveForanea,
       OBJECT_NAME(referenced_object_id) AS TablaReferenciada
FROM sys.foreign_keys ORDER BY Tabla;
SELECT name AS Indice, is_unique AS EsUnico, filter_definition AS Filtro
FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.CitaMedica')
AND name = N'UQ_Cita_FranjaVigente';
GO
-- EVIDENCIA 03: horarios de demostración y ocupación inicial
SELECT d.fecha, m.colegiatura, co.codigo AS Consultorio,
       CONVERT(time(0), f.inicio) AS Inicio, CONVERT(time(0), f.fin) AS Fin,
       c.codigo AS Cita, c.estado, p.codigoPaciente
FROM dbo.FranjaHoraria f
JOIN dbo.DiaAgenda d ON d.idDia = f.idDia
JOIN dbo.AgendaMedica a ON a.idAgenda = d.idAgenda
JOIN dbo.Medico m ON m.idUsuario = a.idMedico
JOIN dbo.Consultorio co ON co.idConsultorio = f.idConsultorio
LEFT JOIN dbo.CitaMedica c ON c.idFranja = f.idFranja AND c.estado <> N'Cancelada'
LEFT JOIN dbo.Paciente p ON p.idUsuario = c.idPaciente
ORDER BY f.inicio;
GO
-- EVIDENCIA 04: reserva válida de PAC-02 en la franja de 09:30.
-- Se revierte al terminar para conservar el escenario inicial.
IF NOT EXISTS (SELECT 1 FROM dbo.FranjaHoraria WHERE idFranja = '00000000-0000-4000-8000-000000000012' AND inicio > SYSDATETIME())
    THROW 52000, N'La franja de demostración falta o ya pasó. Revisar fecha de instalación.', 1;
BEGIN TRY
    BEGIN TRAN;
    DECLARE @paciente uniqueidentifier = (SELECT idUsuario FROM dbo.Paciente WHERE codigoPaciente = N'PAC-02');
    DECLARE @codigo nvarchar(40);
    EXEC dbo.GestionarCita @accion = N'Reserva', @actor = @paciente,
         @paciente = @paciente, @franja = '00000000-0000-4000-8000-000000000012', @codigo = @codigo OUTPUT;
    SELECT c.codigo, p.codigoPaciente, f.inicio, f.fin, c.estado
    FROM dbo.CitaMedica c JOIN dbo.Paciente p ON p.idUsuario = c.idPaciente
    JOIN dbo.FranjaHoraria f ON f.idFranja = c.idFranja WHERE c.codigo = @codigo;
    SELECT c.codigo, h.tipoCambio, h.motivo, h.franjaNueva
    FROM dbo.HistorialCambioCita h JOIN dbo.CitaMedica c ON c.idCita = h.idCita WHERE c.codigo = @codigo;
    ROLLBACK;
    SELECT COUNT(*) AS CitasDePruebaDespuesDeRollback FROM dbo.CitaMedica WHERE codigo = @codigo;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    THROW;
END CATCH;
GO
-- EVIDENCIA 05: rechazo de reserva en la franja de ALB-DEMO-01 (09:00).
IF NOT EXISTS (SELECT 1 FROM dbo.CitaMedica c JOIN dbo.FranjaHoraria f ON f.idFranja = c.idFranja
    WHERE c.codigo = N'ALB-DEMO-01' AND c.estado = N'Confirmada'
    AND f.idFranja = '00000000-0000-4000-8000-000000000011' AND f.inicio > SYSDATETIME())
    THROW 52001, N'El escenario ALB-DEMO-01 ya no está en su estado inicial futuro.', 1;
BEGIN TRY
    BEGIN TRAN;
    DECLARE @paciente uniqueidentifier = (SELECT idUsuario FROM dbo.Paciente WHERE codigoPaciente = N'PAC-02');
    DECLARE @codigo nvarchar(40);
    EXEC dbo.GestionarCita @accion = N'Reserva', @actor = @paciente,
         @paciente = @paciente, @franja = '00000000-0000-4000-8000-000000000011', @codigo = @codigo OUTPUT;
    ROLLBACK;
    SELECT N'FALLO: la operación no fue rechazada' AS Resultado;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK;
    SELECT ERROR_NUMBER() AS NumeroError, ERROR_MESSAGE() AS Mensaje,
        CASE WHEN ERROR_NUMBER() = 51008 THEN N'Rechazo esperado' ELSE N'Error distinto al esperado' END AS Resultado;
END CATCH;
SELECT codigo, estado, idFranja FROM dbo.CitaMedica
WHERE idFranja = '00000000-0000-4000-8000-000000000011' AND estado <> N'Cancelada';
GO
-- EVIDENCIA 06: integridad de restricciones y ausencia de duplicados
SELECT idFranja, COUNT(*) AS CitasNoCanceladas
FROM dbo.CitaMedica WHERE estado <> N'Cancelada'
GROUP BY idFranja HAVING COUNT(*) > 1;
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
GO