# 🛒 Sales Performance & Returns Analysis (SQL)

An end-to-end SQL analysis of a year of orders for a mid-size Indian online retailer, written the way a Business Analyst would hand it to a category or finance team: each query answers one business question, and every result ends in a recommendation.

**Tools:** SQL (CTEs, window functions, CASE logic, views) · **Data:** 4 related tables, 556 orders, 1,065 order lines, 250 customers, Jan–Dec 2025

> The dataset is synthetic and was generated for this case study. It is modelled on common Indian e-commerce patterns: UPI-first payments, a festive peak in October and November, and grocery as a low-margin, high-frequency category.

![Preview of key SQL results: KPIs, gross profit by category and margin by discount band](dashboard-preview.svg)

---

### 📌 Business problem

Leadership wanted to know three things before planning next year:
1. Which categories actually make money, not just revenue?
2. How much revenue do returns and cancellations cost, and where?
3. Are discounts and the festive season worth what they cost in margin?

---

### 🗂 Data model

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--|{ ORDER_ITEMS : contains
    PRODUCTS ||--o{ ORDER_ITEMS : "sold as"
    CUSTOMERS { string customer_id PK
                string city
                string region
                string segment }
    ORDERS { string order_id PK
             date order_date
             string channel
             string payment_method
             string status }
    ORDER_ITEMS { string order_id FK
                  string product_id FK
                  int quantity
                  decimal discount_pct }
    PRODUCTS { string product_id PK
               string category
               decimal unit_price
               decimal unit_cost }
```

| File | What it holds |
|---|---|
| [`schema.sql`](schema.sql) | Table definitions |
| [`analysis_queries.sql`](analysis_queries.sql) | A reusable view plus 10 business questions |
| [`data/`](data) | `customers`, `products`, `orders`, `order_items` as CSV |

---

### 📊 Key results

**Headline KPIs (delivered orders)**

| Delivered orders | Net revenue | Gross profit | Gross margin | Avg order value |
|---|---|---|---|---|
| 486 | ₹13.2 L | ₹4.43 L | 33.5% | ₹2,719 |

**Category profitability**

| Category | Revenue | Gross profit | Margin | Revenue share |
|---|---|---|---|---|
| Fashion | ₹3.88 L | ₹1.65 L | 42.6% | 29.4% |
| Electronics | ₹4.91 L | ₹1.42 L | 29.0% | 37.2% |
| Home | ₹2.54 L | ₹1.03 L | 40.5% | 19.2% |
| Grocery | ₹1.88 L | ₹0.32 L | 17.2% | 14.2% |

**Discount depth vs margin**

| Discount band | Order lines | Margin |
|---|---|---|
| 0% | 312 | 39.1% |
| 1–10% | 338 | 34.0% |
| 11–20% | 248 | 26.1% |
| 21%+ | 41 | 16.4% |

**Return rate by payment method**

| Payment | Orders | Return rate |
|---|---|---|
| Wallet | 78 | 10.3% |
| Card | 168 | 9.5% |
| COD | 71 | 8.5% |
| UPI | 239 | 6.7% |

---

### 💡 Insights & recommendations

1. **Electronics brings the most revenue but Fashion brings the most profit.** Fashion earns ₹1.65 L at a 42.6% margin against Electronics' ₹1.42 L at 29%. *Recommendation:* shift festive ad spend towards Fashion and Home, and keep Electronics for traffic.
2. **Deep discounts cost more than half the margin.** Margin falls from 39.1% with no discount to 16.4% above 20% off. *Recommendation:* cap regular discounts at 10% and keep deeper offers for the festive window only.
3. **Electronics leads the return losses** at ₹58K of returned value, close to the next two categories combined. *Recommendation:* add size and compatibility checks on product pages and review the top returned items.
4. **The festive peak is real but buys revenue with discounts.** October–December averages ₹1.38 L a month against ₹1.01 L the rest of the year, but the average order value drops from ₹2,758 to ₹2,637.
5. **Repeat customers drive 85.8% of revenue.** *Recommendation:* a loyalty offer for second orders is cheaper than buying new traffic.
6. **COD is not the return problem it is assumed to be here.** Wallet and Card orders return more often, so a COD fee would not fix returns.

---

### ▶️ How to run

1. Create the tables with `schema.sql` in MySQL, PostgreSQL or SQLite.
2. Import each CSV from `data/` into the table with the same name.
3. Run `analysis_queries.sql` query by query. In PostgreSQL, replace `SUBSTR(order_date, 1, 7)` with `TO_CHAR(order_date, 'YYYY-MM')`.

---

### 🧭 Approach

1. **Frame the questions with stakeholders.** Category, finance and CX leads each had one question; these became the 10 queries.
2. **Model the data once.** A reusable view (`v_order_lines`) joins all four tables and calculates net revenue, cost and margin per order line, so every query uses the same definitions.
3. **Define the KPIs before querying.** Revenue counts only delivered orders; margin is net revenue minus landed cost; return rate is returned orders over all orders.
4. **Answer, then recommend.** Each result in this README ends in an action a business owner could take next quarter.

### 📁 Repository structure

| Path | Contents |
|---|---|
| `schema.sql` | Table definitions with keys and column notes |
| `analysis_queries.sql` | Reusable view plus Q1–Q10, each commented with the business question |
| `data/customers.csv` | 250 customers with city, region and segment |
| `data/products.csv` | 20 products across 4 categories with price and landed cost |
| `data/orders.csv` | 556 orders with channel, payment method and status |
| `data/order_items.csv` | 1,065 order lines with quantity and discount |

### 🧠 SQL techniques used

| Technique | Where |
|---|---|
| Views for a single source of truth | `v_order_lines` |
| CTEs | Monthly trend (Q2), repeat customers (Q9) |
| Window functions: `LAG`, `RANK`, `SUM() OVER()` | Month-over-month growth, channel ranking, revenue share |
| Conditional aggregation with `CASE` | Return and cancellation value, discount bands, festive vs rest of year |
| Multi-table joins | Every query through the view |

### ⚠️ Assumptions and limitations

- The dataset is synthetic, so the findings show the method rather than a real company's results.
- Landed cost is fixed per product for the year; real costs vary by supplier and season.
- Returned orders are counted at full value; partial refunds are not modelled.

### 🔜 Next steps

- Add a customer cohort view to track repeat rate by signup month.
- Build a Power BI page on top of `v_order_lines` so category managers can self-serve.
- Test the 10% discount cap as an A/B experiment before rolling it out.

---

👤 **Premveer Yadav** · Business Analyst · [LinkedIn](https://www.linkedin.com/in/premveeryadavofficial/)
