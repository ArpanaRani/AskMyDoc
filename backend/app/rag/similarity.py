
from app.rag.embedding import generate_query_embedding
from app.rag.vector_store import search_chunks

from app.rag.embedding import (
    generate_embeddings,
    generate_query_embedding
)


def search_similar_chunks(query, top_k=2):

    # Convert user query into TF-IDF vector
    query_embedding = generate_query_embedding(query)

    # Search ChromaDB for similar chunks
    results = search_chunks(query_embedding, top_k)

    retrieved_chunks = []

    for i in range(len(results["documents"][0])):

        # Convert cosine distance into similarity score
        similarity_score = 1 - results["distances"][0][i]
        if similarity_score < 0.35:
            continue
        retrieved_chunks.append({
            "text": results["documents"][0][i],
            "page_number": results["metadatas"][0][i]["page_number"],
            "chunk_index": results["metadatas"][0][i]["chunk_index"],
            "similarity_score": similarity_score
        })

    return retrieved_chunks
