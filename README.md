# MiniCRM — Rails Coding Exercise

Welcome! This take-home exercise is designed to evaluate your ability to work with Ruby on Rails, model domain logic, write queries, and build a small but clean user experience. You'll be working in this starter Rails 7 application, which already includes authentication and a modern front-end setup.

---

## 🧱 Tech Stack (Pre-Installed)

- **Ruby** 3.3.10
- **Rails** 7.2.2.2
- **PostgreSQL**
- **Devise** for authentication (`User` model)
- **Pundit** for authorization (`app/policies` directory)
- **Haml** for templating
- **Bootstrap 5** + **Hotwire (Turbo + Stimulus)** for UI
- **ViewComponent** for reusable UI components
- **esbuild + Dart Sass** for JS/CSS bundling
- **No testing framework pre-installed** — you may choose and configure your own (RSpec, Minitest, etc.)

---

## 🚀 Setup Instructions

### Option A — Docker (recommended)

```bash
docker compose up
```

The first boot will:
1. Pull postgres:16 and build the Ruby dev image
2. Run `db:prepare` (create + migrate + seed) automatically
3. Start Rails, esbuild, and Sass watchers via foreman

Then visit **http://localhost:3000**

### Option B — Local

```bash
bundle install
yarn install
bin/rails db:create db:migrate db:seed
bin/dev
```

Requires Ruby 3.3.10 and a running PostgreSQL instance.

---

## 🔑 Demo Credentials

| Name | Email | Password |
|------|-------|----------|
| Alice Morgan | asm1@example.com | password |
| Bob Chen | asm2@example.com | password |
| Carol Davis | asm3@example.com | password |

Each user has their own contacts, sales, and budgets across 2024 and 2025 — including cross-user sales to demonstrate indirect commission calculations.

---

## 💼 Features Built

### Contacts
- Full CRUD — any authenticated user can create and view contacts
- Each contact has a `primary_user` (owner)
- Only the primary user can edit or delete their contacts

### Sales
- Full CRUD — any user can record a sale against any contact
- Only the sale's creator can edit or delete it
- Sales drive the commission report

### Budgets
- Per user per contact per year (unique constraint enforced at DB + model level)
- Users can only manage their own budgets

### Commission Report (`/report`)
- Shows Q1–Q4 breakdown for the current user in a selected year
- Year filter built from actual sales data (no hardcoded years)
- **Direct commission:** 5% of sales the user created
- **Indirect commission:** 2% of sales by other users on the user's own contacts
- Single SQL pass — no N+1, no Ruby loops (see `app/queries/commission_query.rb`)

---

## 🏗 Design Decisions

### `CommissionQuery` — plain Ruby query object
Commission logic lives in `app/queries/commission_query.rb`, not in a model or controller. A single SQL query uses `CASE WHEN` aggregates to calculate direct and indirect sales in one pass, returning a `Struct` per quarter. This keeps models thin, controllers thin, and the SQL easy to reason about and test in isolation.

### Shallow nested routes
```
resources :contacts do
  resources :sales,   shallow: true
  resources :budgets, shallow: true
end
```
Creation is nested (`POST /contacts/:id/sales`) so context is available. Edit/delete use clean top-level URLs (`/sales/:id`), avoiding deeply nested paths.

### Pundit authorization pattern
`verify_authorized` is set globally in `ApplicationController` as a safety net. Controllers with `index` actions using `policy_scope` opt out explicitly with `skip_after_action :verify_authorized, only: :index`. Authorization for resource actions is centralized in `before_action :authorize_<resource>` rather than inline in each action body — making it harder to accidentally skip and easier to read.

### ViewComponents
`CommissionTableComponent` encapsulates the quarterly report table. `StatCardComponent` provides a reusable summary stat card used across the report header. Both receive plain data objects (no ActiveRecord dependencies), making them easy to render in isolation.

---

## ⚖️ Trade-offs & TODOs

- **No tests** — given the time constraint, tests were not added. The commission logic in `CommissionQuery` is the highest-value target for unit tests; the policy classes would be next.
- **No pagination** — contacts and sales lists would need pagination at scale.
- **Budget vs commission** — budgets are tracked but not currently surfaced on the commission report. A "budget vs actuals" comparison column would be a natural next step.
- **Contact visibility** — all contacts are visible to all users (intentional, to allow cross-user selling). A more granular visibility model could be added via policy scopes.

---

## 📁 Key Files

```
app/
  queries/commission_query.rb       # Core commission calculation logic
  policies/                         # Pundit policies per resource
  components/
    commission_table_component.*    # Quarterly report table
    stat_card_component.*           # Reusable summary card
  controllers/
    reports_controller.rb           # Commission report
    contacts/sales/budgets_controller.rb
```
