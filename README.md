# 🚀 Bûche Solaire (Solar Logbook)

> **iOS Space Mission Simulator & Astronomical Data Explorer**
>
> *Developed by Isaias Xander*

A native iOS application developed in **Swift** that simulates space missions using real-time astronomical data. It connects to external REST APIs to fetch planetary data and uses a custom local database engine for mission tracking.

---

### 📱 Architecture & Tech Stack
* **Language:** Swift 5 (Native iOS)
* **IDE:** Xcode
* **Networking:** `URLSession` with Async/Await & Bearer Token Authentication
* **Persistence:** Custom **SQLite C-API Wrapper** (No external ORMs used for maximum control)
* **Cloud Integration:** Firebase (Analytics & Auth)
* **External Data:** Consumes the [Le Système Solaire API](https://api.le-systeme-solaire.net/)

### ✨ Key Features
* **Advanced Networking:** Implements a service layer (`ServicioSistemaSolar.swift`) to fetch, filter, and sort celestial bodies based on density and gravity.
* **Offline Capability:** A robust `GestorSQLite` class manages local mission logs, allowing the app to function without internet access using raw SQL queries.
* **Secure Coding:** API Keys and sensitive configuration are isolated from the main logic flow.
* **Smart Algorithms:** Calculates "Survival Probability" for missions based on the physical properties of the target planet.

### 📂 Project Structure
* `Services/`: Networking and Database logic (Separation of Concerns).
* `Models/`: Data structures for JSON parsing and local entities.
* `ViewModels/`: Logic connecting the UI with data layers.

---
*Built with passion for Space & Code.* 🪐
