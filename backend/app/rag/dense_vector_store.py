
import chromadb


client = chromadb.PersistentClient(
    path="data/chroma_db"
)

# Separate collection for dense embeddings
collection = client.get_or_create_collection(
    name="askmydoc_dense",
    metadata={"hnsw:space": "cosine"}
)


def store_chunks(chunks, embeddings, document_id):

    if len(chunks) != len(embeddings):
        raise ValueError(
            "Number of chunks and embeddings must match."
        )

    collection.add(
        ids=[
            f"{document_id}_chunk_{chunk['chunk_index']}"
            for chunk in chunks
        ],

        embeddings=embeddings,

        documents=[
            chunk["text"]
            for chunk in chunks
        ],

        metadatas=[
            {
                "page_number": chunk["page_number"],
                "chunk_index": chunk["chunk_index"],
                "document_id": document_id
            }
            for chunk in chunks
        ]
    )

    return len(chunks)


def search_chunks(query_embedding, document_id, top_k=10):

    results = collection.query(
        query_embeddings=[query_embedding],
        n_results=top_k,
        where={"document_id": document_id},
        include=[
            "documents",
            "metadatas",
            "distances"
        ]
    )

    return results
