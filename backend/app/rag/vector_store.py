
import chromadb


# Create a persistent ChromaDB client
client = chromadb.PersistentClient(
    path="data/chroma_db"
)


# Create a collection for document chunks
collection = client.get_or_create_collection(
    name="askmydoc",
    metadata={"hnsw:space": "cosine"}
)
print("Stored chunks:", collection.count())
print("Collection metadata:", collection.metadata)

def store_chunks(chunks, embeddings):

    collection.add(
        ids=[
            f"chunk_{chunk['chunk_index']}"
            for chunk in chunks
        ],
        embeddings=embeddings.toarray().tolist(),
        documents=[
            chunk["text"]
            for chunk in chunks
        ],
        metadatas=[
            {
                "page_number": chunk["page_number"],
                "chunk_index": chunk["chunk_index"]
            }
            for chunk in chunks
        ]
    )

    return len(chunks)
print("Stored chunks:", collection.count())

def search_chunks(query_embedding, top_k=2):

    results = collection.query(
        query_embeddings=query_embedding.toarray().tolist(),
        n_results=top_k,
        include=["documents", "metadatas", "distances"]
    )

    return results