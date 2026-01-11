<div align="center">

# 💼 Incubyte Salary Management API

**A production-ready RESTful API for managing employees and calculating salaries with country-specific tax deductions**

[![Ruby](https://img.shields.io/badge/Ruby-3.2+-CC342D?style=for-the-badge&logo=ruby&logoColor=white)](https://www.ruby-lang.org/)
[![Rails](https://img.shields.io/badge/Rails-8.1-CC0000?style=for-the-badge&logo=rubyonrails&logoColor=white)](https://rubyonrails.org/)
[![SQLite](https://img.shields.io/badge/SQLite-3-003B57?style=for-the-badge&logo=sqlite&logoColor=white)](https://www.sqlite.org/)
[![Tests](https://img.shields.io/badge/Tests-125%20Passing-success?style=for-the-badge&logo=checkmarx&logoColor=white)](#tdd-approach)

<br/>

[Getting Started](#-getting-started) •
[API Documentation](#-api-documentation) •
[Docker](#-docker-deployment) •
[Architecture](#-architecture--design-decisions)

</div>

---

## ✨ Features

<table>
<tr>
<td width="50%">

### 👥 Employee Management
- Full CRUD operations
- UUID-based identifiers
- Email validation & uniqueness
- Pagination, filtering & sorting

</td>
<td width="50%">

### 💰 Salary Calculations
- Country-specific TDS deductions
- India: 10% | USA: 12% | Others: 0%
- Aggregate metrics (min, max, avg)
- Filter by country or job title

</td>
</tr>
<tr>
<td width="50%">

### 🧪 Test-Driven Development
- 125 tests, 320 assertions
- Model, controller & service tests
- Comprehensive edge case coverage
- Red → Green → Refactor workflow

</td>
<td width="50%">

### 🚀 Production Ready
- Docker support with multi-stage builds
- API versioning (v1)
- Consistent error handling
- Data normalization

</td>
</tr>
<tr>
<td width="50%" colspan="2">

### 🔐 API Key Authentication
- Middleware-based authorization
- Secure comparison (timing attack prevention)
- Configurable via environment variable or Rails credentials
- Excluded paths for health checks & documentation

</td>
</tr>
</table>

---

## 🛠 Tech Stack

| Layer | Technology |
|:------|:-----------|
| **Framework** | Ruby on Rails 8.1.2 (API-only) |
| **Language** | Ruby 3.2+ |
| **Database** | SQLite3 |
| **Testing** | Minitest |
| **Serialization** | ActiveModelSerializers |
| **Documentation** | Apipie |
| **Containerization** | Docker |

---

## 🚀 Getting Started

### Prerequisites

- Ruby 3.2 or higher
- Bundler gem installed

### Quick Start

```bash
# 1. Clone & navigate
git clone <repository-url>
cd incubyte-sm-kata-ravi4k

# 2. Install dependencies
bundle install

# 3. Setup database
bin/rails db:create db:migrate db:seed

# 4. Start server
bin/rails server
```

🎉 **API is now running at** `http://localhost:3000`

### Setting Up API Key

The API requires authentication via an API key. Set the `API_KEY` environment variable:

```bash
# Option 1: Environment variable (recommended for development)
export API_KEY="your-secure-api-key-here"
bin/rails server

# Option 2: Using Rails credentials (recommended for production)
bin/rails credentials:edit
# Add: api_key: your-secure-api-key-here
```

### Running Tests

```bash
bin/rails test                    # Run all 125 tests
bin/rails test --verbose          # With detailed output
```

---

## 🐳 Docker Deployment

### Build & Run

```bash
# Build the image
docker build -t incubyte-salary-api .

# Run the container (with API key)
docker run -d -p 80:80 \
  -e RAILS_MASTER_KEY=$(cat config/master.key) \
  -e API_KEY="your-secure-api-key-here" \
  --name salary-api \
  incubyte-salary-api
```

### Docker Compose

Docker Compose file is provided for easier management and is ready for production use.

```bash
RAILS_MASTER_KEY=$(cat config/master.key) API_KEY="your-secure-api-key-here" docker-compose up -d
```

<details>
<summary><strong>🔒 Production Features</strong></summary>

- **Multi-stage builds** — Smaller final image size
- **Non-root user** — Enhanced security
- **jemalloc** — Improved memory management
- **Thruster** — HTTP caching & compression

</details>

---

## 📮 Postman Collection

Import the included collection for easy API testing:

📁 [`postman/Incubyte_Salary_API.postman_collection.json`](postman/Incubyte_Salary_API.postman_collection.json)

**Setup:**
1. Set `base_url` variable to `http://localhost:3000`
2. Set `api_key` variable to your API key

<details>
<summary><strong>📋 Collection Contents</strong></summary>

| Category | Requests |
|:---------|:---------|
| **Employees** | List (with filters), Get, Create, Update, Delete |
| **Salary Calculation** | Calculate net salary for employee |
| **Salary Metrics** | Metrics by country, Metrics by job title |
| **Health** | Health check endpoint |

</details>

---

## 🔐 Authentication

All API endpoints require authentication via an API key passed in the `X-Api-Key` header.

### Configuration

| Method | Priority | Usage |
|:-------|:---------|:------|
| **Environment Variable** | 1st | `export API_KEY="your-key"` |
| **Rails Credentials** | 2nd | `api_key: your-key` in credentials |

### Making Authenticated Requests

```bash
# Using curl
curl -H "X-Api-Key: your-api-key" http://localhost:3000/api/v1/employees

# Using httpie
http GET http://localhost:3000/api/v1/employees X-Api-Key:your-api-key
```

### Excluded Endpoints

The following endpoints do **not** require authentication:

| Endpoint | Purpose |
|:---------|:--------|
| `/up` | Health check |
| `/apipie` | API documentation |
| `/apipie.json` | API documentation (JSON) |

### Error Response

Requests without a valid API key receive:

```json
{
  "error": "Unauthorized",
  "message": "Invalid or missing API key. Please provide a valid API key in the X-Api-Key header."
}
```

**Status Code:** `401 Unauthorized`

---

## 📚 API Documentation

> **Base URL:** `/api/v1`
>
> **Interactive Docs:** Available at `/apipie` when server is running (no authentication required)

---

### 👥 Employees API

<details open>
<summary><strong>GET /api/v1/employees</strong> — List all employees</summary>

#### Query Parameters

| Parameter | Type | Description |
|:----------|:-----|:------------|
| `page` | integer | Page number (default: 1) |
| `per_page` | integer | Items per page (default: 25, max: 100) |
| `filters[country]` | string | Filter by country name |
| `filters[job_title]` | string | Filter by job title |
| `filters[name]` | string | Search by name (partial match) |
| `filters[min_salary]` | decimal | Minimum salary |
| `filters[max_salary]` | decimal | Maximum salary |
| `sort` | string | Sort by: `name`, `salary`, `created_at` |
| `order` | string | Sort order: `asc`, `desc` |

#### Response `200 OK`

```json
{
  "employees": [
    {
      "employee_id": "550e8400-e29b-41d4-a716-446655440000",
      "full_name": "John Doe",
      "job_title": "Software Engineer",
      "salary": "100000.0",
      "email": "john.doe@example.com",
      "country": { "code": "IN", "name": "India" },
      "created_at": "2026-01-10T10:00:00.000Z",
      "updated_at": "2026-01-10T10:00:00.000Z"
    }
  ],
  "meta": {
    "current_page": 1,
    "per_page": 25,
    "total_count": 1,
    "total_pages": 1
  }
}
```

</details>

<details>
<summary><strong>GET /api/v1/employees/:employee_id</strong> — Get employee details</summary>

#### Response `200 OK`

```json
{
  "employee_id": "550e8400-e29b-41d4-a716-446655440000",
  "full_name": "John Doe",
  "job_title": "Software Engineer",
  "salary": "100000.0",
  "email": "john.doe@example.com",
  "country": { "code": "IN", "name": "India" },
  "created_at": "2026-01-10T10:00:00.000Z",
  "updated_at": "2026-01-10T10:00:00.000Z"
}
```

#### Error `404 Not Found`

```json
{ "error": "Employee not found" }
```

</details>

<details>
<summary><strong>POST /api/v1/employees</strong> — Create employee</summary>

#### Request Body

```json
{
  "employee": {
    "full_name": "John Doe",
    "job_title": "Software Engineer",
    "country_code": "IN",
    "salary": 100000.0,
    "email": "john.doe@example.com"
  }
}
```

#### Field Validations

| Field | Rules |
|:------|:------|
| `full_name` | Required. 2-100 chars. Letters, spaces, hyphens, apostrophes, periods only |
| `job_title` | Required. 2-100 characters |
| `country_code` | Required. Valid 2-3 letter code (e.g., "IN", "US", "UK") |
| `salary` | Required. Must be > 0 and ≤ 100,000,000 |
| `email` | Optional. Valid format. Must be unique |

#### Response `201 Created`

Returns the created employee object.

#### Error `422 Unprocessable Entity`

```json
{
  "errors": {
    "full_name": ["can't be blank"],
    "salary": ["must be greater than 0"]
  }
}
```

#### Error `400 Bad Request`

```json
{ "error": "Invalid country code" }
```

</details>

<details>
<summary><strong>PATCH /api/v1/employees/:employee_id</strong> — Update employee</summary>

#### Request Body

```json
{
  "employee": {
    "full_name": "Jane Doe",
    "salary": 120000.0
  }
}
```

#### Response `200 OK`

Returns the updated employee object.

</details>

<details>
<summary><strong>DELETE /api/v1/employees/:employee_id</strong> — Delete employee</summary>

#### Response `204 No Content`

No response body.

</details>

---

### 💰 Salary Calculation API

<details open>
<summary><strong>GET /api/v1/employees/:employee_id/salary</strong> — Calculate net salary</summary>

Calculates deductions and net salary based on the employee's country TDS rate.

#### TDS Rates by Country

| Country | Code | TDS Rate |
|:--------|:-----|:---------|
| 🇮🇳 India | IN | **10%** |
| 🇺🇸 United States | US | **12%** |
| 🌍 All others | — | **0%** |

#### Response `200 OK`

```json
{
  "employee_id": "550e8400-e29b-41d4-a716-446655440000",
  "country": "India",
  "gross_salary": 100000.0,
  "tds_rate": 10.0,
  "tds_deduction": 10000.0,
  "net_salary": 90000.0
}
```

</details>

---

### 📊 Salary Metrics API

<details open>
<summary><strong>GET /api/v1/salaries/metrics</strong> — Get aggregate salary metrics</summary>

#### Query Parameters

| Parameter | Required | Description |
|:----------|:---------|:------------|
| `filter_by` | ✅ | `country` or `job_title` |
| `filter_value` | ✅ | Country code (e.g., "IN") or job title |
| `metrics[]` | ❌ | `avg`, `min`, `max`, `count` (default: all) |

#### Example Request

```
GET /api/v1/salaries/metrics?filter_by=country&filter_value=IN&metrics[]=avg&metrics[]=min&metrics[]=max&metrics[]=count
```

#### Response `200 OK`

```json
{
  "filter_by": "country",
  "filter_value": "IN",
  "metrics": {
    "avg_salary": 125000.0,
    "min_salary": 100000.0,
    "max_salary": 150000.0,
    "employee_count": 2
  }
}
```

#### Error Responses

| Status | Error |
|:-------|:------|
| `400` | Invalid filter_by parameter. Allowed values: country, job_title |
| `400` | Invalid country code: INVALID |
| `400` | filter_value parameter cannot be blank |
| `400` | Invalid metrics parameter. Allowed values: avg, min, max, count |

</details>

---

## ⚠️ Error Handling

### HTTP Status Codes

| Code | Meaning |
|:-----|:--------|
| `200` | ✅ Success |
| `201` | ✅ Created |
| `204` | ✅ No Content (deletion successful) |
| `400` | ❌ Bad Request (invalid parameters) |
| `401` | ❌ Unauthorized (missing/invalid API key) |
| `404` | ❌ Not Found |
| `422` | ❌ Validation errors |
| `500` | ❌ Internal Server Error |

### Response Formats

**Single error:**
```json
{ "error": "Error message" }
```

**Validation errors:**
```json
{
  "errors": {
    "field_name": ["error 1", "error 2"]
  }
}
```

---

## 🧪 TDD Approach

This project was built using strict **Test-Driven Development**:

```
🔴 Red     →  Write a failing test
🟢 Green   →  Write minimal code to pass
🔵 Refactor →  Improve while keeping tests green
```

### Test Coverage

| Layer | Coverage |
|:------|:---------|
| **Models** | Validations, associations, callbacks, business logic |
| **Controllers** | CRUD, pagination, filtering, sorting, error handling |
| **Services** | Salary calculations, metrics aggregation, edge cases |

### Running Tests

```bash
bin/rails test                                    # All tests
bin/rails test test/models/employee_test.rb     # Specific file
bin/rails test -n test_name                      # Specific test
```

---

## 🏗 Architecture & Design Decisions

### Domain Model

```
┌─────────────────┐         ┌─────────────────┐
│    Employee     │         │     Country     │
├─────────────────┤         ├─────────────────┤
│ employee_id     │────────▶│ id              │
│ full_name       │         │ code            │
│ job_title       │         │ name            │
│ salary          │         │ tds_rate        │
│ email           │         └─────────────────┘
│ country_id (FK) │
└─────────────────┘
```

### Key Design Decisions

<details>
<summary><strong>🌍 Separate Country Model</strong></summary>

Instead of storing country/TDS directly on employees:
- **Extensibility** — Update TDS for all employees at once
- **Data Integrity** — Validated and normalized country codes
- **Scalability** — Add countries without migrations

</details>

<details>
<summary><strong>🔑 UUID Employee IDs</strong></summary>

Auto-generated via `AutoGeneratedId` concern:
- **Security** — Prevents enumeration attacks
- **Uniqueness** — Works across distributed systems
- **RESTful** — Clean, opaque identifiers

</details>

<details>
<summary><strong>⚙️ Service Layer Pattern</strong></summary>

`SalaryCalculator` encapsulates business logic:
- **Single Responsibility** — Controllers stay thin
- **Testability** — Easy unit testing
- **Reusability** — Share logic across features

</details>

<details>
<summary><strong>📦 Constants Organization</strong></summary>

Centralized in constant classes:
- `EmployeeConstants` — Salary limits, regex patterns
- `CountryConstants` — Code lengths, TDS limits
- `SalaryConstants::Metrics` — Filter types, metric types

</details>

---

## 🤖 AI Usage

This project was developed with AI assistance for transparency:

### Tools Used

**Github Copilot** with Claude as the AI model

### How AI Helped

| Area | Usage |
|:-----|:------|
| **Scaffolding** | Initial controller, model, service structure |
| **Testing** | Comprehensive test scenarios & edge cases |
| **Documentation** | README structure & API documentation |
| **Refactoring** | Code organization & best practices |
| **Data Generation** | Country seeds & validation constants |

### Sample Prompts

<details>
<summary><strong>📝 Prompts used</strong></summary>

**Initial Setup:**
> "Create a Rails API-only application structure for an employee salary management system. I need CRUD for employees with fields: full_name, job_title, country, and salary. Use UUID for employee IDs and follow RESTful conventions."

**TDD:**
> "Write failing tests for an Employee model that validates: full_name (required, 2-100 chars, letters only), job_title (required), salary (positive number, max 100 million). Follow TDD - tests should fail first."

**Service Layer:**
> "Create a SalaryCalculator service class that calculates net salary with TDS deductions. India has 10% TDS, US has 12%, other countries have 0%."

**Database Design:**
> "Instead of storing country as a string on employees, create a separate Country model with code, name, and tds_rate. Link employees to countries via foreign key."

**Edge Cases:**
> "Add comprehensive validation tests for edge cases: duplicate emails (case-insensitive), salary at exactly max value, names with apostrophes and hyphens like O'Brien or Mary-Jane."

</details>

### Human Decisions

All architectural choices remained human-driven:
- Domain model design (Country separation)
- Service layer pattern
- Validation rules & constraints
- API response formats
- Error handling strategy

---

## Seeded Countries

| Code          | Country | TDS Rate |
|:--------------|:--------|:---------|
| IN        | India | 10% |
| US        | United States | 12% |
| UK        | United Kingdom | 0% |
| CA        | Canada | 0% |
| AU        | Australia | 0% |
| DE        | Germany | 0% |
| FR        | France | 0% |
| JP        | Japan | 0% |
| SG        | Singapore | 0% |
| *...and more* | | |

```bash
bin/rails db:seed  # Populate countries table
```

---

<div align="center">

*This project is part of the Incubyte hiring process coding exercise*

</div>
