# Optimización del SDK y validación comparativa — plan de implementación

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Mejorar y publicar Ayni, comparar latencia y esfuerzo de integración de funcionalidades equivalentes y actualizar el Capstone y el paper con evidencia reproducible.

**Architecture:** Preservar la línea de base 0.4.0 y perfilar antes de elegir cambios; validar cada optimización sin debilitar los controles existentes. Completar un escenario de varios modelos para control y tratamiento, medir su código y conducta, y ejecutar una nueva tanda de teléfonos con versiones y recursos identificados. Actualizar los documentos con evidencia ya disponible y añadir los resultados nuevos solo cuando existan.

**Tech Stack:** Flutter/Dart, TensorFlow Lite, Android, JSONL, AndroidX Macrobenchmark/Perfetto, Python y DOCX.

**Spec:** `docs/superpowers/specs/2026-11-03-sdk-rendimiento-validacion-design.md`.

## Global Constraints

- Mantener el SDK offline, la integridad, privacidad, cancelación, compatibilidad y separación de aplicaciones.
- La app de validación usa Android API 26+ y CPU; las conclusiones de rendimiento requieren teléfonos físicos.
- Preservar registros y resultados negativos; no inventar cifras, equivalencia, cumplimiento legal ni recursos publicados.
- El plan de optimización detallado depende de los costes observados; no seleccionar una caché o alterar garantías sin medir y probar su ciclo de vida.
- No incorporar nuevos resultados ni gráficos a Capstone o paper antes de tener sus datos fuente.

## Review Focus

- Archivo de modelo alterado después de instalarlo: ejecución debe rechazarlo; conservar pruebas de integridad existentes y agregar una para cualquier caché nueva.
- Ejecuciones simultáneas, cancelación y cierre: los recursos no se comparten de forma insegura ni se liberan mientras se usan; probar las rutas que se modifiquen.
- Revocación durante una corrida y sincronización: las trazas revocadas no deben enviarse; conservar y ampliar las pruebas afectadas.
- Ramas y resultados de múltiples modelos: control y tratamiento ejecutan las mismas reglas y producen salidas comparables para casos de ambas ramas.
- Corrida parcial, fallo o telemetría diferente: conservar cada observación y declarar su configuración; no mezclar condiciones al calcular resultados.

## Dependencias y archivos

- SDK: `packages/sdk_flutter/lib/src/ayni_sdk.dart`, `workflow_execution.dart`, `workflow_tflite_flutter.dart`, pruebas `packages/sdk_flutter/test/workflow_execution_test.dart` y `workflow_trace_test.dart`; modificar solo los módulos y pruebas que las mediciones justifiquen.
- Arnés: `apps/native/lib/validation/execution/{ayni_sdk_runner,direct_tflite_runner,validation_batch_controller}.dart`, modelos de registro y sus pruebas bajo `apps/native/test/validation/`.
- Escenarios: `apps/native/assets/validation/experiment_plan.json`, `apps/native/README.md` y pruebas `experiment_plan_test.dart` y de ambos runners.
- Evidencia previa: carpeta `02_Articulos_Cientificos/Revision_v6_20261020` del espacio de tesis, incluido `analyze_v6.py` y los JSONL originales; no modificar las fuentes.
- Entregables: `01_Tesis_Principal/TrabajoCapstone_Mamani-Cisneros.docx` y `02_Articulos_Cientificos/Fullpaper_Mamani-Cisneros_SM9.docx`, previa comprobación de que son las versiones vigentes y preservando respaldos y formato.

### Tarea 1: Auditar mediciones y preparar perfilado

**Interfaces:** consume JSONL y análisis históricos; produce un inventario de corridas y una definición de intervalos y condiciones que se usará en las tareas 2 y 5.

- [ ] Revisar el analizador histórico, versiones, hashes, fases, duplicados, trazas y validez; conservar referencias a los registros originales y documentar los criterios de inclusión.
- [ ] Trazar en ambos runners los límites del cronómetro y el trabajo incluido, con y sin trazas. Identificar intervalos equiparables y diferencias que no puedan equipararse; no reinterpretar resultados existentes.
- [ ] Comprobar disponibilidad de teléfonos, recursos, instrumentos y licencias; registrar el bloqueo concreto de cualquier medición imposible y seguir con las tareas independientes.
- [ ] Elegir y documentar un método de perfilado para preparación, integridad, procesamiento, intérprete, inferencia y persistencia; documentar su sobrecarga y capturar datos sin secretos ni imágenes.
- [ ] Verificar el método en una ejecución de prueba y comprobar que los intervalos no alteran la paridad de resultados; conservar configuración y artefactos originales.

### Tarea 2: Optimización guiada por mediciones

**Interfaces:** consume el perfil de tarea 1; produce una versión candidata del SDK que mantiene la API y las garantías y cuyos cambios están vinculados a mediciones.

- [ ] Ordenar costes medidos y seleccionar la primera mejora verificable; antes de editar, inspeccionar todos sus llamadores y pruebas, además de los cambios de versión y actualización de recursos.
- [ ] Escribir una prueba que reproduzca la propiedad afectada y casos de integridad, concurrencia, cancelación o revocación relevantes; ejecutarla y registrar el fallo esperado cuando corresponda.
- [ ] Implementar el cambio mínimo que mantiene las garantías; ejecutar la prueba, `flutter test` y `flutter analyze` desde `packages/sdk_flutter`.
- [ ] Repetir la medición con los mismos recursos y configuración, conservar los resultados por repetición y comparar también errores, paridad y memoria. Iterar por coste medido, no por suposición.
- [ ] Revisar API pública, README, empaquetado, changelog y compatibilidad. Ejecutar las comprobaciones de publicación y registrar identificador y hash de la candidata.

### Tarea 3: Escenario equivalente y comparación de LOC

**Interfaces:** consume contratos y artefactos verificables de modelos; produce control y tratamiento de un mismo workflow con salidas y reglas comprobables, más fuentes y procedimiento reproducible de LOC.

- [ ] Completar S2 con clasificador, detector, condición y salidas; verificar disponibilidad, licencia, contratos y hashes de modelo y dataset. Si no es viable, documentar un escenario sustituto de varios modelos.
- [ ] Agregar casos de prueba para cada rama, salidas tipadas y detecciones; en `direct_tflite_runner_test.dart` y `ayni_sdk_runner_test.dart` comprobar iguales entradas, reglas, versiones de modelo y resultados comparables.
- [ ] Completar los runners y el perfil; ejecutar `flutter test test/validation/models/experiment_plan_test.dart`, las pruebas de ambos runners y `flutter analyze` desde `apps/native`.
- [ ] Inventariar controles reales de SDK, servidor y anfitrión para privacidad, trazas y revocación; elegir capacidades ejecutables en ambos tratamientos y registrar lo que queda fuera. Probar activación, desactivación y revocación sin atribuir funciones del servidor al SDK.
- [ ] Crear una comparación reproducible de líneas físicas y efectivas del código específico de integración de ambas condiciones, excluyendo de forma simétrica código generado y dependencias; reportar además tamaño de dependencias. Conservar archivos, versiones, comandos y resultados.
- [ ] Medir por separado una modificación equivalente de orden o condición y conservar el diff y método; no traducir LOC a horas o complejidad sin estudio adicional.

### Tarea 4: Actualización documental anticipada

**Interfaces:** consume evidencia histórica, diseño y funcionalidades ya verificadas; produce Capstone y paper actualizados sin resultados futuros.

- [ ] Identificar por contenido y procedencia los documentos vigentes y aplicar las instrucciones del espacio de tesis; conservar respaldos y usar la guía de documentos antes de editar DOCX.
- [ ] Actualizar arquitectura, alcance, método, comparación equivalente y limitaciones que ya estén respaldados; distinguir propuestas de lo implementado y preservar resultados históricos.
- [ ] Renderizar y revisar ambos documentos, estructura, tablas, citas, figuras y consistencia. No agregar valores ni gráficos de la tanda futura.

### Tarea 5: Publicación, app y tanda física

**Interfaces:** consume candidata verificada, perfiles y control de tareas 2–3; produce versión publicada, APK trazable y datos fuente de tres condiciones cuando sea posible.

- [ ] Ejecutar pruebas, análisis, empaquetado y controles de publicación pertinentes; publicar por el canal existente, registrar versión, commit y hashes y comprobar instalación desde ese canal.
- [ ] Actualizar la dependencia en `apps/native/pubspec.yaml`, el arnés y su documentación; ejecutar `flutter test`, `flutter analyze` y construir el APK release, registrando versión y SHA-256.
- [ ] Fijar antes de la tanda modelos, imágenes, hashes, orden y condiciones, configuración de trazas, intervalos, muestras y tratamiento de fallos; comprobar paridad y resguardar resultados exploratorios por separado.
- [ ] Ejecutar en los teléfonos físicos control, Ayni 0.4.0 y nueva versión cuando sea posible, preservando JSONL y artefactos, incluso fallos; si falta una condición, registrarlo y no fabricar comparación pareada.
- [ ] Analizar y conservar muestras, mediana, percentiles, método y configuraciones; evaluar latencia, equivalencia, LOC y controles de privacidad en sus propios términos e informar resultados negativos.

### Tarea 6: Resultados finales en Capstone y paper

**Interfaces:** consume registros y análisis de la tarea 5; produce figuras reproducibles y documentos consistentes con la evidencia.

- [ ] Generar tablas y gráficos desde los datos fuente con scripts y parámetros conservados; comprobar recuentos, unidades, ejes y leyendas.
- [ ] Actualizar resultados, discusión y limitaciones de ambos documentos sin eliminar resultados anteriores pertinentes; no declarar anonimización total ni cumplimiento normativo por los logs.
- [ ] Renderizar, inspeccionar y verificar consistencia de cifras, versiones, referencias y figuras frente a los artefactos; entregar las fuentes y señalar cualquier evidencia ausente.
