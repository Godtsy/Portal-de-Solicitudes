# RET-03 · Estados del BLoC de solicitudes

Este documento describe el esquema de estados de `RequestListBloc` para la lista de solicitudes.
El BLoC conserva la lista completa en memoria y expone únicamente la página visible.

## Diagrama

```mermaid
stateDiagram-v2
    [*] --> RequestsInitial

    RequestsInitial --> RequestsInProgress : LoadRequests
    RequestsError --> RequestsInProgress : LoadRequests o RefreshRequests
    RequestsSuccess --> RequestsInProgress : RefreshRequests
    RequestsEmpty --> RequestsInProgress : RefreshRequests

    RequestsInProgress --> RequestsSuccess : fetchAll OK con resultados
    RequestsInProgress --> RequestsEmpty : fetchAll OK sin resultados
    RequestsInProgress --> RequestsError : AppException

    RequestsSuccess --> RequestsSuccess : SearchRequests, FilterByStatus o FilterByType
    RequestsSuccess --> RequestsSuccess : ChangePage o ClearFilters
    RequestsSuccess --> RequestsEmpty : búsqueda o filtros sin resultados

    RequestsEmpty --> RequestsEmpty : búsqueda o filtros sin resultados
    RequestsEmpty --> RequestsSuccess : búsqueda, filtros o ClearFilters con resultados
```

## Estados

| Estado | Significado | Datos principales |
|---|---|---|
| `RequestsInitial` | Antes de cargar | — |
| `RequestsInProgress` | Cargando desde el service | — |
| `RequestsSuccess` | Hay resultados en la página actual | `visibleRequests`, `totalItems`, `currentPage`, `totalPages`, `search`, `statusFilter`, `typeFilter` |
| `RequestsEmpty` | No hay solicitudes o los filtros no devuelven nada | `search`, `statusFilter`, `typeFilter` |
| `RequestsError` | Falló la carga | `messageKey` |

- `visibleRequests` es la lista de la página actual.
- `totalItems` es el total después de aplicar búsqueda y filtros.
- `currentPage` es la página actual, empezando en 1.
- `totalPages` se calcula con `totalItems` y el tamaño de página de 5.

## Eventos

| Evento | ¿Llama a `fetchAll()`? | Efecto |
|---|---|---|
| `LoadRequests` | Sí | Pasa por `InProgress`; reinicia filtros y página |
| `RefreshRequests` | Sí | Pasa por `InProgress`; conserva filtros y ajusta la página si hace falta |
| `SearchRequests` | No | Filtra en el BLoC y vuelve a la página 1 |
| `FilterByStatus` | No | Filtra por estado y vuelve a la página 1 |
| `FilterByType` | No | Filtra por tipo y vuelve a la página 1 |
| `ChangePage` | No | Cambia la página visible |
| `ClearFilters` | No | Limpia búsqueda y filtros, y vuelve a la página 1 |

## RequestsEmpty

`RequestsEmpty` se usa en dos situaciones:

1. El service devolvió una lista vacía: no hay solicitudes guardadas.
2. La búsqueda o los filtros no devuelven resultados.

La UI de RET-04 puede diferenciar ambos casos revisando si hay búsqueda o filtros activos:

- Sin búsqueda ni filtros: mostrar “No hay solicitudes”.
- Con búsqueda o filtros activos: mostrar “No se encontraron resultados” y ofrecer limpiar filtros.

## Reglas de carga

- Solo `LoadRequests` y `RefreshRequests` llaman a `RequestService.fetchAll()`.
- Antes de llamar al service se emite `RequestsInProgress`.
- Si el service devuelve datos, se emite `RequestsSuccess` o `RequestsEmpty`.
- Si el service lanza `AppException`, se emite `RequestsError` con su `messageKey`.
- El resto de eventos trabajan sobre la lista ya cargada: filtran, paginan o limpian filtros sin llamar al service.
