from fastapi import APIRouter

router = APIRouter()


@router.get("/")
async def list_diagnoses():
    return {"diagnoses": [], "message": "Phase 0 - Endpoint ready"}


@router.get("/{diagnosis_id}")
async def get_diagnosis(diagnosis_id: str):
    return {"diagnosis_id": diagnosis_id, "message": "Phase 0 - Endpoint ready"}


@router.post("/")
async def create_diagnosis():
    return {"message": "Phase 0 - Endpoint ready"}
