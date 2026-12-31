# Centro Médico Alborada

## Vista interactiva

Prueba la agenda de PAC-02 sin ingresar información personal. El prototipo muestra cuatro semanas a partir de mañana en Lima, permite reservar, reprogramar y cancelar, y marca las 09:00 como ocupadas en medicina general. Los nombres, los horarios y los cierres son ficticios. El estado se reinicia al recargar.

Abre [demo/index.html](demo/index.html) desde una copia descargada del repositorio. También puedes ejecutar `python -m http.server 8000` en la raíz y entrar a http://localhost:8000/demo/. Los archivos están incluidos y funcionan sin instalar dependencias. La demostración es independiente de SQL Server y no modifica la base de datos.

Sistema de reserva de citas médicas — Evaluación Integral
ISIL · Análisis y Diseño de Sistemas Avanzados · NRC 4626 · Grupo 1

Continuación de la PA4. El proyecto cubre consulta externa, reserva, reprogramación, cancelación, gestión de agenda, llegada y atención administrativa.

## Estructura
- `base-datos/`: instalación y pruebas SQL Server.
- `diagramas/`: diagramas de secuencia, componentes y despliegue.
- `prototipos/`: cinco interfaces funcionales.
- `documentacion/`: informe y control de entregables.
- `evidencias/`: capturas de ejecución y pruebas.

## Estado de integración
- SQL: script de instalación y pruebas disponibles localmente. Se observó una reserva válida revertida y rechazo de horario ocupado (51008). Las seis capturas individuales de Jorge quedan por incorporar.
- Recepción y atención: fuentes HTML y seis capturas recibidas en INTEGRAL.rar; simulación local, sin conexión SQL verificada.
- Cancelación: diagrama recibido, pendiente de revisión final.
- Disponibilidad/reserva, Mis citas, Gestión de agenda y secuencia de reprogramación: no localizados en el RAR.
- Componentes, despliegue y secuencia de llegada/atención: pendientes de incorporar.
- Las evidencias de requisitos no funcionales se registrarán tras revisar los resultados reales.

Este repositorio está en integración; no representa una entrega terminada. No publicar datos reales ni credenciales.

