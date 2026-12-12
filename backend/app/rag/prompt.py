
def create_prompt(question, retrieved_chunks):

    # Extract document text returned by ChromaDB
    documents = [chunk["text"] for chunk in retrieved_chunks]
    # Combine retrieved document chunks into context
    context = "\n\n".join(documents)

    prompt = f"""
    You are a helpful document assistant.

    Answer the user's question using ONLY the
    information provided in the document context.

    If the answer is not available in the context,
    say that the document does not contain
    sufficient information.

    Document Context:
    {context}

    User Question:
    {question}

    Answer:
    """

    return prompt
