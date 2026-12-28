from fastapi import FastAPI

app = FastAPI()
GREETING = "hello"


@app.get("/")
def root():
    return {"message": GREETING}


@app.get("/add/{num1}/{num2}")
def add(num1: int, num2: int):
    return {"total": num1 + num2}
