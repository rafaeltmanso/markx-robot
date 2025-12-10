# 🤖 MarkX Robot

![Robot Framework](https://img.shields.io/badge/robot%20framework-00C0B5?style=for-the-badge&logo=robot-framework&logoColor=white)
![Appium](https://img.shields.io/badge/Appium-41BDF5?style=for-the-badge&logo=appium&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-43853D?style=for-the-badge&logo=node.js&logoColor=white)
![Express.js](https://img.shields.io/badge/express.js-%23404d59.svg?style=for-the-badge&logo=express&logoColor=%2361DAFB)
![MongoDB](https://img.shields.io/badge/MongoDB-4EA94B?style=for-the-badge&logo=mongodb&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)

## 📖 About the Project

**MarkX Robot** is a comprehensive test automation project designed to validate the functionality of the **MarkX** mobile application (a task management app). This repository contains the complete end-to-end testing solution using **Robot Framework** and **Appium**, along with the backend API and the Android application under test.

The goal of this project is to demonstrate modern mobile automation practices, including backend integration, database validation, and robust UI interactions.

## 📂 Project Structure

Verified and analyzed structure:

- **`apps/api/`**: The backend REST API built with Node.js, Express, and MongoDB.
- **`apps/markx.apk`**: The Android application package (APK) used for testing.
- **`tests/`**: Contains the Robot Framework test suites (e.g., `login.robot`).
- **`resources/`**: Reusable keywords and configuration resources (e.g., `base.resource`).
- **`logs/`**: Directory where test execution reports and logs are stored.
- **`requirements.txt`**: Python dependencies for Robot Framework.
- **`package.json`**: Node.js dependencies for Appium and local tools.

## 🚀 Getting Started

### Prerequisites

Ensure you have the following installed on your system:
- **Node.js** (v14 or higher)
- **Python** (v3.8 or higher)
- **Java JDK** (v8 or higher for Android tools)
- **Android SDK** and **Android Studio** (for Emulator/ADB)
- **MongoDB Atlas** account (or local MongoDB)

### 🛠️ Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/rafaeltmanso/markx-robot.git
   cd markx-robot
   ```

2. **Install Root Dependencies (Appium):**
   ```bash
   npm install
   ```

3. **Install Robot Framework Dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

4. **Setup the Backend API:**
   Navigate to the API directory and install dependencies:
   ```bash
   cd apps/api
   npm install
   # or
   yarn install
   ```

5. **Configure Environment:**
   Create a `.env` file in `apps/api/` with your MongoDB connection string:
   ```env
   MONGO_URI=mongodb+srv://<user>:<pass>@<cluster>/<db>?appName=markx
   PORT=3333
   ```

## 🏃 Usage

### 1. Start the Backend API
The mobile app relies on this API. Start it before running tests.
```bash
cd apps/api
npm run dev
```
*The API will be available at `http://<your-ip>:3333`.*

### 2. Start Appium Server
Open a new terminal at the project root:
```bash
npx appium
```

### 3. Run Robot Tests
Ensure your Android Emulator is running (`emulator-5554`) or a device is connected.
```bash
robot -d ./logs tests/login.robot
```

## 👥 Credits & Authorship

### **Project Authorship**
Developed and maintained by [Rafael Manso](https://github.com/rafaeltmanso).

### **Development Credits**
Special thanks to [Fernando Papito](https://github.com/papitodev) for creating the original API and the MarkX Android Application.

## 📄 License

This project is licensed under the **ISC License**.
