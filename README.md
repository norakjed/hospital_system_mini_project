# 🏥 Hospital Management System (Mini Project)

A simple **Hospital Management System** built with **Dart**, simulating a hospital’s daily operations.
The system includes three main roles — **Admin**, **Doctor**, and **Patient** — and supports user management, authentication, and appointment scheduling.

---

## 📘 Features

### 👤 Admin

* Add, view, and remove users
* Manage user records (Admins, Doctors, Patients)
* View system-wide appointments

### 🩺 Doctor

* View assigned appointments
* Schedule or cancel appointments with patients

### 🧑‍🤝‍🧑 Patient

* Book appointments with doctors
* View or cancel personal appointments

### 💾 Data Management

* Automatically saves and loads data in **JSON format** via `data_manager.dart`
* Preserves data between program runs

---

## 🧩 Project Structure

```
lib/
 ├── data/
 │   ├── data_manager.dart
 │   └── data.json
 ├── domain/
 │   ├── admin.dart
 │   ├── appointment.dart
 │   ├── doctor.dart
 │   ├── hospital_system.dart
 │   ├── patient.dart
 │   └── user.dart
 └── ui/
     ├── admin_ui.dart
     ├── doctor_ui.dart
     ├── patient_ui.dart
     └── menu_ui.dart
bin/
 └── main.dart
test/
 ├── test.dart
 └── test.json
```

---

## ⚙️ How to Run

1. Clone this repository:

   ```bash
   git clone https://github.com/norakjed/Hospital_System.git
   ```

2. Navigate into the project:

   ```bash
   cd Hospital_System
   ```

3. Run the main program:

   ```bash
   dart run
   ```

4. To execute unit tests:

   ```bash
   dart test
   ```

---

## 🧑‍💻 Sample Admin Account

You can add this manually to your `data.json` to log in immediately:

```json
{
  "users": [
    {
      "role": "admin",
      "id": "A001",
      "username": "admin",
      "password": "admin123",
      "phoneNumber": "0123456789"
    }
  ],
  "appointments": []
}
```

---

## 👥 Team Members

| Name                | Role                               |
| ------------------- | ---------------------------------- |
| **Norakjed Chhorn** | System Design & Data Management    |
| **Sonika Tang**     | Appointment & User Interface Logic |

---

## 🧠 Future Improvements

* Add role-based registration and password reset
* Implement data validation and input sanitization
* Expand appointment system (reschedule, reminders)
* Add encrypted JSON storage

---

## 📄 License

This project is for **educational purposes**, open to learning, modification, and improvement.

> 💡 *Developed as a 2-week mini project to explore OOP, file handling, and system design using Dart.*
