
from sklearn.metrics.pairwise import cosine_similarity

from app.rag.embedding import (
    generate_embeddings,
    generate_query_embedding
)


def search_similar_chunks(chunks, query, top_k=2):

    # Extract text from document chunks
    texts = [chunk["text"] for chunk in chunks]

    # Generate document TF-IDF vectors
    document_embeddings = generate_embeddings(texts)

    # Generate query TF-IDF vector
    query_embedding = generate_query_embedding(query)

    # Calculate cosine similarity
    similarity_scores = cosine_similarity(
        query_embedding,
        document_embeddings
    )[0]

    # Get indices of top matching chunks
    ranked_indices = similarity_scores.argsort()[::-1][:top_k]

    results = []

if similarity_scores[index] > 0:

    results.append({
        "chunk_index": chunks[index]["chunk_index"],
        "page_number": chunks[index]["page_number"],
        "text": chunks[index]["text"],
        "similarity_score": float(similarity_scores[index])
    })

    return results
