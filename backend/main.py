from typing import Optional

from fastapi import FastAPI, Depends
from sqlalchemy.orm import Session
from pydantic import BaseModel

from database import engine, Base, SessionLocal
import models


# Create database tables
Base.metadata.create_all(bind=engine)


app = FastAPI(
    title="Happy Productivity API",
    description="Backend API for Happy Productivity App",
    version="1.0.0"
)


# Task input structure
class TaskCreate(BaseModel):
    name: str
    priority: str = "Medium"
    duration: Optional[int] = None
    completed: bool = False


# Database connection
def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


# Home API
@app.get("/")
def home():
    return {"message": "Happy Productivity Backend is running!"}


# Health Check API
@app.get("/health")
def health_check():
    return {"status": "OK"}


# Create a new task
@app.post("/tasks")
def create_task(task: TaskCreate, db: Session = Depends(get_db)):

    new_task = models.Task(
        name=task.name,
        priority=task.priority,
        duration=task.duration,
        completed=task.completed
    )

    db.add(new_task)
    db.commit()
    db.refresh(new_task)

    return {
        "message": "Task created successfully!",
        "task": {
            "id": new_task.id,
            "name": new_task.name,
            "priority": new_task.priority,
            "duration": new_task.duration,
            "completed": new_task.completed
        }
    }


# Get all tasks
@app.get("/tasks")
def get_tasks(db: Session = Depends(get_db)):

    tasks = db.query(models.Task).all()

    return [
        {
            "id": task.id,
            "name": task.name,
            "priority": task.priority,
            "duration": task.duration,
            "completed": task.completed
        }
        for task in tasks
    ]