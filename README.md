# Task Management App (Track A - Full Stack)

## Tech Stack
Frontend: Flutter (Dart)  
Backend: FastAPI (Python)  
Database: SQLite  
State Management: Provider  

---

## Features Implemented

✅ CRUD (Create, Read, Update, Delete)  
✅ Task Blocking Logic  
✅ Search by Title  
✅ Filter by Status  
✅ Draft Persistence (form auto-save)  
✅ Loading State with 2s delay (non-blocking UI)  

---

## Special Logic

### Blocked Tasks
If a task is dependent on another task:
- It appears greyed out
- Cannot be edited until parent task is "Done"

---

## Stretch Goal

Debounced Search (300ms delay) is planned but not implemented in this submission.

---

## Setup Instructions

### Backend
```bash
cd backend
pip install -r requirements.txt
uvicorn main:app --reload
```

### Frontend
```bash
cd frontend
flutter pub get
flutter run
```

## AI Usage Report

Used AI tools like ChatGPT and GitHub Copilot for:
- Generating boilerplate CRUD APIs
- Structuring Flutter UI components
- Debugging API integration issues

Issue Faced:
- AI suggested incorrect API base URL for emulator.

Fix:
- Used `http://10.0.2.2:8000`

## Track Chosen

Track A - Full Stack Builder

---

# Task 11 - 1-Min Demo Video Script

## Say this flow

Intro (5 sec):
"Hi, I built a Task Management App using Flutter and FastAPI."

Show CRUD (20 sec):
- Create task
- Edit task
- Delete task

Show Features (20 sec):
- Search working
- Filter working
- Blocked task behavior

Show UX (10 sec):
- Click Save -> loading spinner
- No double click

Ending (10 sec):
"I focused on clean architecture, async handling, and smooth UX."

---

# Task 12 - GitHub (Critical)

## Expected Repo Structure

```text
task-manager-app/
├── backend/
├── frontend/
└── README.md
```

## Commit Strategy

Do not push everything in one commit. Use 5-8 clean commits.

Example commit sequence:
1. Initial backend setup
2. Add CRUD APIs
3. Flutter UI basic layout
4. Integrate API with frontend
5. Add search and filter
6. Implement draft feature
7. Add blocked-task logic and UX polish
