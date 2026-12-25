# Relational data model

```mermaid
erDiagram
  customers ||--o{ orders : places
  orders ||--o{ order_items : contains
  products ||--o{ order_items : appears_in
  order_items ||--o{ returns : may_generate
```

**Table grain:** `customers`: customer; `orders`: order; `order_items`: purchased product line; `products`: product; `returns`: return event. An order may have multiple lines; a line may have multiple return events. Always aggregate returns before joining to sales lines to avoid multiplying sales revenue.

**Key relationships:** `orders.customer_id → customers.customer_id`; `order_items.order_id → orders.order_id`; `order_items.product_id → products.product_id`; `returns.order_item_id → order_items.order_item_id`.
