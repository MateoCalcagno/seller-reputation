# Seller Reputation Score

Sistema de reputación de vendedores construido con datos reales de un marketplace
(dataset público de Olist: ~100k órdenes y ~3.100 vendedores de Brasil).

**Dashboard:** https://public.tableau.com/app/profile/mateo.calcagno/viz/Reputacindevendedores-Olist/ReputacindevendedoresOlist100krdenes

## Stack
BigQuery · SQL · Tableau Public

## Cómo se calcula el score (0 a 100)
- **50%**: nota promedio de las reseñas de los compradores
- **30%**: porcentaje de entregas a tiempo
- **20%**: porcentaje de ventas no canceladas

## El problema: vendedores con pocas ventas
Un vendedor con 1 venta y 5 estrellas no debería quedar por encima de uno con
100 ventas y 4,8. Con tan pocos datos no se sabe si es bueno o tuvo suerte.

Para resolverlo uso **suavizado bayesiano**: cada vendedor arranca con 20 ventas
"promedio" ficticias. Con pocas ventas, su score queda cerca del promedio general;
a medida que acumula historial, sus datos reales pesan más.

Resultado: los vendedores con 1 venta y nota perfecta quedan en ~85 puntos,
mientras que el top del ranking lo ocupan vendedores con 20 a 110 ventas, notas
altas y casi sin demoras.

## Niveles
| Nivel | Criterio | Vendedores |
|---|---|---|
| Sin reputación aún | menos de 5 ventas | 1.301 |
| Verde | 50% mejor | 893 |
| Amarillo | siguiente 35% | 629 |
| Rojo | 15% peor | 272 |

Más del 40% de los vendedores tiene menos de 5 ventas, por eso el ajuste es necesario.

## Archivos
- `sql/seller_reputation.sql`: métricas por vendedor y cálculo del score
- `sql/niveles.sql`: asignación de niveles para el dashboard
