
from app.rag.embedding import generate_query_embedding
from app.rag.vector_store import search_chunks
import re


def search_similar_chunks(query, document_id, top_k=3):

    stop_words = {
        "how", "is", "the", "in", "on", "of",
        "what", "are", "a", "an", "and", "to"
    }

    query_terms = set(re.findall(r"\b[a-zA-Z]+\b", query.lower()))
    query_terms = query_terms - stop_words
    # Convert user query into TF-IDF vector
    query_embedding = generate_query_embedding(query)

    # Search ChromaDB for similar chunks
    results = search_chunks(query_embedding, document_id, top_k)

    retrieved_chunks = []

    # Handle cases where no chunks are found
    if not results["documents"] or not results["documents"][0]:
        return []

    for i in range(len(results["documents"][0])):
        # Convert cosine distance into similarity score
        similarity_score = 1 - results["distances"][0][i]
        cosine_similarity = 1 - results["distances"][0][i]

        chunk_text = results["documents"][0][i].lower()

        chunk_terms = set(
            re.findall(r"\b[a-zA-Z]+\b", chunk_text)
        )

        keyword_match = (
            len(query_terms.intersection(chunk_terms)) / len(query_terms)
            if query_terms else 0
        )

        # Combine semantic-vector similarity and keyword matching
        similarity_score = (
            0.7 * cosine_similarity +
            0.3 * keyword_match
        )

        if similarity_score < 0.25:
            continue

        retrieved_chunks.append({
            "text": results["documents"][0][i],
            "page_number": results["metadatas"][0][i]["page_number"],
            "chunk_index": results["metadatas"][0][i]["chunk_index"],
            "similarity_score": similarity_score
        })

    # Sort chunks by combined relevance score (highest first)
    retrieved_chunks.sort(
        key=lambda chunk: chunk["similarity_score"],
        reverse=True
    )

    return retrieved_chunks