# AskMyDoc

A local AI-powered document assistant built using **Retrieval-Augmented Generation (RAG)**. Upload a PDF and ask questions about its content through an iOS application.

AskMyDoc combines a FastAPI backend with a SwiftUI iOS application to demonstrate how RAG works from document ingestion to question answering.

## Features

- **PDF Upload:** Upload PDF documents from the iOS application.
- **Text Extraction:** Extract text using PyMuPDF, with Tesseract OCR as a fallback for scanned pages.
- **Document Chunking:** Split extracted text into smaller chunks using LangChain's RecursiveCharacterTextSplitter.
- **TF-IDF Embeddings:** Generate text vectors using Scikit-learn's TF-IDF vectorizer.
- **Vector Storage:** Store document chunks and their embeddings in persistent ChromaDB storage.
- **Document-Based Retrieval:** Retrieve relevant chunks using cosine similarity and keyword matching.
- **Local LLM:** Generate answers using Qwen 2.5 3B through Ollama.
- **iOS Application:** A SwiftUI application structured using The Composable Architecture (TCA).
- **Conversational Interaction:** Ask follow-up questions within the current app session.

## Demo

### 1. iOS Application Walkthrough

Demonstrates PDF upload, document-based question answering, and conversational interaction through the SwiftUI application.

https://github.com/user-attachments/assets/a28bb98e-799a-44cb-9580-87c01053aaf8


### 2. Backend and RAG Workflow

Demonstrates FastAPI startup, backend execution, and API documentation.

https://github.com/user-attachments/assets/93ff69cd-2033-4e26-a155-d8737daeb082


## Architecture Overview

AskMyDoc consists of two main components:

1. **iOS Application:** Provides the user interface for uploading documents and asking questions.
2. **FastAPI Backend:** Handles PDF processing, text chunking, embedding generation, vector storage, retrieval, and answer generation.

### High-Level Architecture

```text
        iOS Application
       (SwiftUI + TCA)
              |
              | HTTP Requests
              v
        FastAPI Backend
              |
       +------+------+
       |             |
   PDF Upload    Ask Question
       |             |
       v             v
 Text Extraction  Query Embedding
       |             |
       v             v
 Text Chunking   ChromaDB Retrieval
       |             |
       v             v
 Dense Embeddings  Similarity Search
       |             |
       v             v
 ChromaDB Storage Retrieved Context
                     |
                     v
                Prompt Creation
                     |
                     v
               Ollama (Qwen 2.5)
                     |
                     v
                Generated Answer
                     |
                     v
                iOS Application

```

## RAG Workflow

### 1. Document Ingestion

When a user uploads a PDF:

1. FastAPI receives the PDF file.
2. PyMuPDF extracts text page by page.
3. If a page contains no embedded text, the page is rendered as an image and Tesseract OCR attempts text extraction.
4. Extracted text is divided into smaller chunks using RecursiveCharacterTextSplitter.
5. Each chunk retains its page number and chunk index.
6. Sentence Transformers generates dense embeddings for the document chunks.
7. Chunks, embeddings, and metadata are stored in ChromaDB.

### 2. Question Answering

When a user asks a question:

1. The user question is converted into a dense embedding using the same Sentence Transformers model.
2. ChromaDB performs vector similarity search to retrieve relevant chunks from the selected document.
3. Relevant chunks are selected based on their similarity scores.
4. The retrieved context and user question are combined into a prompt.
5. Ollama runs the Qwen 2.5 3B model locally to generate a context-based answer.
6. The answer is returned to the iOS application.

The dense embedding approach enables semantic retrieval, allowing the system to find conceptually related content even when the question uses different wording from the original document.

## Technology Stack

| Component | Technology |
|---|---|
| iOS UI | SwiftUI |
| iOS Architecture | The Composable Architecture (TCA) |
| Networking | URLSession, async/await |
| Backend | Python, FastAPI |
| PDF Processing | PyMuPDF |
| OCR | Tesseract, Pytesseract, Pillow |
| Text Chunking | LangChain Text Splitters |
| Embeddings | Scikit-learn TF-IDF |
| Vector Database | ChromaDB |
| Similarity | Cosine Similarity, Keyword Matching |
| Local LLM Runtime | Ollama |
| Language Model | Qwen 2.5 3B |

## Project Structure

```text
AskMyDoc/
│
├── backend/
│   ├── app/
│   │   ├── api/
│   │   │   └── documents.py
│   │   │
│   │   ├── rag/
│   │   │   ├── chunking.py
│   │   │   ├── embedding.py
│   │   │   ├── llm.py
│   │   │   ├── prompt.py
│   │   │   ├── similarity.py
│   │   │   └── vector_store.py
│   │   │
│   │   ├── services/
│   │   │   └── pdf_service.py
│   │   │
│   │   └── main.py
│   │
│   └── requirements.txt
│
├── iOS/
│   └── AskMyDoc/
│       └── AskMyDoc.xcodeproj
│
├── .gitignore
└── README.md
```

## Prerequisites

Install the following tools before running the project:

| Tool | Purpose |
|---|---|
| Python 3.12+ | Run the backend |
| pip | Install Python dependencies |
| Git | Clone the repository |
| Xcode | Build and run the iOS application |
| Ollama | Run the local language model |
| Tesseract OCR | Extract text from scanned PDF pages |

**Note:** An internet connection is required initially to download dependencies and the Ollama model. Once downloaded, model inference can run locally.

## Backend Setup

### 1. Clone the Repository

```bash
git clone https://github.com/ArpanaRani/AskMyDoc.git
cd AskMyDoc
```

### 2. Create a Python Virtual Environment

```bash
cd backend

python3 -m venv .venv
source .venv/bin/activate

python -m pip install --upgrade pip
```

### 3. Install Python Dependencies

```bash
pip install -r requirements.txt
```

### 4. Install Tesseract OCR

Pytesseract is a Python wrapper and requires the Tesseract OCR engine separately.

On macOS:

```bash
brew install tesseract
```

Verify the installation:

```bash
tesseract --version
```

### 5. Install Ollama and Download the Model

Download Ollama from:

https://ollama.com/download

Pull the model:

```bash
ollama pull qwen2.5:3b
```

Make sure the Ollama application or service is running before asking questions.

### 6. Start the FastAPI Backend

From the `backend` directory, with the virtual environment activated:

```bash
python -m uvicorn app.main:app --reload --port 8001
```

The backend will be available at:

- API Root: http://127.0.0.1:8001/
- Health Check: http://127.0.0.1:8001/runningStatus
- Swagger API Documentation: http://127.0.0.1:8001/docs

Keep the backend running while using the iOS application.

### Runtime Data

The backend creates the following local data:

- `data/tfidf_vectorizer.pkl` – Persisted TF-IDF vectorizer.
- `data/chroma_db/` – Persistent ChromaDB storage.

These files are generated locally and do not need to be committed to Git.

## iOS Application Setup

### 1. Open the Xcode Project

From the repository root:

```bash
open iOS/AskMyDoc/AskMyDoc.xcodeproj
```

### 2. Configure the Simulator

1. Open the `AskMyDoc` scheme.
2. Select an available iOS Simulator.
3. Ensure the FastAPI backend is running at `http://127.0.0.1:8001`.

### 3. Build and Run

Press **Cmd + R** in Xcode.

### 4. Use AskMyDoc

1. Launch the application.
2. Select and upload a PDF document.
3. Wait for document processing to complete.
4. Enter a question about the uploaded document.
5. View the generated answer.
6. Continue asking follow-up questions.

**Important:** The backend and Ollama must be running before asking questions.

The current API client uses `http://127.0.0.1:8001`, intended for the iOS Simulator running on the same Mac.

For a physical iPhone, the API base URL must use the Mac's local network IP address, and the backend must accept connections from the local network. Both devices should be connected to the same Wi-Fi network.

## API Reference

The backend exposes the following endpoints:

| Method | Endpoint | Description |
|---|---|---|
| GET | `/` | API root |
| GET | `/runningStatus` | Backend health check |
| POST | `/documents/upload` | Upload and process a PDF |
| POST | `/documents/ask` | Ask a question about an uploaded document |

### 1. Upload Document

**Endpoint:**

```http
POST /documents/upload
```

**Content Type:** `multipart/form-data`

**Form Field:** `file`

The endpoint extracts PDF text, creates chunks, generates TF-IDF embeddings, and stores the chunks in ChromaDB.

The response includes:

- `filename`
- `document_id`
- `total_pages`
- `extracted_pages`
- `total_chunks`
- `chunks`
- `message`

The returned `document_id` is required for subsequent questions.

### 2. Ask a Question

**Endpoint:**

```http
POST /documents/ask
```

**Request Body:**

```json
{
  "question": "What is the main topic of this document?",
  "document_id": "your-document-id"
}
```

**Response Fields:**

- `question`
- `retrieved_chunks`
- `answer`

The `document_id` ensures retrieval is restricted to the selected document.

## Troubleshooting

| Problem | Possible Solution |
|---|---|
| Backend connection failed | Ensure FastAPI is running on port 8001. |
| Ollama connection error | Make sure the Ollama application or service is running. |
| Model not found | Run `ollama pull qwen2.5:3b`. |
| Tesseract not found | Install the Tesseract OCR engine and verify it is available in PATH. |
| Python module not found | Activate the backend virtual environment and install `requirements.txt`. |
| No relevant answer | Check that the PDF contains readable text and that the question relates to its content. |
| iOS cannot connect | Verify the API base URL and ensure the backend is running. For a physical iPhone, use the Mac's local IP address. |

## Current Limitations

- TF-IDF is a lexical vectorization approach and does not capture contextual meaning like transformer-based embeddings.
- The TF-IDF vocabulary and IDF weights are learned from the first uploaded document and reused for subsequent documents.
- OCR currently uses English (`eng`) only.
- Conversational messages are maintained in memory during the current app session and are not persisted across app launches.
- The application depends on a locally running Ollama service and the Qwen 2.5 3B model.
- Authentication and user management are not implemented.

## Features

- **PDF Upload:** Upload PDF documents from the iOS application.
- **Text Extraction:** Extract text using PyMuPDF, with Tesseract OCR as a fallback for scanned pages.
- **Document Chunking:** Split extracted text into smaller chunks using LangChain's RecursiveCharacterTextSplitter.
- **Dense Embeddings:** Generate semantic vector representations using Sentence Transformers (`all-MiniLM-L6-v2`).
- **Vector Storage:** Store document chunks, embeddings, and metadata in persistent ChromaDB storage.
- **Semantic Search:** Retrieve relevant document chunks based on the semantic similarity between user questions and document content.
- **Document-Specific Retrieval:** Restrict retrieval to the document selected by the user.
- **Local LLM:** Generate context-based answers using Qwen 2.5 3B through Ollama.
- **iOS Application:** A SwiftUI application structured using The Composable Architecture (TCA).
- **Conversational Interaction:** Ask follow-up questions within the current app session.

## Purpose of This Project

AskMyDoc is a learning and demonstration project designed to understand the practical implementation of Retrieval-Augmented Generation (RAG), including document processing, chunking, vectorization, retrieval, prompt construction, and local LLM integration.

It also demonstrates how an iOS application can communicate with a Python-based AI backend using a structured architecture.

https://github.com/user-attachments/assets/2f97364b-e935-4068-8be1-928f173742a0



https://github.com/user-attachments/assets/95432287-954c-4fc4-a5d1-d1343875baec

