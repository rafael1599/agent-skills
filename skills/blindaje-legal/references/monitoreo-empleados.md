# 12. Monitoreo electrónico de empleados y ubicación en segundo plano (EE. UU. / Play)

Aplica a apps **internas** de ponche, control de horas, flotas o productividad que capturen
foto, GPS, pantalla, correo, llamadas o uso de internet del personal, y también a apps de
**choferes, repartidores o personal de campo** que envíen ubicación en primer o segundo plano
(`ACCESS_BACKGROUND_LOCATION`, `NSLocationAlwaysAndWhenInUseUsageDescription`). En proyectos
puramente internos suele ser la única obligación legal que queda junto con accesibilidad.

## Nueva York: Civil Rights Law §52-c (verificado 2026-10-14)

- **A quién obliga:** a todo empleador privado con sede en NY, **de cualquier tamaño**.
- **Qué cubre:** el monitoreo de teléfono, correo o internet de un empleado «by any electronic
  device or system, including … photoelectronic or photo-optical systems». La ley no nombra el
  GPS. La lectura conservadora lo incluye cuando el teléfono transmite la ubicación.
- **Qué exige:**
  1. aviso escrito al contratar;
  2. acuse del empleado, por escrito o electrónico;
  3. aviso colocado a la vista.
- **Texto del aviso:** debe decir que el uso «may be subject to monitoring at any and all times
  and by any lawful means».
- **Multas:** 500, 1.000 y 3.000 USD, las cobra el Fiscal General. No hay acción privada.
- **Contratistas independientes (choferes, repartidores):** la ley habla de «employees». Si
  los choferes operan como contratistas independientes, marcar `[REQUIERE ABOGADO]` para
  confirmar alcance; como práctica conservadora, entregar igual el aviso y recabar acuse.
- **Fuente:** https://newyork.public.law/laws/n.y._civil_rights_law_section_52-c*2

## Ubicación en segundo plano en Google Play (aviso destacado)

Si una app Android declara `ACCESS_BACKGROUND_LOCATION` o recopila ubicación con la app
cerrada o minimizada, la política de permisos de ubicación de Google Play exige:

1. **Aviso destacado dentro de la app («Prominent Disclosure»)** mostrado **antes** de
   invocar el diálogo del sistema (`requestBackgroundPermissionsAsync` / `PermissionsAndroid`).
   No basta esconderlo en la política de privacidad ni mostrar solo «Elige Permitir todo el
   tiempo».
2. **Contenido mínimo del aviso:** nombrar explícitamente la palabra «ubicación» («location»),
   las funciones centrales que la requieren (p. ej. asignar carreras cercanas o seguimiento del
   envío) y declarar que se recopila **incluso cuando la app está cerrada o no está en uso**
   (mientras el usuario está en línea o en turno).
3. **Consentimiento afirmativo previo:** botones claros para aceptar o rechazar antes de abrir
   el diálogo del sistema.
4. **Google Play Console (pendiente del usuario):** completar la declaración de permisos de
   ubicación (App content → Sensitive app permissions → Location permissions) con enlace a la
   política de privacidad y un video breve demostrando el aviso destacado y la función central.
5. **Si no es imprescindible en segundo plano**, retirar `ACCESS_BACKGROUND_LOCATION` del
   manifiesto/configuración.

- **Fuente:** https://support.google.com/googleplay/android-developer/answer/9799150

## Otros estados con aviso obligatorio ⚠️ (no verificados en fuente primaria)

| Estado | Ley | Qué exige |
|---|---|---|
| Connecticut | Gen. Stat. §31-48d | Aviso previo y aviso colocado |
| Delaware | 19 Del. C. §705 | Aviso y acuse, o aviso diario al iniciar sesión |

Para cualquier otro estado, investigar antes de afirmar que no hay obligación.

## Fix

- **Sin tocar código:** escribir el aviso en `docs/` en el idioma del personal (y en inglés),
  con lo que la app **registra de verdad**, leído del código:
  - foto o no;
  - un punto GPS o seguimiento continuo;
  - quién lo ve;
  - para qué se usa.

  Añadir una hoja de acuse con nombre, firma y fecha, y dejar como pendiente del usuario
  imprimirla, colocarla y recoger las firmas.
- **Acuse dentro de la app:** necesita una columna nueva (fecha de acuse y versión del texto).
  Es un cambio de esquema, así que se propone y no se construye sin el sí.
- **Telemetría y logs:** verificar que los endpoints de diagnóstico o logs externos filtren
  coordenadas GPS y datos de terceros/clientes antes de escribirlos.
- **Biométricos:** si la foto se usa para reconocimiento facial, aplican leyes biométricas, por
  ejemplo la BIPA de Illinois o la ley de NYC. Eso es otro chequeo: avisar e investigar.
