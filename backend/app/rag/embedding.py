
from sklearn.feature_extraction.text import TfidfVectorizer


# Initialize TF-IDF vectorizer
tfidf_vectorizer = TfidfVectorizer()


def generate_embeddings(texts):
    """
    Convert text chunks into TF-IDF numerical vectors.
    """
    embeddings = tfidf_vectorizer.fit_transform(texts)

    return embeddings

def generate_query_embedding(query):
    """
    Convert a user query into a TF-IDF vector
    using the existing document vocabulary.
    """
    query_embedding = tfidf_vectorizer.transform([query])

    return query_embedding
