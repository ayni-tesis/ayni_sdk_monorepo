# Optimización del SDK y validación comparativa — diseño

## Propósito

Reducir la latencia de Ayni, publicar una versión mejorada y emplearla en una nueva tanda de teléfonos. La tesis debe comparar también el esfuerzo de integración de funcionalidades equivalentes, incluidos workflows de varios modelos y controles de privacidad y trazabilidad disponibles. La meta es superar a la integración directa en latencia cuando sea posible; los resultados no se presuponen.

## Enfoques considerados

1. Medir por etapas, optimizar los cuellos de botella y volver a medir. Es el enfoque elegido: permite atribuir mejoras y conservar las garantías existentes.
2. Modificar directamente las operaciones repetidas observadas en el código. Puede producir una candidata antes, pero dificulta atribuir el impacto de cada cambio.

## Línea de base y optimización

Preservar los registros y el análisis existentes de Ayni 0.4.0, distinguiendo corridas completas e incompletas. Revisar los límites de los cronómetros y las condiciones de captura antes de comparar. Medir por separado, cuando sea técnicamente posible, preparación, validación de workflow e imagen, verificación de integridad, procesamiento e inferencia, y registro de trazas. Cuantificar el efecto de las trazas con configuraciones explícitas y equivalentes; no presentar hipótesis de cuello de botella como mediciones.

Priorizar optimizaciones según el perfil observado y repetir la medición tras cada cambio relevante. Conservar validación, integridad de artefactos, aislamiento de recursos, cancelación, comportamiento offline, privacidad y resultados equivalentes. No suprimir controles para mejorar el número. Cubrir regresiones de seguridad, concurrencia, ciclo de vida y resultados según cada cambio.

## Escenario funcional equivalente

Usar S2 como punto de partida: clasificador y detector de café, condición y salidas tipadas. El perfil actual está pendiente y debe completarse con recursos reales, contratos y datasets autorizados. El control directo y Ayni deben recibir los mismos modelos y datos y aplicar las mismas reglas, con resultados verificablemente equivalentes. Documentar el orden efectivo, las ramas y las reglas de comparación. Si los recursos previstos no están disponibles o autorizados, seleccionar otro escenario de múltiples modelos equivalente y documentar el cambio.

## Código de integración y funcionalidades

Comparar el código que el desarrollador debe escribir o modificar para implementar el mismo escenario con Ayni y con integración directa. Definir antes de contar el alcance y método reproducible: archivos incluidos y excluidos, lenguaje, líneas físicas y líneas efectivas de código, tratamiento de código generado y dependencias, y versión de cada fuente. Publicar los archivos y comandos que sustentan los recuentos. Mostrar por separado el tamaño de dependencias y del SDK cuando sea pertinente; no atribuir la biblioteca a coste cero sin aclarar el alcance.

Comparar también una modificación equivalente de orden o condición, indicando archivos y líneas cambiadas, sin representar el LOC como medición directa de tiempo o complejidad. Para privacidad y trazabilidad, inventariar capacidades reales del SDK, servidor y aplicación anfitriona; implementar en el control únicamente las mismas funciones seleccionadas y comprobables. Distinguir código del SDK, configuración del anfitrión y responsabilidades del servidor. No atribuir términos de cuentas ni controles legales al SDK sin evidencia. Registrar los resultados de pruebas de activación, desactivación y revocación aplicables y el tratamiento de identificadores; no afirmar anonimización completa ni cumplimiento legal a partir de un log.

## Nueva validación y publicación

Preparar la aplicación de validación con la versión mejorada, escenarios equivalentes y metadatos reproducibles: versión y commit, modelo y dataset con hashes, dispositivo, condiciones, fase, trazas y fuentes de medición. Comparar la versión anterior, la nueva y el control directo con los mismos recursos, condiciones y definición de tiempos; si no es posible repetir la versión anterior en un dispositivo, identificarlo y conservar la comparación histórica separada. Recoger latencias por repetición y estadísticas con tamaño de muestra, mediana, percentiles y método; conservar las observaciones fallidas, los registros originales y artefactos externos, y distinguir resultados exploratorios de la tanda formal. Controlar orden de ejecución, calentamiento, temperatura y otras condiciones según el protocolo, sin excluir resultados desfavorables.

Publicar una versión identificable del SDK y distribuir una versión de la app de validación que la use, tras pruebas y verificación de artefactos. Registrar versión, procedencia y hashes. La modalidad y destino de publicación deben seguir los mecanismos de distribución existentes y la autorización del proyecto. La tanda formal requiere teléfonos físicos y recursos publicados; no sustituirlos con emulador ni declarar completadas mediciones inexistentes.

## Capstone, paper y resultados

Actualizar el Capstone y el paper durante el trabajo en las partes sustentadas por evidencia existente: contexto, arquitectura, método de comparación, funcionalidad y limitaciones verificadas. Identificar las versiones vigentes de ambos documentos y preservar su formato, referencias y resultados históricos. No anticipar cifras ni presentar cambios planeados como implementados. La selección de los documentos definitivos se basa en su estado actual y procedencia, sin sobrescribir versiones inciertas.

Esperar la nueva tanda de teléfonos para incorporar sus resultados, tablas y gráficos; mantener los datos fuente y scripts de análisis para reproducirlos, explicitar muestras y limitaciones y reflejar también resultados desfavorables. Tras las corridas, alinear ambos documentos con la versión publicada, resultados verificables y evidencia de LOC y privacidad, y revisar consistencia, referencias y presentación visual.

## Límites y criterios de aceptación

- Se identifican y miden los principales costes y se comparan antes/después en condiciones documentadas; si no se supera al control, se informa el resultado.
- El escenario de múltiples modelos y los controles de privacidad seleccionados tienen equivalencia y evidencia verificable en ambos tratamientos.
- El LOC es reproducible, tiene alcance explícito e incluye por separado el cambio de workflow; no se usa como único indicador de productividad.
- Se mantiene la compatibilidad funcional y las garantías de seguridad, integridad y privacidad, con pruebas apropiadas.
- La versión publicada y la app de validación son trazables; se conservan los datos fuente de la nueva tanda y se informa cualquier limitación o resultado negativo.
- El Capstone y el paper reflejan las pruebas realizadas y sus límites; no se inventan cifras ni se afirma cumplimiento normativo como consecuencia automática del código o de las pruebas.

Las decisiones de instrumentación, selección exacta de dispositivos, análisis estadístico, criterios de paridad y controles equivalentes se concretarán en el plan tras revisar los recursos disponibles y el protocolo de tesis; se declararán antes de la tanda formal.
