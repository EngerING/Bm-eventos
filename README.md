# BM Eventos · bme.com.do

Web de una sola página (`index.html`) con sus imágenes en `img/` y fuentes en `fonts/`. No necesita servidor especial: se sube tal cual a cualquier hosting estático.

## Carnet de empleados (página oculta)

Todo está en un solo archivo, `carnet/index.html`. No está enlazado desde el menú y lleva `noindex`, así que los buscadores no lo muestran.

| Dirección | Qué muestra |
|---|---|
| `carnet/` | Uso interno: llenas los datos del empleado y sale el carnet de dos lados listo para imprimir (CR80, 54 × 85.6 mm), con su QR del frente y el de atrás. |
| `carnet/#e=…` | Lo que abre el **QR del frente**: los datos del empleado. |
| `carnet/#empresa` | Lo que abre el **QR de atrás**: los datos de la empresa. |

Los datos del empleado no se guardan en el servidor: van dentro del propio código QR, en la parte `#` de la dirección, que el navegador nunca envía a ningún servidor. Sin escanear el carnet no hay forma de verlos.

Antes de imprimir carnets, revisa que el campo "Dirección de la página del carnet" apunte al dominio final (por ejemplo `https://www.bme.com.do/carnet/`).

El QR se genera con [qrcode-generator](https://github.com/kazuhikoarase/qrcode-generator) de Kazuhiko Arase (licencia MIT), incluido dentro del mismo archivo.
