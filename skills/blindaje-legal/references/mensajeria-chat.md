# 13. Mensajería por WhatsApp y SMS (baja por chat)

Aplica a proyectos que envían mensajes automatizados, notificaciones o respuestas mediante
bots de WhatsApp (Baileys, WhatsApp Cloud API, whatsapp-web.js) o pasarelas de SMS (Twilio,
Vonage, MessageBird). CAN-SPAM (chequeo 4) cubre solo correo electrónico; el chat y los SMS
tienen reglas y riesgos propios.

## Marco legal (EE. UU., verificado 2026-12-03)

- **TCPA (47 USC 227; 47 CFR 64.1200):** regula llamadas y mensajes de texto automatizados.
  La regla de revocación de consentimiento de la FCC (vigente desde el **11 abr 2025**) exige:
  1. **Revocación por cualquier medio razonable:** no basta soportar solo `STOP`; frases
     estándar (`STOP`, `QUIT`, `END`, `REVOKE`, `OPT OUT`, `CANCEL`, `UNSUBSCRIBE`) y
     expresiones naturales como «ya no me manden mensajes» o «no me escriban más» deben
     procesarse como baja.
  2. **Plazo de cumplimiento:** procesar la baja tan pronto como sea razonable y nunca en más
     de **10 días hábiles** (en un bot, el estándar seguro es bloqueo inmediato).
  3. **Confirmación única:** se permite un solo mensaje breve confirmando la baja, sin oferta
     ni enlace comercial.
- **WhatsApp y mensajería OTT:** aunque el alcance técnico de TCPA sobre mensajería por
  internet tiene matices jurídicos (marcar `[REQUIERE ABOGADO]` ante envíos promocionales),
  las normas de protección al consumidor y las reglas anti-spam del canal exigen igualmente
  honrar de inmediato la baja solicitada por chat.

## Qué revisar en el código

1. **Lista de supresión persistente:** ¿existe una tabla o clave persistente (`opt_out`,
   `do_not_contact`, `whatsapp_opt_out`) por número/JID normalizado? Callar en el turno actual
   no es darse de baja si el siguiente aviso, oferta o mensaje de un operador vuelve a salir.
2. **Embudo único de salida:** comprobar la lista de supresión dentro de la función central de
   envío (`sendMessage`, wrapper de Twilio/Baileys), no solo en una rama del bot. Verificar
   también rutas separadas (envíos desde el panel, recordatorios, bienvenidas, crons).
3. **Separar baja de mensajes de acciones del negocio:** «ya no me manden mensajes» no debe
   cancelar un pedido o viaje activo por error; al mismo tiempo, descartar la cancelación sin
   registrar la baja deja al usuario sin forma real de detener los mensajes.
4. **Reingreso controlado:** si alguien dado de baja vuelve a escribir pidiendo un servicio,
   responder solo esa transacción (o confirmar si desea reactivar avisos) sin reabrir campañas
   ni mensajes proactivos.
5. **Terceros de IA y multimedia sobre el chat:** si el bot envía mensajes, notas de voz (STT),
   fotos (visión) o respuestas habladas (TTS) a proveedores externos (xAI, Anthropic, OpenAI,
   Groq, ElevenLabs, Edge TTS), todos deben declararse en la política de privacidad (chequeo 9a).

## Patrones

`@whiskeysockets/baileys`, `whatsapp-web.js`, `graph.facebook.com/.*/messages`, `twilio`,
`@vonage/`, `messagebird`, `sendMessage`, `opt_out`, `unsubscribe`, `STOP`.

## Fix

- Proponer tabla/columna de supresión (`messaging_opt_outs` con `tenant_id`, identificador
  normalizado, canal, fecha y frase de origen) y guard central en el embudo de salida (es un
  cambio de esquema y comportamiento: proponer y pedir confirmación antes de aplicarlo).
- Detector de baja por chat independiente del detector de cancelación de pedido, con respuesta
  única de confirmación (p. ej. «Listo, no te enviaremos más mensajes por este medio.») y aviso
  al operador si había una solicitud abierta.
- En la política de privacidad y en los términos, explicar cómo darse de baja por chat y por
  correo.

## Fuentes

- 47 CFR 64.1200 (eCFR): https://www.ecfr.gov/current/title-47/chapter-I/subchapter-B/part-64/subpart-L/section-64.1200
