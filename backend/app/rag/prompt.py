def create_prompt(question, retrieved_chunks):

    context = "\n\n".join(
        chunk["text"] for chunk in retrieved_chunks
    )

    prompt = f"""
    You are a helpful document assistant.

    Answer the question using only the provided context.
    If the answer is not available in the context, say
    that the document does not contain the answer.

    Context:
    {context}

    Question:
    {question}

    Answer:
    """

    return prompt