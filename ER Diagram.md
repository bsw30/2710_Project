

```mermaid
erDiagram
    %% Solid lines: identifying relationships (the child's key includes the parent's key).
    %% Dashed lines: non-identifying relationships (the child has its own key).

    %% Locations and staff
    Region        ||..o{ Store       : contains
    Store         ||..o{ Salesperson : employs
    Salesperson   |o..o| Store       : "manages store"
    Salesperson   |o..o| Region      : "manages region"

    %% Customers
    Customer      ||--o| Home        : "is a"
    Customer      ||--o| Business    : "is a"
    Customer      ||..|| Cart        : owns
    Customer      ||..o{ Orders      : places

    %% Catalog and shopping
    Administrator ||..o{ Product     : manages
    Cart          ||--o{ CartItem    : holds
    Product       ||--o{ CartItem    : "added as"

    %% Sales
    Salesperson   ||..o{ Orders      : handles
    Orders        ||..|{ OrderItem   : contains
    Product       ||..o{ OrderItem   : "sold as"
    Orders        ||..|| Payment     : "paid by"

    Region {
        int     regionId    PK
        varchar regionName  UK
        int     managerId   FK, UK
    }

    Store {
        int     storeId     PK
        varchar street
        varchar city
        char    state
        char    zip
        int     managerId   FK, UK
        int     regionId    FK
    }

    Salesperson {
        int     salespersonId PK
        varchar name
        varchar street
        varchar city
        char    state
        char    zip
        varchar email       UK
        varchar jobTitle
        decimal salary
        int     storeId     FK
    }

    Customer {
        int     customerId  PK
        varchar name
        varchar street
        varchar city
        char    state
        char    zip
        varchar kind        "home or business"
    }

    Home {
        int     customerId  PK, FK
        varchar maritalStatus
        varchar gender
        int     age         "18 or older"
        decimal income
    }

    Business {
        int     customerId  PK, FK
        varchar businessCategory
        decimal grossIncome
    }

    Administrator {
        int     adminId     PK
        varchar username    UK
        varchar email       UK
        varchar passwordHash "bcrypt hash"
        varchar accessLevel "owner, manager, staff"
    }

    Product {
        int     productId   PK
        varchar name        UK
        varchar category
        varchar description
        decimal price
        decimal cost
        int     stock
        varchar imageUrl
        boolean active      "false = retired"
        int     adminId     FK
    }

    Cart {
        int     cartId      PK
        int     customerId  FK, UK
    }

    CartItem {
        int     cartId      PK, FK
        int     productId   PK, FK
        int     quantity
    }

    Orders {
        int     orderId     PK
        date    orderDate
        int     customerId  FK
        int     salespersonId FK
    }

    OrderItem {
        int     orderItemId PK
        int     orderId     FK "unique with productId"
        int     productId   FK
        int     quantity
        decimal unitPrice   "price at time of sale"
        decimal unitCost    "cost at time of sale"
    }

    Payment {
        int      paymentId   PK
        int      orderId     FK, UK
        decimal  amount
        varchar  method      "card, paypal, invoice"
        varchar  status      "pending, paid, refunded"
        datetime paymentDate
    }
    
```