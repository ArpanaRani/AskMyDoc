
from sklearn.feature_extraction.text import TfidfVectorizer
import joblib
from pathlib import Path


# Initialize TF-IDF vectorizer
tfidf_vectorizer = TfidfVectorizer()
VECTORIZER_PATH = Path("data/tfidf_vectorizer.pkl")

def generate_embeddings(texts):
    """
    Generate TF-IDF embeddings using a shared vocabulary.
    """

    global tfidf_vectorizer

    if VECTORIZER_PATH.exists():

        # Reuse the previously trained vocabulary
        tfidf_vectorizer = joblib.load(VECTORIZER_PATH)

        embeddings = tfidf_vectorizer.transform(texts)

    else:

        # First upload: learn the vocabulary
        embeddings = tfidf_vectorizer.fit_transform(texts)

        VECTORIZER_PATH.parent.mkdir(
            parents=True,
            exist_ok=True
        )

        joblib.dump(tfidf_vectorizer, VECTORIZER_PATH)

    return embeddings

def load_vectorizer():
    global tfidf_vectorizer

    if not VECTORIZER_PATH.exists():
        raise RuntimeError(
            "TF-IDF vectorizer not found. Upload a document first."
        )

    tfidf_vectorizer = joblib.load(VECTORIZER_PATH)

    return tfidf_vectorizer

def generate_query_embedding(query):

    """
    Convert a user query into a TF-IDF vector
    using the existing document vocabulary.
    """
    load_vectorizer()

    query_embedding = tfidf_vectorizer.transform([query])

    return query_embedding
