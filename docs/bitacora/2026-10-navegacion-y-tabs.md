# Navegación y pestañas — octubre 2026

> Documento histórico. Reconstruido a partir de
> `14_PLAN_REESTRUCTURACION_TABS.md`, `15_VISTAS_PENDIENTES.md`,
> `17_CAMBIO_GARITA_A_MIS_PASES.md` y
> `26_IMPLEMENTACION_5_TABS_BOTTOM_NAV.md`.

## El problema

El home del conductor tenía cuatro pestañas redundantes:

1. Explorar.
2. Pases (vacía).
3. Mis Pases (el pase con QR).
4. Vehículos (vacía).

“Pases” y “Mis Pases” sonaban igual, y el pase digital no era una sección
permanente: era parte del flujo de una reserva activa.

## La decisión

Cinco pestañas, cada una con una función distinta:

| # | Pestaña | Función |
|---|---|---|
| 1 | Explorar | Mapa, pines, grid de accesos |
| 2 | Buscar | Búsqueda avanzada con filtros |
| 3 | Pases | Activos, próximos e historial |
| 4 | Soporte | WhatsApp, llamada y preguntas frecuentes |
| 5 | Perfil | Datos, vehículos, pagos e historial |

## Vocabulario: “garita” fuera

El tab del conductor se llamó “Garita” y después “Mis Pases”. Ninguno servía:
“garita” es vocabulario de operador y el conductor no lo entiende. Quedó
**“Mis Reservas”**, con icono de comprobante.

El cambio no fue solo de etiqueta: se renombró el archivo
(`mis_pases_tab.dart` → `mis_reservas_tab.dart`), la clase, los textos
(“Comprobante de garita” → “Comprobante de parqueo”, “Llamar garita” →
“Llamar soporte”) y el icono del bottom nav.

## Estados de una reserva

El rediseño definió nueve estados para el historial:

pendiente de pago, confirmada, próxima a iniciar, pendiente de liberación,
activa, ampliada, finalizada, cancelada y expirada.

La vista de una reserva **activa** es la del pase con QR y cronómetro; las
demás son tarjetas de lista con su badge.

## Pestaña Pases

Tres segmentos internos:

- **Activos** — el pase en curso, con QR y tiempo restante.
- **Próximos** — reservas futuras.
- **Historial** — reservas cerradas.

Datos de ejemplo: un pase activo (Equipetrol Norte) y dos próximos
(Ventura Mall y Casco Viejo).

## Pestaña Soporte

- WhatsApp y llamada de emergencia.
- Centro de ayuda y reporte de problemas.
- Preguntas frecuentes expandibles: pago con QR, cancelación, exceso de tiempo
  y alta de vehículo.
- Horario 24/7.

## Lo que quedó como base

`buscar_tab.dart` existe con la estructura y el estado “Próximamente
disponible”. Es la única pestaña del home que todavía no tiene búsqueda real.
