# Projects

Welcome to my GitHub repository—a growing portfolio of software engineering, machine learning, and computer science projects from my undergraduate B.S. in Computer Science (WGU) and my ongoing Master of Computer Science (MCS) program at Texas A&M University.

## Table of Contents

- [Project Overview](#project-overview)
- [Graduate Projects](#graduate-projects)
- [Undergraduate Projects](#undergraduate-projects)
- [Technologies Represented](#technologies-represented)

## Project Overview

| Project | Program / Course | Tech Stack | Description |
| :--- | :--- | :--- | :--- |
| [PetConnect](./Team-Pink-PetConnect-main) | MCS — CSCE 606 (Software Engineering) | Ruby on Rails 8, Hotwire, Argon2/BCrypt, SQLite/PostgreSQL, RSpec, Cucumber, Heroku | Full-stack web platform connecting animal shelters and adopters; I owned authentication, login portals, and user registration. |
| [doit — Task Tracker CLI](./Task%20Tracker%20Terminal%20Application) | MCS — CSCE 606 (Software Engineering) | Ruby, CSV, Colorize, RSpec | Interactive terminal task manager with CRUD operations, persistent CSV storage, color-coded statuses, input validation, and RSpec tests. |
| [Music Genre Recommendation System](./Capstone) | B.S. CS — C964 Capstone | Python, Scikit-Learn, Pandas, NumPy, Matplotlib, Jupyter | Decision-tree machine learning model that predicts and recommends music genres based on user demographics. |
| [Introduction to AI](./Introduction_To_AI) | B.S. CS — C951 Intro to AI | AIML (Pandorabots), CoppeliaSim | Three AI projects: an AIML CS career-guidance chatbot, a simulated autonomous disaster-recovery robot, and an ML support-chatbot proposal. |
| [WGUPS Package Routing Program](./WGUPS_Routing_Program_Python) | B.S. CS — C950 DSA II | Python | Custom chaining hash table and greedy nearest-neighbor delivery routing engine with an interactive timestamp status lookup CLI. |
| [Appointment & Customer Scheduler](./Appointment_Scheduler_Java) | B.S. CS — C195 Software II | Java, JavaFX, MySQL, JDBC | Desktop MVC scheduling application with DAO persistence, English/French localization, time-zone/overlap validation, alerts, and reporting. |

---

## Graduate Projects

*Master of Computer Science (MCS) — Texas A&M University*

### [PetConnect](./Team-Pink-PetConnect-main)

A collaborative web-based pet adoption management platform built with **Ruby on Rails 8** (Team Pink, CSCE 606 Project 2) and deployed to Heroku.

- **My Contributions (Authentication, Login & Registration):**
  - Designed and implemented the authentication and session lifecycle (`SessionsController`), including dedicated login portals (Admin, Shelter Staff, Adoptee), credential verification, secure session reset/cookie management, and role-based post-login routing.
  - Built public adopter registration (`UsersController`) with strict parameter filtering to prevent unauthorized role or shelter privilege escalation.
  - Implemented the `User` model with **Argon2** password hashing (with **BCrypt** fallback), email normalization, role-based access helpers (`adopter`, `shelter_staff`, `shelter_admin`, `admin`), and password-reset token support, along with application routing and admin/shelter user-management controls (`routes.rb`).
- **Platform Features:** Pet listing management, adopter favorites, adoption application workflows, and automated status email notifications.
- **Engineering Practices:** TDD/BDD with RSpec and Cucumber/Capybara (>80% coverage via SimpleCov), static analysis and security scanning (RuboCop, ERB Lint, RubyCritic, Brakeman, Bundler Audit), Git pre-commit hooks, and GitHub Actions CI/CD.

### [Task Tracker Terminal Application (`doit`)](./Task%20Tracker%20Terminal%20Application)

A command-line task management application built in **Ruby** (CSCE 606 Project 1).

- **Features:** Create, view, update, and delete tasks with automatic CSV persistence (`tasks.csv`), color-coded statuses (`Open`, `Pending`, `Complete`), and dedicated input validation.
- **Includes:** Full RSpec unit test suite (`spec/`), agile planning/retrospective docs and UML diagram (`docs/`), and a demo presentation video (`Videos/`).

---

## Undergraduate Projects

*B.S. in Computer Science — Western Governors University (WGU)*

### [Computer Science Capstone — Music Recommendation System](./Capstone)

A standalone machine learning data product built with **Python**, **Scikit-Learn**, **Pandas**, **NumPy**, and **Matplotlib** in Jupyter Notebook.

- Uses a Decision Tree classifier to recommend music genres from user age and gender profiles and visually explains model decisions.
- Includes the notebook archive (`MusicRecommendation.zip`), topic approval form, and capstone technical report.

### [Introduction to Artificial Intelligence](./Introduction_To_AI)

A three-part AI coursework portfolio:

- **Task 1 — Career Guidance Chatbot:** AIML-based chatbot (`jsan9797/`) that guides CS students toward five career tracks via interactive Q&A.
- **Task 2 — Disaster Recovery Robot Simulation:** CoppeliaSim robot (`bubbleRob_JacobSanchezC951.ttt`) equipped with obstacle-avoidance and long-range person-detection sensors for hazardous indoor navigation.
- **Task 3 — ML Project Proposal:** Technical proposal for an internal conversational AI chatbot designed to reduce customer support queue times.

### [WGUPS Package Delivery Routing Program](./WGUPS_Routing_Program_Python)

A **Python** routing and logistics simulation that delivers 40 packages across 3 trucks while meeting delivery deadlines and constraints.

- Implements a custom **chaining hash table** (`ChainingHashtable`) from scratch alongside a **greedy nearest-neighbor** routing algorithm.
- Provides an interactive CLI to check the real-time status of any single package or all packages at any timestamp (`HH:MM:SS`) and review total truck mileage.

### [Appointment & Customer Record Scheduler](./Appointment_Scheduler_Java)

A **Java / JavaFX** desktop application backed by **MySQL (JDBC)** following an MVC + DAO architecture.

- **Features:** Full CRUD for customers and appointments, automatic English/French localization, local time-zone conversion, business-hours and schedule-overlap validation, 15-minute upcoming appointment alerts, login activity auditing, and custom reports.
- Includes full source code (`src/`), FXML views, and generated JavaDoc (`javadoc/`).

---

## Technologies Represented

- **Languages:** Ruby, Python, Java, SQL, AIML
- **Frameworks & Libraries:** Ruby on Rails, Hotwire (Turbo/Stimulus), JavaFX, Scikit-Learn, Pandas, NumPy, Matplotlib
- **Auth & Security:** Argon2, BCrypt, Brakeman, Bundler Audit
- **Databases & Storage:** PostgreSQL, MySQL, SQLite, CSV
- **Testing & DevOps:** RSpec, Cucumber, Capybara, SimpleCov, RuboCop, Docker, GitHub Actions, Heroku

---

Best,  
**Jacob Sanchez**
