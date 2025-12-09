# MarkX Robot — Technical Reference

This document is the single source of truth for the MarkX automation project. It covers structure, specifications, development guidelines, and collaboration standards for the Node.js API and Robot Framework tests.

## 1. Project Structure Analysis

### Directory Hierarchy and Key Components
- `apps\api\`
  - `.env`: Environment variables (MongoDB connection, port).
  - `.babelrc`: Babel preset (`es2015`) for runtime transpilation.
  - `package.json`: API project metadata and scripts (`start`, `dev`).
  - `build\`
    - `app.js`: Express app entry point (compiled/minified, ES module syntax).
    - `controllers\tasks.js`: Task controller operations (compiled/minified).
    - `models\task.js`: Mongoose model definition for tasks.
    - `schemas\task.js`: Joi validation schemas for request bodies/params.
- `apps\markx.apk`: Android application under test.
- `resources\base.resource`: Robot Framework resource settings (includes `AppiumLibrary`).
- `tests\login.robot`: Robot Framework test suite for app login.
- `logs\` and `results\`: Generated Robot test reports (`log.html`, `report.html`, `output.xml`).
- Root-level:
  - `package.json`: Appium server configuration for local execution.
  - `package-lock.json`: NPM lockfile for root dependencies (Appium).
  - `apps\api\yarn.lock`: Yarn lockfile for API dependencies.

### Main Entry Points and Core Modules
- API:
  - Entry point: `apps\api\build\app.js`
  - Core modules:
    - Routing and middleware initialization
    - Controllers (`build\controllers\tasks.js`)
    - Mongoose models (`build\models\task.js`)
    - Joi validation schemas (`build\schemas\task.js`)
- Mobile test suite:
  - Entry point: `tests\login.robot`
  - Base resource: `resources\base.resource` (imports `AppiumLibrary`)
- Appium server:
  - Started from root (`npx appium`), listens on `http://localhost:4723`

### Dependencies and External Integrations
- API (`apps\api\package.json`):
  - Runtime: `express`, `mongoose`, `cors`, `dotenv`, `express-joi-validation`, `joi`, `ip`
  - Dev: `babel-cli`, `babel-preset-es2015`, `nodemon`
- Root (`package.json`):
  - Runtime: `appium`
  - Dev: `appium-uiautomator2-driver`
- External systems:
  - MongoDB Atlas cluster via `MONGO_URI` in `.env`
  - Android emulator (`udid=emulator-5554`), UIAutomator2 driver
  - Appium server (`http://localhost:4723`)

---

## 2. Technical Specifications

### Programming Languages and Frameworks Used
- API: JavaScript (ES6 modules), Express, Mongoose, Joi, Babel 6 runtime transpilation
- Tests: Robot Framework (keyword-driven), AppiumLibrary
- Mobile app: Android APK (`apps\markx.apk`)

### Architectural Patterns and Design Decisions
- API
  - Layered structure:
    - Routes defined in `app.js` (Express)
    - Controllers enforce business logic (`create`, `list`, `remove`, `done`, `todo`)
    - Mongoose ODM for persistence
    - Joi + `express-joi-validation` for input validation (body and params)
  - Middleware:
    - CORS (allow all)
    - JSON and URL-encoded body parsing
    - Error handling with Joi-aware responses (`400` on validation)
  - Status code conventions:
    - `201` on creation
    - `200` on list reads
    - `204` on deletes and state changes
    - `404` when resource not found
    - `409` on duplicate task text
    - `500` on unexpected errors
- Tests
  - Robot suite targets E2E login flow against the Android app
  - Appium server orchestrates device interactions

### Database Schema
- Collection: `Task`
- Fields:
  - `_id`: MongoDB ObjectId (24-char alphanumeric)
  - `text`: `String` (task title, required)
  - `is_done`: `Boolean` (default `false`)
- Mongoose model options:
  - `versionKey: false`
  - No timestamps (no `createdAt`/`updatedAt`)

### Data Flow
- Mobile app startup:
  - User enters API IP in the app (`resource-id="apiIp"`)
  - App connects to `http://<IP>:3333`
- API:
  - Connects to MongoDB Atlas via `MONGO_URI`
  - Exposes REST endpoints for tasks
- Test flow (`tests\login.robot`):
  - Starts Appium session to `http://localhost:4723`
  - Launches `apps\markx.apk`
  - Waits for “Endereço IP da Api”
  - Inputs IP, signs in, verifies “Minhas tarefas”
  - Closes the application

---

## 3. Development Guidelines

### Code Style and Formatting Standards
- API
  - ES6 module syntax (`import`/`export`)
  - Keep controllers side-effect free; return via `res.status(...).json(...)` or `.end()`
  - Validate all inputs via Joi schemas; prefer `express-joi-validation`
  - Use standard HTTP status codes aligned with resource state changes
- Robot tests
  - Use clear test names (`Should Log In Successfully`)
  - Prefer readable locators (`xpath=//*[@resource-id="..."]`)
  - Externalize hardcoded values where possible (e.g., IP via variables)

### Testing Methodology and Coverage Requirements
- Current
  - E2E UI test: `tests\login.robot` validates login and API connectivity
- Recommended (to expand coverage)
  - API unit tests (controllers and validation)
  - API integration tests (routes, DB side-effects, status codes)
  - Test data strategy (seed/cleanup) for deterministic outcomes
  - CI artifact publishing: Robot `log.html`, `report.html`, `output.xml`
  - Minimum coverage targets:
    - Controllers: 80% branch coverage for state transitions (`done`/`todo`/`remove`)
    - Validation: 100% for schema constraints (length, required, types)
    - List filtering logic (query regex)

### Build and Deployment Processes
- API (development):
  - Prepare `.env` in `apps\api\`:
    ```
    MONGO_URI=mongodb+srv://<user>:<pass>@<cluster>/<db>?appName=markx
    PORT=3333
    ```
  - Start in dev mode (hot reload):
    ```bash
    npm run dev
    ```
  - Start in normal mode:
    ```bash
    npm run start
    ```
  - Notes:
    - The compiled `build\app.js` uses a constant port `3333` despite `PORT` in `.env`.
    - Ensure MongoDB Atlas IP allowlist permits your machine.

- Appium server:
  - From repository root:
    ```bash
    npx appium
    ```

- Running Robot tests:
  - Ensure emulator is running (`emulator-5554`) and Appium server is up.
  - Run the Robot suite from repo root (example, via Robot Framework tooling):
    ```bash
    robot tests\login.robot
    ```
  - Reports will be saved under `logs\` or `results\` depending on invocation.

---

## 4. Collaboration Reference

### Key Terminology and Domain Concepts
- Task: A to-do item with a textual description and completion state
- Done/Todo: Binary state of a task (`is_done=true|false`)
- ObjectId: MongoDB 24-character hex identifier
- Appium: Automation framework for mobile app testing
- UIAutomator2: Android automation driver used by Appium
- Atlas: MongoDB cloud service used by the API

### Common Patterns
- Request validation:
  - `POST /tasks` requires body `{ text: string, is_done?: boolean }`
  - Param routes validate `task_id` as 24-char alphanumeric
- REST status codes:
  - `201` on create, `409` on duplicate, `400` on validation errors
  - `204` for successful state changes and deletes
  - `404` when target task not found
- Filtering:
  - `GET /tasks?text=<substring>` filters tasks case-insensitively via regex

### Anti-Patterns in the Codebase
- Minified/obfuscated sources:
  - Only compiled files in `apps\api\build\`; original sources are absent
- Port handling:
  - `PORT` in `.env` is ignored; `build\app.js` uses a hardcoded `3333`
- CORS configuration:
  - Uses `origins` rather than standard `origin` option in `cors`; may not behave as intended
- Mixed package managers:
  - Root uses NPM (`package-lock.json`), API uses Yarn (`yarn.lock`)
- Sorting on non-existent field:
  - `list` sorts by `-date`, but the schema has no timestamps enabled

### Known Issues and Technical Debt
- Missing source files for API:
  - Hard to audit or refactor due to minimized code; consider committing original ES source
- Outdated tooling:
  - Babel 6 (`babel-cli`, `es2015` preset) is deprecated; consider upgrading to Babel 7 or native Node with ESM
- Environment variable use:
  - Respect `PORT` from `.env` to improve deploy flexibility
- CORS correctness:
  - Replace `origins` with `origin: '*'` and review allowed methods/headers
- API test coverage:
  - No unit/integration tests shipped; add tests to secure controller logic
- Test configuration:
  - Hardcoded IP in `login.robot`; externalize to variables or environment
- Database timestamps:
  - Enable `timestamps: true` if chronological sorting is required

---

## 5. API Reference

### Base URL
- `http://<API_IP>:3333`

### Health
- `GET /`
  - 200: `{ "info": "Ok" }`

### Tasks
- `POST /tasks`
  - Body:
    ```json
    {
      "text": "Buy milk",
      "is_done": false
    }
    ```
  - Responses:
    - 201: Created object (JSON)
    - 409: `{ "message": "Duplicated task!" }`
    - 400: Joi validation error
    - 500: Unexpected error

- `GET /tasks?text=<substring>`
  - Responses:
    - 200: `[{ "_id": "...", "text": "...", "is_done": false }]`

- `DELETE /tasks/:task_id`
  - Param constraints: `task_id` is 24-char alphanumeric
  - Responses:
    - 204: No content
    - 404: Not found

- `PUT /tasks/:task_id/done`
  - Responses:
    - 204: No content
    - 404: Not found
    - 400: Validation error

- `PUT /tasks/:task_id/todo`
  - Responses mirror `done`, setting `is_done` to `false`.

---

## 6. Robot Test Reference

### Base Resource
```robotframework
*** Settings ***
Documentation     This is a base resource file for common keywords and settings.
Library           AppiumLibrary
```

### Login Test Suite
```robotframework
*** Settings ***
Documentation     This is a test suite for login functionality.
Resource          ../resources/base.resource

*** Test Cases ***
Should Log In Successfully

    Open Application    http://localhost:4723
    ...    automationName=uiautomator2
    ...    platformName=Android
    ...    deviceName=Emulator
    ...    udid=emulator-5554
    ...    autoGrantPermissions=true
    ...    app=${EXECDIR}/apps/markx.apk

    Wait Until Page Contains    Endereço IP da Api   10

    Input Text       xpath=//*[@resource-id="apiIp"]        192.168.8.6
    Click Element    xpath=//*[@resource-id="signInButton"]
    Wait Until Page Contains    Minhas tarefas    5

    Close Application
```

### Notes
- Ensure Appium server is running on `http://localhost:4723`.
- Ensure Android emulator with `udid=emulator-5554` is active.
- Consider parameterizing the API IP to avoid hardcoding.

---

## 7. Operational Tips

- Start API (dev, hot reload) from `apps\api`:
  ```bash
  npm run dev
  ```
- Start Appium (root):
  ```bash
  npx appium
  ```
- Run Robot suite:
  ```bash
  robot tests\login.robot
  ```
- Access API logs:
  - Console prints `Api do markX online em: http://<local_ip>:3333 🤘`

---

## 8. Roadmap (Recommended)

- Commit original (unminified) API sources to `apps\api\src\`
- Upgrade Babel/tooling or migrate to Node native ESM
- Fix CORS options to standard `origin`, `methods`, `allowedHeaders`
- Respect `PORT` from `.env` and support `process.env.PORT || 3333`
- Add API unit/integration tests (Jest/Supertest)
- Enable `timestamps: true` and update sorting to `-createdAt`
- Parameterize Android app’s API IP in tests via Robot variables
- Align on a single package manager (NPM or Yarn) per project