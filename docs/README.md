# Documentación de ParkinGo

Esta carpeta reúne el conocimiento técnico y de producto del proyecto.
El [README de la raíz](../README.md) es la presentación de la app; acá está
todo lo que necesita alguien que va a mantenerla o continuarla.

## Índice

| Documento | Qué responde |
|---|---|
| [ARQUITECTURA.md](ARQUITECTURA.md) | ¿Cómo está organizado el código? ¿Dónde vive cada cosa? |
| [PATRONES.md](PATRONES.md) | ¿Cómo se escribe código nuevo sin romper el estilo? |
| [ENTORNO.md](ENTORNO.md) | ¿Con qué versiones se compila? ¿Cómo se instala? |
| [CREDENCIALES_PRUEBA.md](CREDENCIALES_PRUEBA.md) | ¿Con qué usuarios se prueba cada rol? |
| [roadmap/api.md](roadmap/api.md) | Backend NestJS + Prisma: módulos, endpoints y fases |
| [roadmap/web.md](roadmap/web.md) | Frontend React + Vite: rutas, contratos y pruebas |
| [roadmap/mobile.md](roadmap/mobile.md) | App Flutter: pantallas, integración y cierre |
| [bitacora/](bitacora/) | Historia de las decisiones de diseño e implementación |

## Orden de lectura

1. **ENTORNO.md** — antes de compilar, para tener las versiones correctas.
2. **ARQUITECTURA.md** — para ubicarse en el código.
3. **PATRONES.md** — antes de escribir la primera línea.
4. **CREDENCIALES_PRUEBA.md** — para levantar la app y entrar.
5. **roadmap/mobile.md** — para saber qué sigue en la app.
6. **bitacora/** — solo si hace falta entender por qué algo es como es.

## Sobre la bitácora

La bitácora reúne, ordenados por tema, los registros de implementación que se
escribieron entre septiembre y octubre de 2026. Fueron **27 archivos sueltos en
la raíz** más cuatro resúmenes de estado; acá quedaron seis documentos curados,
sin repetir el mismo reporte tres veces.

Los archivos originales no se borraron: siguen en la carpeta de trabajo anterior
y en el respaldo del equipo. Esta versión es la que se mantiene.

> La bitácora es **histórica**. Si un detalle contradice el código actual, manda
> el código; el documento de referencia vigente es ARQUITECTURA.md.
