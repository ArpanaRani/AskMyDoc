from fastapi import APIRouter , File, UploadFile
from app.services.pdf_service import extract_text_from_pdf
from app.rag.chunking import chunk_pages
from app.rag.embedding import generate_embeddings
from app.rag.vector_store import store_chunks
from pydantic import BaseModel
from app.rag.similarity import search_similar_chunks
from app.rag.prompt import create_prompt
from app.rag.llm import generate_answer
from uuid import uuid4

router = APIRouter(prefix="/documents", tags=["Document"])
class QuestionRequest(BaseModel):
    question: str
    document_id: str

@router.post("/upload")

async def upload_document(file: UploadFile = File(...)):
    content = await file.read()
    document_id = str(uuid4())
    extracted_pages = extract_text_from_pdf(content)

  
    # Split extracted PDF text into chunks
    chunks = chunk_pages(extracted_pages)
    texts = [chunk["text"] for chunk in chunks]

    if not texts or not any(text.strip() for text in texts):
        raise ValueError("No readable text found in the uploaded PDF.")
    embeddings = generate_embeddings(texts)
    stored_count = store_chunks(chunks, embeddings,document_id)
    return {
        "filename": file.filename,
        "document_id": document_id,
        "total_pages": len(extracted_pages),
        "extracted_pages": extracted_pages,
        "total_chunks": len(chunks),
        "chunks": chunks,
        "message": "PDF uploaded, text extracted and chunked successfully"
    }
@router.post("/ask")
async def ask_question(request: QuestionRequest):

    question = request.question

    results = search_similar_chunks(question, request.document_id, top_k=3)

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