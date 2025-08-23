# Taller PostgreSQL - Base de Datos MisCompras 🛒✨

¡Bienvenid@ al taller más kawaii de bases de datos! (´｡• ᵕ •｡`) ♡

## 🌸 ¿Qué encontrarás aquí?

Este proyecto contiene la solución completa para el taller de diseño de base de datos con PostgreSQL. Incluye:

- ✨ **DDL**: Creación de todas las tablas
- 🌈 **DML**: Inserción de datos de prueba  
- 🎯 **26 Consultas**: Desde básicas hasta avanzadas
- 🚀 **Funciones y Triggers**: PL/pgSQL
- 📊 **Vistas**: Normales y materializadas

## 🎀 Estructura de la Base de Datos

```
🗄️ Esquema: miscompras
├── 👥 clientes          (información de clientes)
├── 🏷️ categorias        (categorías de productos)  
├── 📦 productos         (inventario de productos)
├── 🛒 compras          (órdenes de compra)
└── 📋 compras_productos (detalle de cada compra)
```

## 🌟 Características Principales

### 🔧 Funcionalidades Implementadas
- ✅ Integridad referencial completa
- ✅ Validaciones con CHECK constraints
- ✅ Índices para optimización
- ✅ Triggers automáticos para stock
- ✅ Funciones personalizadas
- ✅ Vistas materializadas

### 🎨 Consultas Incluidas
1. **Top 10 productos** más vendidos 📈
2. **Análisis estadístico** (promedio, mediana) 📊
3. **Ranking de clientes** por gasto 🏆
4. **Ventas diarias** con CTE 📅
5. **Búsqueda e-commerce** con filtros 🔍
6. **Formateo monetario** elegante 💰
7. **Cálculo de IVA** automático 🧮
8. **Participación por categoría** 📊
9. **Clasificación de stock** 📦
10. **Última compra por cliente** ⏰
11. **Top 2 por categoría** 🥇🥈
12. **Ventas mensuales** 📆
13. **Productos sin ventas** ❌
14. **Clientes que compran café+pan** ☕🍞
15. **Márgenes estimados** 💹
16. **Filtros por dominio email** 📧
17. **Normalización de nombres** ✨
18. **Filtros con operadores** 🔢
19. **Vistas consolidadas** 👀
20. **Vistas materializadas** 🏗️
21. **UPSERT avanzado** 🔄
22. **Recálculo de stock** 📊
23. **Funciones PL/pgSQL** ⚙️
24. **Triggers automáticos** 🤖
25. **Rankings por categoría** 🏅
26. **Análisis temporal** con LAG ⏳

## 🚀 Cómo usar este proyecto

### 1️⃣ Preparación
```sql
-- Crear el esquema
DROP SCHEMA IF EXISTS miscompras CASCADE;
CREATE SCHEMA IF NOT EXISTS miscompras;
SET search_path TO miscompras;
```

### 2️⃣ Ejecutar DDL
Copia y ejecuta todas las sentencias CREATE TABLE del archivo.

### 3️⃣ Cargar datos
Ejecuta todos los INSERT para poblar las tablas.

### 4️⃣ ¡A consultar!
Ejecuta cualquiera de las 26 consultas incluidas.

## 💡 Tips y Trucos

### 🎯 Para principiantes
- Cada consulta está comentada y explicada
- Usa `EXPLAIN ANALYZE` para ver el plan de ejecución
- Los nombres de columnas son descriptivos y en español

### 🔥 Para avanzados  
- Experimenta con los índices para optimización
- Modifica los triggers para nuevas reglas de negocio
- Extiende las vistas materializadas

## 🌈 Ejemplos de Resultados

### Top 5 Productos Más Vendidos
```
│ nombre                           │ unidades │ ingreso_total │
├─────────────────────────────────┼──────────┼───────────────┤
│ Agua sin gas 600ml               │       28 │    61,600.00  │
│ Papas fritas 150g                │       15 │    82,500.00  │
│ Leche entera 1L                  │       15 │    62,200.00  │
│ Gaseosa cola 1.5L                │       11 │    71,500.00  │
│ Pan campesino                    │        7 │    24,500.00  │
```

### Clasificación de Stock
```
│ nombre                    │ stock │ nivel_stock │
├──────────────────────────┼───────┼─────────────┤
│ Chocolate de mesa 250g    │   240 │ CRÍTICO     │
│ Café de Colombia 500g     │   250 │ CRÍTICO     │
│ Mermelada fresa 300g      │   260 │ BAJO        │
│ Detergente líquido 1L     │   260 │ BAJO        │
│ Jabón en barra 3un        │   300 │ OK          │
```

## 🎊 Créditos

Desarrollado con mucho ❤️ y ☕ para aprender PostgreSQL de forma divertida.

---

### 📝 Notas Técnicas
- **Versión PostgreSQL**: 12+
- **Codificación**: UTF-8
- **Esquema**: miscompras
- **Lenguaje**: Español (Colombia)

¡Que disfrutes aprendiendo PostgreSQL! ٩(◕‿◕)۶

---
*README generado con amor kawaii* ♡(˃͈ દ ˂͈ ༶ )