from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field
from typing import Literal

from database import connect, save_sessions
from focus_economy import(
    get_balance,
    redeem_coins,
    redeem_skills
)

app = FastAPI(title = 'Focus Studio FastAPI')

class SessionRequest(BaseModel):
    duration_seconds: int = Field(gt=0)

class RedemptionRequest(BaseModel):
    kind: Literal['coin', 'skill']
    quantity: int = Field(gt=0)


@app.get('/')
def home():
    return {'message': 'Focus Studio API is running'}


@app.get('/users/{user_id}/balance')
def user_balance(user_id):
    balance = get_balance(user_id)

    if balance is None:
        raise HTTPException(
            status_code = 404,
            detail = 'User Not Found'
        )

    return {
        "total_minutes": float(balance['total_minutes']),
        'available_seconds': int(balance['available_seconds']),
        'money': float(balance['money']),
        'skill_points': int(balance['skill_points'])
    }


@app.post('/users/{user_id}/sessions')
def log_session(user_id: int, session: SessionRequest):
    try:
        save_sessions(user_id, session.duration_seconds)
        return{
            'message': 'Session Saved',
            'duration_seconds': session.duration_seconds
        }
    except ValueError as error:
        raise HTTPException(
            status_code = 400,
            detail = str(error)
        )


@app.post('/users/{user_id}/redeem')
def redeem(user_id: int, request: RedemptionRequest):
    try:
        if request.kind == 'coin':
            redeem_coins(user_id, request.quantity)
        elif request.kind == 'skill':
            redeem_skills(user_id, request.quantity)
        return{
            'message': 'Redemption Succesful',
            'kind': request.kind,
            'quantity': request.quantity
        }

    except ValueError as error:
        raise HTTPException(
            status_code = 400,
            detail = str(error)
        )