# FinLog API Documentation
> **Target Audience:** Frontend Developers & AI Coding Agents (Cursor, Claude, Copilot, v0, etc.)  
> **Version:** 1.0.0  
> **Backend Framework:** Laravel (PHP 8.5, Laravel Sanctum, MySQL)  
> **Base URL:** `http://localhost:8000/api` (Development) / `/api` (Relative)

---

## 1. Architectural Overview & Conventions

FinLog is a personal budgeting and financial tracking system designed to manage monthly income, allocate budgets into categorical spending buckets, and track expense/income transactions against those allocations.

### 1.1 Global Headers
All requests sent to `/api/*` **must** include the following HTTP headers:

| Header | Value | Description |
|---|---|---|
| `Accept` | `application/json` | Enforces Laravel to return JSON responses even for errors & validation. |
| `Content-Type` | `application/json` | Required for `POST`, `PUT`, `PATCH` request bodies. |
| `Authorization` | `Bearer <access_token>` | Required for all protected routes (omitted only for `/register` & `/login`). |

### 1.2 Unified Response Format

The backend uses two standard response formats:

#### A. Resource Endpoints (`/api/categories`, `/api/allocations`, etc.)
Managed via `ApiResponseTrait`:

**Success Response Envelope (`200 OK`, `201 Created`):**
```json
{
  "success": true,
  "message": "Operation description message",
  "data": { ... } // Object, Array of objects, or null
}
```

**Error Response Envelope (`400`, `401`, `404`, `422`, `500`):**
```json
{
  "success": false,
  "message": "Error description message",
  "errors": {
    "field_name": [
      "Validation or specific error message"
    ]
  } // Can be an object of field errors, a string, or null
}
```

#### B. Auth Endpoints (`/api/register`, `/api/login`, `/api/logout`, `/api/me`)
Direct JSON responses (Laravel standard):
- **Register / Login (`201` / `200`):** Returns `{ "message": "...", "user": { ... }, "access_token": "...", "token_type": "Bearer" }`
- **Logout (`200`):** Returns `{ "message": "Successfully logged out" }`
- **Me Profile (`200`):** Returns `{ "user": { ... } }`
- **Validation Errors (`422`):** Returns `{ "message": "...", "errors": { "field": [...] } }`

---

## 2. Domain Model & Relational Hierarchy

```mermaid
erDiagram
    User ||--o{ Category : "owns"
    User ||--o{ MonthlyBudget : "plans"
    User ||--o{ Transaction : "logs"
    Category ||--o{ AllocationItem : "contains"
    MonthlyBudget ||--o{ BudgetAllocation : "divides into"
    AllocationItem ||--o{ BudgetAllocation : "configured in"
    BudgetAllocation ||--o{ Transaction : "tracks against (optional)"
```

### Relational Constraints & Business Rules
1. **User Isolation:** All records belong to the authenticated user. Users cannot view, update, or associate foreign data.
2. **Soft Deletes:** `Category`, `AllocationItem`, `MonthlyBudget`, `BudgetAllocation`, and `Transaction` utilize Laravel `SoftDeletes`. Deleted records are excluded from normal queries and foreign-key checks (`whereNull('deleted_at')`).
3. **Period Normalization:** The `period` field in `MonthlyBudget` is strictly formatted as `YYYY-MM-01` (start of the month). Passing any date (e.g., `2026-11-20`) will automatically be normalized to `2026-11-01`.
4. **Unique Budget Period:** A user can only have **one** `MonthlyBudget` per monthly period (`unique(['user_id', 'period'])`).
5. **Unique Allocation Per Month:** Within a specific `MonthlyBudget`, each `AllocationItem` can only be allocated **once** (`unique(['monthly_budget_id', 'allocation_item_id'])`).
6. **Monetary Values (Currency):** `income_amount`, `target_amount`, and `amount` are stored as `unsignedBigInteger` and cast to `integer`. No decimals/floats are used. Amounts represent the smallest currency unit (e.g. IDR Rupiah as whole number, or Cents).
7. **Transaction Classification:** Transactions have `type: 'expense' | 'income'`. They can optionally link to a `budget_allocation_id` (nullable).
8. **Route Aliasing:** `/api/allocations` is an identical alias route to `/api/allocation-items`.

---

## 3. TypeScript Type Definitions

AI agents and Frontend engineers should use these exact TypeScript definitions:

```typescript
// ==========================================
// Base Envelopes
// ==========================================

export interface ApiResponse<T> {
  success: boolean;
  message: string;
  data: T;
}

export interface ApiErrorResponse {
  success: boolean;
  message: string;
  errors?: Record<string, string[]> | string | null;
}

// ==========================================
// Auth Types
// ==========================================

export interface User {
  id: number;
  name: string;
  email: string;
  email_verified_at?: string | null;
  created_at: string;
  updated_at: string;
}

export interface AuthSuccessResponse {
  message: string;
  user: User;
  access_token: string;
  token_type: 'Bearer';
}

export interface RegisterPayload {
  name: string;
  email: string;
  password: string;
  password_confirmation: string;
}

export interface LoginPayload {
  email: string;
  password: string;
}

// ==========================================
// Domain Models
// ==========================================

export interface Category {
  id: number;
  user_id: number;
  name: string;
  created_at: string;
  updated_at: string;
  deleted_at?: string | null;
  allocations?: AllocationItem[];
  allocation_items?: AllocationItem[];
}

export interface AllocationItem {
  id: number;
  category_id: number;
  name: string;
  created_at: string;
  updated_at: string;
  deleted_at?: string | null;
  category?: Category;
  budget_allocations?: BudgetAllocation[];
}

export interface MonthlyBudget {
  id: number;
  user_id: number;
  period: string; // ISO date string: "YYYY-MM-01"
  income_amount: number; // Integer (in IDR / cents)
  created_at: string;
  updated_at: string;
  deleted_at?: string | null;
  budget_allocations?: BudgetAllocation[];
}

export interface BudgetAllocation {
  id: number;
  monthly_budget_id: number;
  allocation_item_id: number;
  target_amount: number; // Integer
  created_at: string;
  updated_at: string;
  deleted_at?: string | null;
  monthly_budget?: MonthlyBudget;
  allocation_item?: AllocationItem;
  transactions?: Transaction[];
}

export type TransactionType = 'expense' | 'income';

export interface Transaction {
  id: number;
  user_id: number;
  budget_allocation_id?: number | null;
  name: string;
  type: TransactionType;
  amount: number; // Integer
  transaction_date: string; // ISO date string: "YYYY-MM-DD"
  created_at: string;
  updated_at: string;
  deleted_at?: string | null;
  budget_allocation?: BudgetAllocation | null;
}

// ==========================================
// Request Payloads
// ==========================================

export interface CreateCategoryPayload {
  name: string;
}

export interface UpdateCategoryPayload {
  name: string;
}

export interface CreateAllocationItemPayload {
  category_id: number;
  name: string;
}

export interface UpdateAllocationItemPayload {
  category_id?: number;
  name?: string;
}

export interface CreateMonthlyBudgetPayload {
  period: string; // e.g. "2026-11-01" or "2026-11"
  income_amount: number; // >= 0
}

export interface UpdateMonthlyBudgetPayload {
  period?: string;
  income_amount?: number;
}

export interface CreateBudgetAllocationPayload {
  monthly_budget_id: number;
  allocation_item_id: number;
  target_amount: number; // >= 0
}

export interface UpdateBudgetAllocationPayload {
  monthly_budget_id?: number;
  allocation_item_id?: number;
  target_amount?: number;
}

export interface CreateTransactionPayload {
  name: string;
  type: TransactionType;
  amount: number; // >= 0
  transaction_date: string; // "YYYY-MM-DD"
  budget_allocation_id?: number | null;
}

export interface UpdateTransactionPayload {
  name?: string;
  type?: TransactionType;
  amount?: number;
  transaction_date?: string;
  budget_allocation_id?: number | null;
}

// ==========================================
// Query Filter Parameters
// ==========================================

export interface MonthlyBudgetFilterParams {
  period?: string; // Filter exact month: "YYYY-MM-DD" (start of month)
  year?: string | number; // Filter all months in a year: e.g. "2026"
}

export interface BudgetAllocationFilterParams {
  monthly_budget_id?: number | string;
  allocation_item_id?: number | string;
}

export interface AllocationItemFilterParams {
  category_id?: number | string;
}

export interface TransactionFilterParams {
  type?: TransactionType;
  budget_allocation_id?: number | string;
  start_date?: string; // "YYYY-MM-DD"
  end_date?: string; // "YYYY-MM-DD"
  month?: string; // "YYYY-MM" (e.g. "2026-11")
}
```

---

## 4. Endpoints Reference

### 4.1 Authentication

#### 1. Register
- **Endpoint:** `POST /api/register`
- **Auth:** Public
- **Request Body:**
  ```json
  {
    "name": "Jane Doe",
    "email": "jane@example.com",
    "password": "Password123!",
    "password_confirmation": "Password123!"
  }
  ```
- **Validation Rules:**
  - `name`: required | string | max:255
  - `email`: required | string | email | lowercase | max:255 | unique:users
  - `password`: required | string | confirmed | min:8
- **Response `201 Created`:**
  ```json
  {
    "message": "User registered successfully",
    "user": {
      "id": 1,
      "name": "Jane Doe",
      "email": "jane@example.com",
      "created_at": "2026-11-07T10:00:00.000000Z",
      "updated_at": "2026-11-07T10:00:00.000000Z"
    },
    "access_token": "1|AbCdEf123456...",
    "token_type": "Bearer"
  }
  ```
- **Response `422 Unprocessable Entity`:**
  ```json
  {
    "message": "The email has already been taken. (and 1 more error)",
    "errors": {
      "email": ["The email has already been taken."],
      "password": ["The password field confirmation does not match."]
    }
  }
  ```

---

#### 2. Login
- **Endpoint:** `POST /api/login`
- **Auth:** Public
- **Request Body:**
  ```json
  {
    "email": "jane@example.com",
    "password": "Password123!"
  }
  ```
- **Response `200 OK`:**
  ```json
  {
    "message": "Login successful",
    "user": {
      "id": 1,
      "name": "Jane Doe",
      "email": "jane@example.com",
      "created_at": "2026-11-07T10:00:00.000000Z",
      "updated_at": "2026-11-07T10:00:00.000000Z"
    },
    "access_token": "2|GhIjKl789012...",
    "token_type": "Bearer"
  }
  ```
- **Response `401 Unauthorized`:**
  ```json
  {
    "message": "Invalid login credentials"
  }
  ```

---

#### 3. Logout
- **Endpoint:** `POST /api/logout`
- **Auth:** Protected (`Bearer <token>`)
- **Response `200 OK`:**
  ```json
  {
    "message": "Successfully logged out"
  }
  ```

---

#### 4. Get Current User Profile (`Me`)
- **Endpoint:** `GET /api/me`
- **Auth:** Protected (`Bearer <token>`)
- **Response `200 OK`:**
  ```json
  {
    "user": {
      "id": 1,
      "name": "Jane Doe",
      "email": "jane@example.com",
      "email_verified_at": null,
      "created_at": "2026-11-07T10:00:00.000000Z",
      "updated_at": "2026-11-07T10:00:00.000000Z"
    }
  }
  ```

---

### 4.2 Categories (`/api/categories`)
Groups spending allocations (e.g., "Living Expenses", "Savings & Investments", "Entertainment").

| Method | URI | Description |
|---|---|---|
| `GET` | `/api/categories` | List all user categories (eager loads `allocations`) |
| `POST` | `/api/categories` | Create new category |
| `GET` | `/api/categories/{id}` | Get category detail (with `allocations`) |
| `PUT/PATCH` | `/api/categories/{id}` | Update category |
| `DELETE` | `/api/categories/{id}` | Soft delete category |

#### Store Request Body
```json
{
  "name": "Living Expenses"
}
```
*Validation:* `name`: `required|string|max:255`.

#### Success Response Example (`GET /api/categories`)
```json
{
  "success": true,
  "message": "Categories retrieved successfully",
  "data": [
    {
      "id": 1,
      "user_id": 1,
      "name": "Living Expenses",
      "created_at": "2026-11-07T10:00:00.000000Z",
      "updated_at": "2026-11-07T10:00:00.000000Z",
      "deleted_at": null,
      "allocations": [
        {
          "id": 10,
          "category_id": 1,
          "name": "Groceries",
          "created_at": "2026-11-07T10:00:00.000000Z",
          "updated_at": "2026-11-07T10:00:00.000000Z"
        }
      ]
    }
  ]
}
```

---

### 4.3 Allocation Items (`/api/allocation-items` or `/api/allocations`)
Specific spending items under a category (e.g., "Groceries", "Rent", "Netflix").

> **Note:** `/api/allocations` is an identical route alias to `/api/allocation-items`.

| Method | URI | Description |
|---|---|---|
| `GET` | `/api/allocation-items` | List items. Query param: `?category_id=1` |
| `POST` | `/api/allocation-items` | Create new allocation item |
| `GET` | `/api/allocation-items/{id}` | Show item (eager loads `category`, `budgetAllocations`) |
| `PUT/PATCH` | `/api/allocation-items/{id}` | Update allocation item |
| `DELETE` | `/api/allocation-items/{id}` | Soft delete allocation item |

#### Store Request Body
```json
{
  "category_id": 1,
  "name": "Electricity Bill"
}
```
*Validation:*
- `category_id`: `required|integer|exists:categories,id` (must belong to authenticated user).
- `name`: `required|string|max:255`.

#### Update Request Body (`PUT/PATCH`)
```json
{
  "category_id": 1,
  "name": "Electricity & Water Bill"
}
```
*Validation:* All fields are `sometimes|required`.

---

### 4.4 Monthly Budgets (`/api/monthly-budgets`)
Header record planning total income for a given month.

| Method | URI | Description |
|---|---|---|
| `GET` | `/api/monthly-budgets` | List budgets. Filters: `?period=2026-11-01` or `?year=2026` |
| `POST` | `/api/monthly-budgets` | Create monthly budget plan |
| `GET` | `/api/monthly-budgets/{id}` | Show budget detail with all `budgetAllocations` |
| `PUT/PATCH` | `/api/monthly-budgets/{id}` | Update budget period or income |
| `DELETE` | `/api/monthly-budgets/{id}` | Soft delete monthly budget |

#### Query Parameters for `GET /api/monthly-budgets`
- `period`: Filter exact monthly date (`YYYY-MM-DD` or `YYYY-MM`). Backend auto-normalizes to start of month.
- `year`: Filter all records in that year (e.g. `year=2026`).

#### Store Request Body
```json
{
  "period": "2026-11-01",
  "income_amount": 15000000
}
```
*Validation:*
- `period`: `required|date` (Unique per user. If duplicate exists, returns 422: `"Monthly budget for this period already exists."`).
- `income_amount`: `required|numeric|min:0` (Integer representation).

#### Success Response Example (`GET /api/monthly-budgets/{id}`)
```json
{
  "success": true,
  "message": "Monthly budget retrieved successfully",
  "data": {
    "id": 5,
    "user_id": 1,
    "period": "2026-11-01",
    "income_amount": 15000000,
    "created_at": "2026-11-07T10:00:00.000000Z",
    "updated_at": "2026-11-07T10:00:00.000000Z",
    "deleted_at": null,
    "budget_allocations": [
      {
        "id": 12,
        "monthly_budget_id": 5,
        "allocation_item_id": 2,
        "target_amount": 3000000,
        "allocation_item": {
          "id": 2,
          "category_id": 1,
          "name": "Groceries",
          "category": {
            "id": 1,
            "name": "Living Expenses"
          }
        }
      }
    ]
  }
}
```

---

### 4.5 Budget Allocations (`/api/budget-allocations`)
Allocates a targeted amount to an `AllocationItem` inside a `MonthlyBudget`.

| Method | URI | Description |
|---|---|---|
| `GET` | `/api/budget-allocations` | List allocations. Filters: `?monthly_budget_id=5`, `?allocation_item_id=2` |
| `POST` | `/api/budget-allocations` | Create budget allocation target |
| `GET` | `/api/budget-allocations/{id}` | Show allocation detail (with `transactions`) |
| `PUT/PATCH` | `/api/budget-allocations/{id}` | Update target amount or item |
| `DELETE` | `/api/budget-allocations/{id}` | Soft delete budget allocation |

#### Store Request Body
```json
{
  "monthly_budget_id": 5,
  "allocation_item_id": 2,
  "target_amount": 3000000
}
```
*Validation:*
- `monthly_budget_id`: `required|integer|exists:monthly_budgets,id` (must belong to user).
- `allocation_item_id`: `required|integer|exists:allocation_items,id` (category must belong to user).
- Pair `(monthly_budget_id, allocation_item_id)` must be unique. If duplicate, returns 422: `"A budget allocation for this item already exists in the selected monthly budget."`.
- `target_amount`: `required|numeric|min:0`.

---

### 4.6 Transactions (`/api/transactions`)
Records actual financial spendings or incomes.

| Method | URI | Description |
|---|---|---|
| `GET` | `/api/transactions` | List transactions with filters |
| `POST` | `/api/transactions` | Create new transaction |
| `GET` | `/api/transactions/{id}` | Show transaction detail |
| `PUT/PATCH` | `/api/transactions/{id}` | Update transaction |
| `DELETE` | `/api/transactions/{id}` | Soft delete transaction |

#### Query Parameters for `GET /api/transactions`
- `type`: `'expense'` or `'income'`
- `budget_allocation_id`: Filter by specific budget allocation
- `start_date`: Filter `transaction_date >= start_date` (`YYYY-MM-DD`)
- `end_date`: Filter `transaction_date <= end_date` (`YYYY-MM-DD`)
- `month`: Filter by year and month string format `YYYY-MM` (e.g. `month=2026-11`)

#### Store Request Body
```json
{
  "name": "Supermarket Grocery Run",
  "type": "expense",
  "amount": 250000,
  "transaction_date": "2026-11-07",
  "budget_allocation_id": 12
}
```
*Validation:*
- `name`: `required|string|max:255`
- `type`: `required|in:expense,income`
- `amount`: `required|numeric|min:0`
- `transaction_date`: `required|date` (`YYYY-MM-DD`)
- `budget_allocation_id`: `nullable|integer|exists:budget_allocations,id` (must belong to the user's monthly budget)

#### Success Response Example (`GET /api/transactions/{id}`)
```json
{
  "success": true,
  "message": "Transaction retrieved successfully",
  "data": {
    "id": 101,
    "user_id": 1,
    "budget_allocation_id": 12,
    "name": "Supermarket Grocery Run",
    "type": "expense",
    "amount": 250000,
    "transaction_date": "2026-11-07",
    "created_at": "2026-11-07T10:15:00.000000Z",
    "updated_at": "2026-11-07T10:15:00.000000Z",
    "deleted_at": null,
    "budget_allocation": {
      "id": 12,
      "monthly_budget_id": 5,
      "target_amount": 3000000,
      "allocation_item": {
        "id": 2,
        "name": "Groceries",
        "category": {
          "id": 1,
          "name": "Living Expenses"
        }
      },
      "monthly_budget": {
        "id": 5,
        "period": "2026-11-01",
        "income_amount": 15000000
      }
    }
  }
}
```

---

## 5. Frontend Implementation Recipes

### 5.1 Axios / Fetch Client Setup
```typescript
import axios from 'axios';

export const apiClient = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL || 'http://localhost:8000/api',
  headers: {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  },
});

// Request interceptor to attach bearer token
apiClient.interceptors.request.use((config) => {
  const token = localStorage.getItem('finlog_token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Response interceptor to handle unauthenticated 401
apiClient.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      localStorage.removeItem('finlog_token');
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);
```

### 5.2 TanStack Query (React / Vue Query) Cache Keys Pattern
When using TanStack Query, use standard hierarchical cache keys for robust cache invalidation:

```typescript
export const queryKeys = {
  auth: {
    me: ['auth', 'me'] as const,
  },
  categories: {
    all: ['categories'] as const,
    detail: (id: number) => ['categories', id] as const,
  },
  allocationItems: {
    all: (categoryId?: number) => ['allocation-items', { categoryId }] as const,
    detail: (id: number) => ['allocation-items', id] as const,
  },
  monthlyBudgets: {
    all: (filters?: { period?: string; year?: number }) => ['monthly-budgets', filters] as const,
    detail: (id: number) => ['monthly-budgets', id] as const,
  },
  budgetAllocations: {
    all: (budgetId?: number) => ['budget-allocations', { budgetId }] as const,
    detail: (id: number) => ['budget-allocations', id] as const,
  },
  transactions: {
    all: (filters?: Record<string, unknown>) => ['transactions', filters] as const,
    detail: (id: number) => ['transactions', id] as const,
  },
};
```

### 5.3 Typical User Flow & Calculations on Frontend
1. **Monthly Budget Dashboard:**
   - Call `GET /api/monthly-budgets?period=YYYY-MM-01`.
   - Read `income_amount`.
   - Calculate **Total Allocated**: sum of all `budget_allocations.target_amount`.
   - Calculate **Unallocated Income**: `income_amount - Total Allocated`.
2. **Allocation Spending Progress Bar:**
   - For a given `budget_allocation_id`, query transactions with `GET /api/transactions?budget_allocation_id={id}&type=expense`.
   - Calculate **Total Spent**: sum of `transaction.amount`.
   - Calculate **Remaining Budget**: `target_amount - Total Spent`.
   - Calculate **Spending Percentage**: `(Total Spent / target_amount) * 100`.
3. **Handling Form Validation Errors (HTTP 422):**
   - The response payload contains `errors: Record<string, string[]>`.
   - Bind `errors[field][0]` directly under the relevant input field in your form state.

