from fastapi import APIRouter , File, UploadFile
from app.services.pdf_service import extract_text_from_pdf
from app.rag.chunking import chunk_pages
from app.rag.embedding import generate_embeddings
from app.rag.vector_store import store_chunks
from pydantic import BaseModel
from app.rag.similarity import search_similar_chunks
from app.rag.prompt import create_prompt
from app.rag.llm import generate_answer

router = APIRouter(prefix="/documents", tags=["Document"])
class QuestionRequest(BaseModel):
    question: str

@router.post("/upload")

async def upload_document(file: UploadFile = File(...)):
    content = await file.read()

    extracted_pages = extract_text_from_pdf(content)

  
    # Split extracted PDF text into chunks
    chunks = chunk_pages(extracted_pages)
    texts = [chunk["text"] for chunk in chunks]

    embeddings = generate_embeddings(texts)
    stored_count = store_chunks(chunks, embeddings)
    return {
        "filename": file.filename,
        "total_pages": len(extracted_pages),
        "extracted_pages": extracted_pages,
        "total_chunks": len(chunks),
        "chunks": chunks,
        "message": "PDF uploaded, text extracted and chunked successfully"
    }
@router.post("/ask")
async def ask_question(request: QuestionRequest):

    question = request.question

    results = search_similar_chunks(question, top_k=2)

    if not results:
        answer = "The document does not contain relevant information to answer this question."
    else:
        prompt = create_prompt(question, results)
        answer = generate_answer(prompt)

    return {
        "question": question,
        "retrieved_chunks": results,
        "answer": answer
    }