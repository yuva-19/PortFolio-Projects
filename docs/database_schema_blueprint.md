# SupplyChainIQ — Relational Database Schema Blueprint

## Project Overview

**Project:** SupplyChainIQ  
**Subtitle:** Supply Chain Operations & Logistics Analytics Platform

This document describes the proposed relational database structure for SupplyChainIQ. The original cleaned dataset is currently loaded into the MySQL staging table `stg_supply_chain`. The staging table will remain intact while we build normalized tables from it.

> **Status:** Proposed schema — relationships and table designs will be validated against the dataset before implementation.

## Database

- **Database / Schema:** `supplychainiq`
- **Core relational tables:** 8
- **Staging table:** 1 (`stg_supply_chain`)
- **Total planned tables:** 9

## 1. `customers`

Stores customer information once per customer.

| Column | Data type | Key |
|---|---|---|
| `customer_id` | INT | PK |
| `customer_city` | VARCHAR(100) | |
| `customer_country` | VARCHAR(100) | |
| `customer_segment` | VARCHAR(50) | |
| `customer_state` | VARCHAR(100) | |
| `latitude` | DECIMAL(10,6) | |
| `longitude` | DECIMAL(10,6) | |

**Source columns:** `Order Customer Id`, customer location and segment columns.

## 2. `orders`

Stores order-level information.

| Column | Data type | Key |
|---|---|---|
| `order_id` | INT | PK |
| `customer_id` | INT | FK → `customers.customer_id` |
| `order_date` | DATETIME | |
| `order_status` | VARCHAR(50) | |
| `order_type` | VARCHAR(20) | |
| `market` | VARCHAR(50) | |

## 3. `order_items`

Stores individual items purchased in each order. This is the central transaction table.

| Column | Data type | Key |
|---|---|---|
| `order_item_id` | INT | PK |
| `order_id` | INT | FK → `orders.order_id` |
| `product_id` | INT | FK → `products.product_id` |
| `quantity` | INT | |
| `product_price` | DECIMAL(12,2) | |
| `discount` | DECIMAL(12,2) | |
| `discount_rate` | DECIMAL(6,4) | |
| `sales` | DECIMAL(12,2) | |
| `order_item_total` | DECIMAL(12,2) | |
| `profit_per_order` | DECIMAL(12,2) | |
| `benefit_per_order` | DECIMAL(12,2) | |
| `sales_per_customer` | DECIMAL(12,2) | |
| `profit_ratio` | DECIMAL(8,4) | |

## 4. `products`

Stores unique product information.

| Column | Data type | Key |
|---|---|---|
| `product_id` | INT | PK |
| `product_name` | VARCHAR(255) | |
| `product_price` | DECIMAL(12,2) | |
| `category_id` | INT | FK → `categories.category_id` |
| `department_id` | INT | FK → `departments.department_id` |

## 5. `categories`

Stores product categories.

| Column | Data type | Key |
|---|---|---|
| `category_id` | INT | PK |
| `category_name` | VARCHAR(100) | |

## 6. `departments`

Stores department information.

| Column | Data type | Key |
|---|---|---|
| `department_id` | INT | PK |
| `department_name` | VARCHAR(100) | |

## 7. `shipping_details`

Stores shipment and delivery information.

| Column | Data type | Key |
|---|---|---|
| `shipping_id` | INT | PK |
| `order_id` | INT | FK → `orders.order_id` |
| `shipping_mode` | VARCHAR(50) | |
| `delivery_status` | VARCHAR(50) | |
| `days_for_shipping_real` | INT | |
| `days_for_shipment_scheduled` | INT | |
| `shipping_date` | DATETIME | |
| `late_delivery_risk` | TINYINT | |

## 8. `geography`

Stores reusable geographic information.

| Column | Data type | Key |
|---|---|---|
| `geography_id` | INT | PK |
| `city` | VARCHAR(100) | |
| `state` | VARCHAR(100) | |
| `country` | VARCHAR(100) | |
| `region` | VARCHAR(100) | |
| `latitude` | DECIMAL(10,6) | |
| `longitude` | DECIMAL(10,6) | |

This table is intended to represent customer locations and order destinations without repeatedly storing the same geographic details. Its exact relationships will be finalized after validation.

## Relationships (Proposed)

- `customers.customer_id` → `orders.customer_id` (one customer can place many orders)
- `orders.order_id` → `order_items.order_id` (one order can contain many order items)
- `products.product_id` → `order_items.product_id` (one product can appear in many order items)
- `categories.category_id` → `products.category_id` (one category can classify many products)
- `departments.department_id` → `products.department_id` (one department can contain many products)
- `orders.order_id` → `shipping_details.order_id` (proposed order/shipping relationship)
- `geography` → `customers` and `orders` (proposed location relationships; exact foreign keys to be determined)

## ER Diagram

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--o{ ORDER_ITEMS : contains
    PRODUCTS ||--o{ ORDER_ITEMS : included_in
    CATEGORIES ||--o{ PRODUCTS : classifies
    DEPARTMENTS ||--o{ PRODUCTS : contains
    ORDERS ||--o| SHIPPING_DETAILS : has
    GEOGRAPHY ||--o{ CUSTOMERS : located_in
    GEOGRAPHY ||--o{ ORDERS : destination
```

## Table Summary

| # | Table | Purpose |
|---:|---|---|
| 1 | `customers` | Customer details |
| 2 | `orders` | Order-level information |
| 3 | `order_items` | Individual items in each order |
| 4 | `products` | Product information |
| 5 | `categories` | Product categories |
| 6 | `departments` | Business departments |
| 7 | `shipping_details` | Shipping and delivery information |
| 8 | `geography` | Geographic/location information |
| 9 | `stg_supply_chain` | Existing staging/landing table |

## Implementation Notes

- Keep `stg_supply_chain` unchanged as the source for building relational tables.
- Validate candidate primary keys and foreign-key relationships against the data before creating constraints.
- This schema is a blueprint only; do not create these tables until validation and design decisions are complete.
