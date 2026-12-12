
from sentence_transformers import SentenceTransformer


MODEL_NAME = "sentence-transformers/all-MiniLM-L6-v2"

# Load the model once and reuse it.
embedding_model = SentenceTransformer(MODEL_NAME)


def generate_embeddings(texts):
    """
    Generate dense embeddings for document chunks.
    """

    if not texts:
        return []

# convert_to_numpy=True returns a NumPy array, which is convenient for numerical operations
# n rmalize_embeddings=True  means adjusting a vector's length (magnitude) to exactly 1, without changing its direction.
    embeddings = embedding_model.encode(
        texts,
        convert_to_numpy=True,
        normalize_embeddings=True
    )

    return embeddings.tolist()


def generate_query_embedding(query):
    """
    Generate a dense embedding for a user query
    using the same pretrained model.
    """

    if not query or not query.strip():
        raise ValueError("Query cannot be empty.")

    embedding = embedding_model.encode(
        [query],
        convert_to_numpy=True,
        normalize_embeddings=True
    )

    return embedding[0].tolist()
