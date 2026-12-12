from fastapi import APIRouter , File, UploadFile
from app.services.pdf_service import extract_text_from_pdf
from app.rag.chunking import chunk_pages
from pydantic import BaseModel
from app.rag.similarity import search_similar_chunks
from app.rag.prompt import create_prompt
from app.rag.llm import generate_answer
from uuid import uuid4

from app.rag.dense_embedding import generate_embeddings
from app.rag.dense_vector_store import store_chunks
from app.rag.dense_embedding import generate_query_embedding
from app.rag.dense_vector_store import search_chunks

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

    # Generate dense embeddings for PDF chunks
    embeddings = generate_embeddings(texts)

    # Store chunks and their embeddings in dense ChromaDB collection
    stored_count = store_chunks(chunks, embeddings, document_id)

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

    # Step 1: Generate embedding for user question
    query_embedding = generate_query_embedding(question)

    # Step 2: Search relevant chunks in ChromaDB
    search_results = search_chunks(
        query_embedding,
        request.document_id,
        top_k=3
    )

    # Step 3: Extract ChromaDB results
    documents = search_results.get("documents", [[]])[0]
    metadatas = search_results.get("metadatas", [[]])[0]
    distances = search_results.get("distances", [[]])[0]

    # Step 4: Convert ChromaDB response into API response format
    retrieved_chunks = []

    for document, metadata, distance in zip(
        documents, metadatas, distances
    ):
        retrieved_chunks.append({
            "text": document,
            "page_number": metadata["page_number"],
            "chunk_index": metadata["chunk_index"],
            "similarity_score": 1 - distance
        })

    # Step 5: Generate answer using retrieved chunks
    if not retrieved_chunks:
        answer = "The document does not contain relevant information to answer this question."
    else:
        prompt = create_prompt(question, retrieved_chunks)
        answer = generate_answer(prompt)

    return {
        "question": question,
        "retrieved_chunks": retrieved_chunks,
        "answer": answer
    }
