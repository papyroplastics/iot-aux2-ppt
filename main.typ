#import "@preview/touying:0.7.1": *

#set text(lang: "es")

#show: themes.metropolis.metropolis-theme.with(
  aspect-ratio: "16-9",
  footer: "CC5326 - IoT",
  config-info(
    title: "Ayudantía 2",
    subtitle: "APIs de Bluetooth Low Energy",
    author: "Lucas Llort B.",
    date: datetime(year: 2026, month: 4, day: 20),
    institution: "Departamento de Ciencias de la Computación, Universidad de Chile",
    logo: image("images/bluetooth-logo.svg", height: 16%),
  ),
)

#themes.metropolis.title-slide()

#let code-block(lang: none, body) = rect(
  fill: rgb("#23373b").darken(40%),
  inset: 20pt,
  radius: 5%,
  text(
    fill: color.white,
    raw(lang: lang, body)
  )
)

#let command-slice(body) = box(
  //fill: rgb("#23373b").lighten(66%),
  fill: rgb("#23373b").lighten(5%),
  outset: (y: 0.2em),
  inset: (x: 0.3em),
  radius: 20%,
  text(
    fill: color.white,
    raw(body)
  )
)

== Estructura

#stack(
  dir: ltr,
  spacing: 1em,
  image("images/ble-layers.png"),
  [
    - #link(<l2cap>, [*L2CAP:*]) Logical Link Control and Adaptation Protocol
    - #link(<gap>, [*GAP:*]) Generic Access Profile
    - #link(<att>, [*ATT:*]) Attribute protocol
    - #link(<gatt>, [*GATT:*]) Generic Attribute Profile
  ]
)

== Physical Layer (PHY)

#align(center, image("images/blue-sky-with-rainbow.jpg"))

== Link Layer (LL)

#stack(
  dir: ltr,
  spacing: 1em,
  image("images/ble-connection-event-and-connection-interval.png"),
  box(
    width: 50%,
    [
      La comunicación ocurre en intervalos regulares (*connection interval*). El dispositivo central inicia cada *connection event* y ambos dispositivos se turnan para enviar paquetes. El evento termina cuando ninguno de los dos dispositivos tiene más datos por transmitir o cuando se agota el tiempo asignado al evento.

      Usa ACKs y CRCs (Cyclic redundancy check) para garantizar entrega confiable de los datos.
    ]
  )
)

== Generic Access Profile (GAP) <gap>

Define cómo un dispositivo central descubre periféricos y se conecta a ellos. El periférico emite paquetes de anuncio periódicamente con información útil, que puede incluir:

- Nombre del dispositivo.
- Dirección.
- Rol.
- Servicios ofrecidos.
- Apariencia.
- Otros...

Después de cada anuncio, el periférico abre una ventana breve para recibir conexiones, luego espera un rato largo antes de volver a anunciar.

#pagebreak()

Por razones históricas, los datos de anuncio tienen un tamaño máximo de 31 bytes, para recibir más información el dispositivo central puede enviar un *scan request* y recibir un *scan response*.

#align(center, 
  stack(
    dir: ltr, 
    spacing: 2em,
    image("images/ble-advertiser-rx-connection-request.png", width: 40%),
    image("images/ble-advertiser-rx-scan-request.png", width: 40%)
  )
)

== Logical Link Control and Adaptation Protocol (L2CAP) <l2cap>

Es la capa de transporte entre LL y los protocolos superiores de BLE.

- Multiplexa protocolos usando identificadores de canal (CID).
- Segmenta y reensambla mensajes grandes para ajustarlos al tamaño real de los paquetes de la capa de enlace.
- Provee canales reservados para protocolos base y canales dinámicos para servicios adicionales.

== Attribute Protocol (ATT) <att>

Define cómo el cliente puede descubrir y acceder a un conjunto de fuentes de datos que el periférico ofrece; a estas fuentes de datos se les llama atributos.

- Cada atributo tiene un handle, un tipo (UUID), un valor y permisos.
- El servidor ATT expone atributos y envía notificaciones sobre los cambios.
- El cliente ATT los descubre, lee y escribe.
- Opera sobre el canal fijo de L2CAP 0x0004.

== Generic Attribute Profile (GATT) <gatt>

#stack(
  dir: ltr,
  spacing: 1em,
  image("images/ble-gatt-architecture.png"),
  box(
    width: 70%,
    [
      Define la estructura de los datos usando ATT:
      
      - Organiza atributos en servicios, características y descriptores.
      - Existen servicios estandarizados que entregan información específica como "pulso cardíaco" o "batería del dispositivo", estos servicios usan UUIDs de 16 bits.
      - También se pueden crear servicios propietarios con UUIDs de 128 bits
      - Para recibir notificaciones/indicaciones, el cliente configura el descriptor CCCD (0x2902).
    ]
  )
)

= Ejemplo práctico
